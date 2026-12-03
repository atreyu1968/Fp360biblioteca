#!/usr/bin/env python3
"""Verify mandatory release files and every declared SHA-256; no writes."""
import hashlib
import pathlib
import re
import sys

REQUIRED = set('''README.md CHANGELOG.md PILOTO.md RESULTADOS_PRUEBAS.txt
.gitignore .github/workflows/pilot.yml
install.sh update.sh release-check.py setup.php core.php schema.sql
account-admin.php backup.sh maintenance.py diagnostico.php
bulk.php reuse.php curriculum.php curriculum-adg.json community.php community.sql
quality.php quality.sql security.php security.sql open-access.php open-access.sql privacy.php
planner-core.js planner-ui.js studio-client.js studio-integration.php
config/privacy.example.json ops/fp360-backup.service ops/fp360-backup.timer
demo/README.md demo/ejercicio-1.json demo/ejercicio-2.json demo/ejercicio-3.json
public/index.php public/studio.html public/studio-api.php public/style.css
public/filters.js public/batch.js public/batch-pages.php public/reuse-pages.php
public/preview.js public/community-pages.php public/quality-pages.php
public/logo.svg public/ayuda.html public/privacidad.php
 tests/run-pilot.sh tests/check.py tests/basket-test.py tests/community-test.py
 tests/open-access-test.py tests/quality-test.py tests/security-test.py
 tests/preview-test.js tests/studio-client-test.js tests/open-client-test.js
 tests/planner-test.js tests/planner-integration-test.js tests/quality-test.php
 tests/reuse-test.php tests/studio-test.php tests/privacy-test.py tests/http-test.py
 tests/planner-browser-test.py tests/release-test.py'''.split())

def check(root):
    root = pathlib.Path(root).resolve(strict=True)
    manifest = root / 'SHA256SUMS'
    if manifest.is_symlink() or not manifest.is_file():
        raise ValueError('Falta el manifiesto SHA256SUMS o no es un archivo regular.')
    listed = {}
    for line in manifest.read_text(encoding='utf-8').splitlines():
        m = re.fullmatch(r'([0-9a-f]{64})  (?:\./)?([A-Za-z0-9_./-]+)', line)
        if not m:
            raise ValueError('Entrada de manifiesto no válida.')
        digest, raw = m.groups()
        p = pathlib.PurePosixPath(raw)
        if p.is_absolute() or '..' in p.parts or p.as_posix() != raw or raw == 'SHA256SUMS' or any(part in {'.git','__pycache__','storage','backups','database','logs'} for part in p.parts) or p.suffix.lower() in {'.pyc','.pyo','.sqlite','.db','.pem','.key','.env'} or p.name.lower() in {'config.local.php','credentials.json','secrets.json','privacy.json'} or raw in listed:
            raise ValueError('Ruta prohibida o duplicada: ' + raw)
        listed[raw] = digest
    missing = REQUIRED - listed.keys()
    if missing:
        raise ValueError('Faltan archivos obligatorios en el manifiesto: ' + ', '.join(sorted(missing)))
    for raw, digest in listed.items():
        p = root / raw
        if p.resolve() != p or not p.is_file():
            raise ValueError('Archivo ausente o enlace no permitido: ' + raw)
        h = hashlib.sha256()
        with p.open('rb') as f:
            for chunk in iter(lambda: f.read(1024 * 1024), b''):
                h.update(chunk)
        if h.hexdigest() != digest:
            raise ValueError('Huella incorrecta: ' + raw)
    return len(listed)

if __name__ == '__main__':
    try:
        n = check(sys.argv[1] if len(sys.argv) > 1 else pathlib.Path(__file__).parent)
        print(f'Integridad verificada: {n} archivos; todos los componentes obligatorios presentes.')
    except (OSError, ValueError) as e:
        print('Distribución rechazada: ' + str(e), file=sys.stderr)
        sys.exit(1)
