# Astuto ABC - Aplicación educativa de lectoescritura
# Copyright (C) 2026 Jorge Maganto
#
# Este programa es software libre: puedes redistribuirlo y/o modificarlo
# bajo los términos de la Licencia Pública General de GNU publicada por
# la Free Software Foundation, versión 3 de la Licencia.
#
# Este programa se distribuye con la esperanza de que sea útil,
# pero SIN NINGUNA GARANTÍA. Consulta la Licencia Pública General de GNU
# para más detalles (archivo LICENSE incluido con este programa).

"""Añade la cabecera de licencia GNU GPL v3 only a todos los ficheros de código.

Idempotente: no duplica la cabecera si ya está presente.
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

HEADER = """// Astuto ABC - Aplicación educativa de lectoescritura
// Copyright (C) 2026 Jorge Maganto
//
// Este programa es software libre: puedes redistribuirlo y/o modificarlo
// bajo los términos de la Licencia Pública General de GNU publicada por
// la Free Software Foundation, versión 3 de la Licencia.
//
// Este programa se distribuye con la esperanza de que sea útil,
// pero SIN NINGUNA GARANTÍA. Consulta la Licencia Pública General de GNU
// para más detalles (archivo LICENSE incluido con este programa).
"""

MARKER = '// Astuto ABC - Aplicación educativa de lectoescritura'

SOURCE_DIRS = ['lib', 'test']
EXTRA_FILES = [os.path.join('android', 'app', 'src', 'main', 'kotlin')]


def _walk(start: str):
    for dirpath, _dirs, files in os.walk(os.path.join(ROOT, start)):
        for name in files:
            yield os.path.join(dirpath, name)


def main() -> None:
    targets = []
    for start in SOURCE_DIRS + EXTRA_FILES:
        for path in _walk(start):
            if path.endswith(('.dart', '.kt')):
                targets.append(path)

    for path in sorted(set(targets)):
        with open(path, 'r', encoding='utf-8') as fh:
            content = fh.read()
        if MARKER in content:
            continue
        with open(path, 'w', encoding='utf-8') as fh:
            fh.write(HEADER + '\n' + content)
        print(os.path.relpath(path, ROOT))


if __name__ == '__main__':
    main()
