#!/usr/bin/env bash
# FP360 Biblioteca: actualizador para instalaciones Ubuntu LXC / Cloudflare.
set -Eeuo pipefail
umask 077
APP=/var/www/fp360-biblioteca
DATA=/var/lib/fp360-biblioteca
CONF=/etc/fp360-biblioteca
SITE=/etc/apache2/sites-available/fp360-biblioteca.conf
VERSION=0.9.8
SUPPORTED_FROM=0.9.8
COMMIT=5bde1c503051c1374ec557218ad9b456392cd51d
SHA=3f732c5610448ed0f5856a2e89b4cf74980f2cbd74aae40b6f0b1d9f54e18170
PAYLOAD=46b2962f6d72cce15ab21738a4851d7b74aeb843aec6e6ca16678fc437b88732
URL="https://raw.githubusercontent.com/atreyu1968/Fp360biblioteca/$COMMIT/instalar-fp360-ubuntu.sh"
fail(){ echo "ERROR: $*" >&2; exit 1; }
usage(){ echo 'Uso: bash update.sh [--check | --reinstall | --verify-local archivo-instalador | --studio-config ORIGEN...]'; }
mode=${1:-update}; localfile=${2:-}
case "$mode" in
 update|--check|--reinstall) [[ $# -le 1 ]] || fail 'Argumentos incorrectos.';;
 --studio-config) [[ $# -ge 2 ]] || fail 'Indica --local, --disable u orígenes HTTPS.';;
 --verify-local) [[ $# == 2 && -f $localfile ]] || fail 'Indica el instalador local.';;
 --help|-h) usage; exit 0;; *) usage; exit 2;;
esac
for c in python3 sha256sum mktemp; do command -v "$c" >/dev/null || fail "Falta $c."; done
work=$(mktemp -d)
stage_app= stage_data= old_app= old_db= timer=0 stopped=0 swapped_app=0 moved_app=0 moved_db=0 new_db=0 published=0
cleanup(){
 local rc=$? rollback_ok=1; trap - EXIT; set +e
 if ((rc != 0 && stopped && !published)); then
  echo 'Error antes de reabrir el servicio: intentando recuperar el estado anterior.' >&2
  if ((swapped_app)); then mv -- "$APP" "$stage_app.failed" || rollback_ok=0; fi
  if ((moved_app)); then mv -- "$old_app/application" "$APP" || rollback_ok=0; fi
  if ((new_db)); then mv -- "$DATA/biblioteca.sqlite" "$stage_data/failed.sqlite" || rollback_ok=0; fi
  if ((moved_db)); then mv -- "$old_db/biblioteca.sqlite" "$DATA/biblioteca.sqlite" || rollback_ok=0; fi
  if ((rollback_ok)); then systemctl start apache2 || echo 'No se pudo iniciar Apache; revisar manualmente.' >&2; else echo 'Recuperación incompleta: Apache permanece detenido. No eliminar los directorios de recuperación.' >&2; fi
 fi
 if ((timer && rollback_ok)); then systemctl start fp360-backup.timer || echo 'Reactivar el temporizador manualmente.' >&2; fi
 rm -rf -- "$work"
 if ((rc == 0)); then
  [[ -z $stage_data ]] || rm -rf -- "$stage_data"
  [[ -z $stage_app ]] || rm -rf -- "$stage_app"
 else
  printf 'Actualización interrumpida. Directorios de recuperación (si existen): %s %s %s %s\n' "$old_app" "$old_db" "$stage_app" "$stage_data" >&2
 fi
 exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
if [[ $mode == --verify-local ]]; then cp -- "$localfile" "$work/installer.sh"; else
 command -v wget >/dev/null || fail 'Instala wget y ca-certificates mediante APT.'
 wget --https-only --timeout=30 --tries=3 -O "$work/installer.sh" "$URL"
fi
printf '%s  %s\n' "$SHA" "$work/installer.sh" | sha256sum -c -
if [[ $mode == --studio-config ]]; then
 [[ $EUID == 0 ]] || fail 'Ejecuta como root en el LXC.'
 bash "$work/installer.sh" --studio-config "${@:2}"
 install -m 0700 "$work/installer.sh" /usr/local/sbin/fp360-installer
 exit 0
fi
# Extract data only. Do not execute the installer during an update.
python3 - "$work" "$PAYLOAD" <<'PY'
import base64, hashlib, pathlib, re, stat, sys, zipfile
root=pathlib.Path(sys.argv[1]); raw=(root/'installer.sh').read_text(encoding='utf-8')
m=re.search(r"^decode_payload\(\)\{ base64 --decode <<'FP360_PAYLOAD_END'\n([A-Za-z0-9+/=\n]+)\nFP360_PAYLOAD_END$",raw,re.M)
if not m: raise SystemExit('Carga incorporada no encontrada')
payload=base64.b64decode(''.join(m[1].splitlines()),validate=True)
if hashlib.sha256(payload).hexdigest()!=sys.argv[2]: raise SystemExit('Huella de carga incorrecta')
p=root/'package.zip'; p.write_bytes(payload)
with zipfile.ZipFile(p) as z:
    seen=set(); total=0
    for i in z.infolist():
        n=i.filename.rstrip('/'); parts=n.split('/'); mode=i.external_attr>>16
        if not n or parts[0]!='fp360-biblioteca' or any(x in ('','.','..') for x in parts) or '\\' in n or n in seen or stat.S_ISLNK(mode) or (not i.is_dir() and stat.S_IFMT(mode) not in (0,stat.S_IFREG)):
            raise SystemExit('Ruta ZIP no segura: '+n)
        seen.add(n); total+=i.file_size
        if total>100*1024*1024 or len(seen)>1000: raise SystemExit('ZIP excede límites')
    z.extractall(root)
PY
src=$work/fp360-biblioteca
python3 "$src/release-check.py" "$src"
if [[ $mode == --verify-local ]]; then echo "Paquete $VERSION verificado; no se ha modificado el servidor."; exit 0; fi
[[ $EUID == 0 ]] || fail 'Ejecuta como root en el LXC.'
. /etc/os-release
[[ ${ID:-} == ubuntu && ${VERSION_ID:-} == 24.04 && $(systemd-detect-virt --container || true) == lxc ]] || fail 'Se requiere Ubuntu 24.04 LXC.'
[[ -f $APP/public/studio-api.php && -f $DATA/biblioteca.sqlite && -f $CONF/privacy.json && -f $SITE ]] || fail 'No se encuentra una instalación compatible.'
installed=$(python3 - "$APP/public/studio-api.php" <<'PY'
import pathlib,re,sys
m=re.search(r"'version'\s*=>\s*'([0-9]+\.[0-9]+\.[0-9]+)'",pathlib.Path(sys.argv[1]).read_text())
if not m: raise SystemExit('No se ha podido identificar la versión instalada')
print(m[1])
PY
)
printf 'Versión instalada: %s | publicada: %s\n' "$installed" "$VERSION"
[[ $installed == "$SUPPORTED_FROM" || $installed == "$VERSION" ]] || fail 'Versión de origen no validada para este paquete.'
if [[ $mode == --check ]]; then echo 'Paquete y versión de origen compatibles; sin cambios.'; exit 0; fi
if [[ $installed == "$VERSION" && $mode != --reinstall ]]; then echo 'Está instalada la versión publicada. Usa --reinstall únicamente para reparar el código de esta versión.'; exit 0; fi
[[ $mode != --reinstall || $installed == "$VERSION" ]] || fail '--reinstall exige la misma versión.'
exec 9>/run/lock/fp360-biblioteca-install.lock
flock -n 9 || fail 'Hay otra instalación o actualización en curso.'
php -r 'exit(version_compare(PHP_VERSION,"8.2",">=") && extension_loaded("pdo_sqlite") && extension_loaded("zip") && extension_loaded("fileinfo") ? 0 : 1);' || fail 'Dependencias PHP incompletas.'
apache2ctl configtest
systemctl is-active --quiet apache2 || fail 'Apache debe estar operativo antes de actualizar.'
# Prepare all code before interruption. Preserve configuration outside APP.
stage_app=$(mktemp -d /var/www/.fp360-stage.XXXXXX); chmod 0755 "$stage_app"
install -d -m 0755 "$stage_app/public" "$stage_app/ops"
install -m 0644 "$src"/{core.php,bulk.php,reuse.php,studio-integration.php,curriculum.php,curriculum-adg.json,schema.sql,community.sql,community.php,quality.sql,quality.php,security.sql,security.php,open-access.sql,open-access.php,privacy.php,account-admin.php,maintenance.py,backup.sh,setup.php,diagnostico.php} "$stage_app/"
install -m 0644 "$src/public/"{index.php,style.css,filters.js,batch-pages.php,batch.js,reuse-pages.php,preview.js,studio-api.php,studio.html,community-pages.php,quality-pages.php,logo.svg,ayuda.html,privacidad.php} "$stage_app/public/"
install -m 0644 "$src/ops/"fp360-backup.{service,timer} "$stage_app/ops/"
find "$stage_app" -type f -name '*.php' -print0 | xargs -0 -r -n1 php -l >/dev/null
if systemctl is-active --quiet fp360-backup.timer; then systemctl stop fp360-backup.timer; timer=1; fi
systemctl is-active --quiet fp360-backup.service && fail 'Hay una copia en curso; repite cuando termine.'
echo 'Interrumpiendo brevemente el portal para realizar una copia y comprobar SQLite...'
stopped=1; systemctl stop apache2
# No CLI writers may be active during maintenance.
runuser -u www-data -- bash "$APP/backup.sh"
stage_data=$(mktemp -d "$DATA/.fp360-stage.XXXXXX"); chown www-data:www-data "$stage_data"; chmod 0750 "$stage_data"
install -d -o www-data -g www-data -m 0750 "$stage_data/objects" "$stage_data/backups"
runuser -u www-data -- python3 - "$DATA/biblioteca.sqlite" "$stage_data/biblioteca.sqlite" <<'PY'
import sqlite3,sys
with sqlite3.connect(sys.argv[1]) as src, sqlite3.connect(sys.argv[2]) as dst:
    if src.execute('PRAGMA wal_checkpoint(TRUNCATE)').fetchone()[0]!=0: raise SystemExit('SQLite ocupado')
    src.backup(dst)
PY
runuser -u www-data -- env FP360_DATA="$stage_data" php "$stage_app/setup.php" </dev/null
runuser -u www-data -- env FP360_DATA="$stage_data" php "$stage_app/diagnostico.php"
runuser -u www-data -- python3 - "$stage_data/biblioteca.sqlite" <<'PY'
import sqlite3,sys
with sqlite3.connect(sys.argv[1]) as db:
    if db.execute('PRAGMA wal_checkpoint(TRUNCATE)').fetchone()[0]!=0: raise SystemExit('SQLite de prueba ocupado')
PY
# SQLite connections are closed. Refuse non-empty sidecars before switching.
for f in "$DATA/biblioteca.sqlite-wal" "$stage_data/biblioteca.sqlite-wal"; do [[ ! -s $f ]] || fail 'WAL no vaciado.'; done
old_app=$(mktemp -d /var/www/.fp360-prev.XXXXXX)
old_db=$(mktemp -d "$DATA/.fp360-prev.XXXXXX")
mv -- "$APP" "$old_app/application"; moved_app=1
mv -- "$stage_app" "$APP"; swapped_app=1
# Empty WAL and stale SHM are safe to remove only with all connections closed.
rm -f -- "$DATA/biblioteca.sqlite-wal" "$DATA/biblioteca.sqlite-shm" "$stage_data/biblioteca.sqlite-wal" "$stage_data/biblioteca.sqlite-shm"
mv -- "$DATA/biblioteca.sqlite" "$old_db/biblioteca.sqlite"; moved_db=1
mv -- "$stage_data/biblioteca.sqlite" "$DATA/biblioteca.sqlite"; new_db=1
apache2ctl configtest
runuser -u www-data -- php "$APP/diagnostico.php"
# Once Apache can accept requests, never automatically roll back the database.
published=1
systemctl start apache2
systemctl is-active --quiet apache2
printf 'Actualización/reparación %s aplicada. Configuración de Apache, privacidad, recursos y copias conservados.\n' "$VERSION"
printf 'Código y SQLite anteriores conservados en %s y %s. Verifica la portada, API, acceso administrativo y descargas a través del túnel.\n' "$old_app" "$old_db"
