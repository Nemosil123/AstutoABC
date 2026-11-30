# Astuto ABC

> Juego infantil de **lectoescritura** tipo *lotto*: emparejar **sílabas**,
> **palabras** y **palabras con dibujos**. 100 % local, sin conexión ni texto
> a voz. Pensado para tablets Android en horizontal.

Aplicación **Flutter + Android** (`astutoabc`). Nombre de la app:
**Astuto ABC 1.0.0**. Android `applicationId`/`namespace`:
**`com.lottopablo.astutoabc`**.

- **Autoría:** Creado por **Jorge Maganto © 2026** — jmaganto@hotmail.com
- **Licencia:** Software libre bajo **GNU GPL v3 only** (`GPL-3.0-only`). Ver
  [`LICENSE`](LICENSE).
- **Código fuente:** https://github.com/Nemosil123/AstutoABC

---

## Características

- **Juego de lotto**: tablero FILAS × COLUMNAS según nivel; fichas barajadas;
  bandeja inferior que se repone; avance automático; confeti; acierto/error;
  temporizador `mm:ss`.
- **4 niveles de dificultad**: Piedra 1×4, Bronce 2×4, Plata 2×5, Oro 4×5.
- **Tres tipos de letra**: MAYÚSCULAS (Fredoka), minúsculas (Nunito), letra
  escolar/ligada (PlaywriteES); se aplica a tablero y fichas.
- **Zona de Padres** (mantener pulsado 3 s):
  - **Mis Listas**: crear / editar / borrar listas de sílabas, palabras o
    palabras con dibujos (imágenes de la galería; `Imagenes_Base/` para las
    precargadas); cargar lista separada por comas; imágenes copiadas a
    almacenamiento interno.
  - **Crear palabras automáticamente**: sílabas directas o pseudopalabras;
    consonantes + vocales; lista editable; guardar con nombre.
  - **Progreso del peque**: histórico por lista, nivel, tipo de letra, fecha y
    hora, tiempo, fichas y récord; ordenado; limpiar.
  - **Acerca de...**: información legal (nombre y versión, autoría, licencia
    GNU GPL v3, repositorio).
- **Persistencia 100 % local**: SQLite (`sqflite`) + `path_provider`. Sin
  servicios en la nube.
- **Audio**: efectos cortos (`audioplayers`). **Sin TTS.**

---

## Listas precargadas (datos de fábrica)

Al primer arranque con base de datos vacía se precargan **11 listas**
(`lib/database/seed_data.dart`, `SeedData.lists`):

| # | Lista | Tipo | Fichas |
|---|-------|------|--------|
| 1 | Sílabas directas 1 | Sílabas | 15 |
| 2 | Sílabas directas 2 | Sílabas | 15 |
| 3 | Sílabas directas 3 | Sílabas | 15 |
| 4 | Sílabas inversas 1 | Sílabas | 15 |
| 5 | Sílabas inversas 2 | Sílabas | 15 |
| 6 | Sílabas inversas 3 | Sílabas | 15 |
| 7 | Palabras cortas 1 | Palabras | 15 |
| 8 | Palabras cortas 2 | Palabras | 15 |
| 9 | Pseudopalabras 1 | Palabras | 15 |
| 10 | Pseudopalabras 2 | Palabras | 15 |
| 11 | Palabras cortas 3 | **Palabras con dibujos** | 20 |

La lista **Palabras cortas 3** (imágenes-palabras) enlaza `Imagenes_Base/<palabra>.png`
(20 imágenes; nombre de fichero = palabra). `Imagenes_Base/` se incluye como asset.

---

## Icono de la app

Icono de lanzamiento: **`icono_Lecto.jpg`** (raíz). Se generan los `ic_launcher.png`
en `android/app/src/main/res/mipmap-*` con:

```bash
python tool/generate_app_icon.py
```

---

## Requisitos

- **Flutter** 3.41.9 (stable) / **Dart** 3.11.5 — `sdk: '>=3.3.0 <4.0.0'`
- **Android** SDK (`minSdk` = Flutter por defecto; `targetSdk`/`compileSdk` = 36).
- **Python** 3 + **Pillow** solo para regenerar el icono (`tool/generate_app_icon.py`).

---

## Cómo ejecutar

```bash
flutter pub get
flutter run -d <dispositivo-android>
```

Orientación bloqueada en **horizontal**; pantalla completa inmersiva.

## Cómo compilar (release, listo para distribuir)

```bash
flutter pub get
flutter build apk --release
```

Salida: **`build/app/outputs/flutter-apk/app-release.apk`**.

> **Firma**: `release` no usa `signingConfigs.debug`; el proyecto deja el APK
> sin firmar para que **F-Droid** firme con su propia clave. Para un APK propio
> o Google Play crea tu keystore fuera de git (`key.properties` no versionado)
> y configura `signingConfig`; **nunca** commitees keystore ni contraseñas.

## Comprobar

```bash
flutter analyze
flutter test
```

---

## Estructura

```
lib/
  main.dart            inicializa BD + audio
  app.dart             MaterialApp "Astuto ABC" (clase `AstutoApp`)
  legal/app_license.dart   autoría + licencia (Acerca de...)
  database/            sqflite (DatabaseHelper) + SeedData (listas de fábrica)
  models/              Item, LottoList, ListType, LetterCase, Difficulty, GameHistory
  providers/           ListsProvider, HistoryProvider, GameController
  screens/             Home, Game, ParentsZone, ListEditor, AutoGenerator, Progress, Celebration
  widgets/             BigButton, DraggableChip, TargetSlot, WordText, AstutoAboutDialog, ...
  theme/               paleta pastel + tipografías
  utils/               ImageStore, list_parser, SyllableGenerator, SoundEffects
assets/                sounds, seed_images, fonts
Imagenes_Base/         20 PNG de palabras (asset)
android/               proyecto Android (label "Astuto ABC", @mipmap/ic_launcher, applicationId com.lottopablo.astutoabc)
test/                  tests
tool/                  scripts (icono, cabecera de licencia)
docs/                  arquitectura técnica + funcionalidad
```

---

## Licencia

**Astuto ABC** es software libre: puedes redistribuirlo y/o modificarlo bajo los
términos de la **Licencia Pública General de GNU v3** (`GPL-3.0-only`) publicada
por la Free Software Foundation. Se distribuye con la esperanza de que sea útil,
pero **SIN NINGUNA GARANTÍA**. Texto completo en [`LICENSE`](LICENSE).

Todos los ficheros de código incluyen la cabecera GNU GPL v3. Licencia en la app:
**Zona de Padres → Acerca de...**.
