#!/usr/bin/env bash
# Autoriza el acceso anónimo desde Studio externo; no modifica el túnel ni credenciales.
set -Eeuo pipefail
umask 077
APP=/var/www/fp360-biblioteca
SITE=/etc/apache2/sites-available/fp360-biblioteca.conf
NAME=fp360-studio-origins
CONF=/etc/apache2/conf-available/$NAME.conf
fail(){ echo "ERROR: $*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || fail 'Ejecuta como root en el LXC.'
[[ -f $APP/public/studio-api.php && -f $SITE ]] || fail 'Instalación FP360 no localizada.'
[[ $# -ge 1 ]] || { echo 'Uso: bash habilitar-studio.sh --local | https://studio.ejemplo.es [otros orígenes HTTPS] | --disable'; exit 2; }
exec 9>/run/lock/fp360-biblioteca-install.lock
flock -n 9 || fail 'Instalación o actualización en curso.'
if [[ $1 == --disable ]]; then
 [[ $# == 1 ]] || fail 'Argumentos incorrectos.'
 if [[ -L /etc/apache2/conf-enabled/$NAME.conf ]]; then
  a2disconf "$NAME"
  if ! apache2ctl configtest || ! systemctl reload apache2; then a2enconf "$NAME"; systemctl reload apache2 || true; fail 'No se pudo desactivar; se intentó recuperar la configuración.'; fi
 fi
 echo 'Autorización adicional desactivada. El Studio del propio dominio continúa disponible.'
 exit 0
fi
# Evitar sustituir una configuración manual del administrador.
if grep -q 'FP360_STUDIO_ORIGINS' "$SITE"; then fail 'El VirtualHost ya contiene una configuración de orígenes. Revísala manualmente.'; fi
origins=()
for arg in "$@"; do
 if [[ $arg == --local ]]; then origins+=(null)
 elif [[ $arg =~ ^https://[a-zA-Z0-9.-]+(:[0-9]{1,5})?$ ]]; then origins+=("$arg")
 else fail "Origen no admitido: $arg (solo HTTPS sin ruta o --local)."; fi
done
joined=$(IFS=,; echo "${origins[*]}")
printf 'Se autorizarán estos orígenes en la API: %s\n' "$joined"
if [[ ",$joined," == *,null,* ]]; then
 echo 'ATENCIÓN: Origin null no identifica solo a Studio. Autoriza también otros orígenes opacos a invocar la API. El conector Studio no envía cookies ni tokens; el servidor conserva los límites y la moderación.'
fi
read -r -p '¿Aplicar esta configuración? [s/N] ' answer </dev/tty
[[ $answer == s || $answer == S ]] || { echo 'Cancelado.'; exit 0; }
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
had=0; enabled=0
if [[ -f $CONF ]]; then cp -a -- "$CONF" "$work/previous"; had=1; fi
[[ ! -L /etc/apache2/conf-enabled/$NAME.conf ]] || enabled=1
cat > "$work/new.conf" <<EOF
# FP360 Biblioteca. Orígenes autorizados por el administrador.
<Directory "$APP/public">
    SetEnv FP360_STUDIO_ORIGINS "$joined"
</Directory>
EOF
a2enmod env
install -m 0644 "$work/new.conf" "$CONF"
if ! a2enconf "$NAME" || ! apache2ctl configtest || ! systemctl reload apache2; then
 if ((had)); then install -m 0644 "$work/previous" "$CONF"; else a2disconf "$NAME" || true; rm -f -- "$CONF"; fi
 if ((enabled)); then a2enconf "$NAME" || true; else a2disconf "$NAME" || true; fi
 apache2ctl configtest && systemctl reload apache2 || true
 fail 'No se pudo aplicar la configuración. Se ha intentado recuperar la anterior.'
fi
echo 'Configuración aplicada. Prueba Biblioteca FP360 > Conectar / buscar desde Studio.'
