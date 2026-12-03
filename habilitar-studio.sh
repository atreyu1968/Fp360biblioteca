#!/usr/bin/env bash
# Compatibilidad: el configurador se incorpora en el autoinstalador.
set -euo pipefail
if [[ ! -x /usr/local/sbin/fp360-installer ]]; then
 echo 'Utiliza update.sh --studio-config --local (o --disable, o un origen HTTPS). No es necesario reinstalar.' >&2
 exit 1
fi
exec /usr/local/sbin/fp360-installer --studio-config "$@"
