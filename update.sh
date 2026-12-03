#!/usr/bin/env bash
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo 'Ejecuta con sudo'; exit 1; }
[[ $# == 2 ]] || { echo 'Uso: sudo bash update.sh dominio correo-admin'; exit 2; }
apt-get update && apt-get install -y git ca-certificates
work=$(mktemp -d); trap 'rm -rf -- "$work"' EXIT
repo=https://github.com/atreyu1968/Fp360biblioteca.git
git clone --depth 1 --branch main "$repo" "$work/source"
cd "$work/source"
for f in install.sh schema.sql public/studio.html core.php public/index.php community.sql community.php public/community-pages.php quality.sql quality.php public/quality-pages.php security.sql security.php open-access.sql open-access.php maintenance.py account-admin.php backup.sh ops/fp360-backup.service ops/fp360-backup.timer; do [[ -s "$f" ]] || { echo "Repositorio incompleto: falta $f. Actualización cancelada." >&2; exit 1; }; done
[[ -s SHA256SUMS ]] && sha256sum --strict -c SHA256SUMS >/dev/null || { echo "Distribución incompleta o alterada. Actualización cancelada." >&2; exit 1; }
printf 'Actualización a commit %s\n' "$(git rev-parse HEAD)"
bash install.sh "$1" "$2"
