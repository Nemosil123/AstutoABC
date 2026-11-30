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

"""Genera los iconos de lanzamiento de Android a partir de `icono_Lecto.jpg`.

Crea `ic_launcher.png` en las densidades mdpi/hdpi/xhdpi/xxhdpi/xxxhdpi
(48/72/96/144/192 px) dentro de `android/app/src/main/res/mipmap-*`.
"""
import os

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, 'icono_Lecto.jpg')
RES = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res')
FASTLANE_ANDROID = os.path.join(ROOT, 'fastlane', 'metadata', 'android')
FASTLANE_LOCALES = ('en-US', 'es-ES')

# densidad -> tamaño en px
DENSITIES = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
}


def main() -> None:
    src = Image.open(SOURCE).convert('RGBA')
    # Recorte cuadrado centrado (por si la imagen no fuese cuadrada).
    side = min(src.width, src.height)
    left = (src.width - side) // 2
    top = (src.height - side) // 2
    square = src.crop((left, top, left + side, top + side))

    for folder, size in DENSITIES.items():
        out_dir = os.path.join(RES, folder)
        os.makedirs(out_dir, exist_ok=True)
        icon = square.resize((size, size), Image.LANCZOS)
        icon.save(os.path.join(out_dir, 'ic_launcher.png'))
        print(f'{folder}/ic_launcher.png ({size}x{size})')

    # Icono F-Droid/Fastlane 512x512 por locale.
    for locale in FASTLANE_LOCALES:
        images_dir = os.path.join(FASTLANE_ANDROID, locale, 'images')
        os.makedirs(images_dir, exist_ok=True)
        icon512 = square.resize((512, 512), Image.LANCZOS)
        icon_path = os.path.join(images_dir, 'icon.png')
        icon512.save(icon_path)
        print(f'{icon_path} (512x512)')


if __name__ == '__main__':
    main()
