# Licencias de assets (F-Droid)

Todos los assets propios están bajo **GPL-3.0-only**, salvo fuentes OFL-1.1 que conservan su propia licencia. No se incluyen assets de terceros sin licencia libre.

## Propios, GPL-3.0-only

Copyright (C) 2026 Jorge Maganto. Texto: `../LICENSE`.

- `Imagenes_Base/*.png` (20 imágenes): propias del autor; `nombre de fichero = palabra`.
- `icono_Lecto.jpg`: icono fuente propio (2048x2048 JPEG); propiedad confirmada por el autor.
- `android/app/src/main/res/mipmap-*/ic_launcher.png`: generadas por `tool/generate_app_icon.py` a partir de `icono_Lecto.jpg`.
- `fastlane/metadata/android/*/images/icon.png` (512x512): generadas por `tool/generate_app_icon.py`.
- `assets/seed_images/*.png`: generadas por `assets/_gen_seed_images.py`, sin servicios externos.
- `assets/sounds/*.wav`: generadas proceduralmente por `assets/_gen_sounds.py`, sin muestras de terceros.
- Código `.dart`, `.kt`, `.py`, `.ps1`, `.kts`, `.xml`: cabecera GNU GPL v3 only cuando aplica; `LICENSE`.

## Fuentes tipográficas, OFL-1.1

No se modifican los TTF incluidos; se incluye la licencia oficial OFL-1.1 por fuente. Fuentes bajadas desde Google Fonts por `assets/_download_fonts.ps1`, pero licencia OFL-1.1.

- **Fredoka** `assets/fonts/Fredoka-Regular.ttf`, `Fredoka-Bold.ttf`. Copyright 2016 The Fredoka Project Authors (https://github.com/hafontia/Fredoka-One). Licencia `assets/fonts/Fredoka-OFL.txt`. Versión TTF 2.001.
- **Nunito** `assets/fonts/Nunito-Regular.ttf`, `Nunito-Bold.ttf`. Copyright 2014 The Nunito Project Authors (https://github.com/googlefonts/nunito). Licencia `assets/fonts/Nunito-OFL.txt`. Versión TTF 3.602.
- **Playwrite ES** `assets/fonts/PlaywriteES-Regular.ttf`. Copyright 2023 The Playwrite Project Authors (https://github.com/TypeTogether/Playwrite). Licencia `assets/fonts/PlaywriteES-OFL.txt`. Versión TTF 1.003.

`OFL-1.1` no es `GPL-3.0-only` para los TTF; la app permite bundling con software bajo la condición OFL. No se declara `NonFreeAssets`.
