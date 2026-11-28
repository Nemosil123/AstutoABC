# Arquitectura técnica — Lotto de Lectoescritura

Aplicación **Flutter** (Android, tablet horizontal), 100 % local, sin conexión
y sin texto a voz. Este documento describe la arquitectura técnica; el
comportamiento funcional está en [`FUNCIONALIDAD.md`](FUNCIONALIDAD.md).

---

## 1. Visión general

- **Framework:** Flutter 3.x (Dart 3), Material 3.
- **Plataforma:** Android (tablets 8"–11"), orientación bloqueada en horizontal
  (`DeviceOrientation.landscapeLeft/right`) y pantalla completa inmersiva
  (`SystemUiMode.immersiveSticky`). Ver `lib/main.dart`.
- **Estado:** `provider` (`ChangeNotifier`), arquitectura por capas.
- **Persistencia:** `sqflite` (SQLite local) + `path_provider`. Nada sale del
  dispositivo. Las imágenes elegidas se copian al almacenamiento interno.
- **Audio:** `audioplayers` con efectos cortos en `assets/sounds/`. **Sin TTS.**
  Un fallo de audio nunca rompe el juego (`try/catch`, fire-and-forget).
- **Celebración:** `confetti`.
- **Imágenes:** `image_picker`, solo `ImageSource.gallery`.
- **Tipografía:** 3 familias en `assets/fonts/` (Fredoka, Nunito, PlaywriteES),
  ver `LetterCase` y `lib/theme/app_theme.dart`.

## 2. Estructura de carpetas (`lib/`)

```
lib/
  main.dart            Arranque: orientación, immersivo, abre BD, inicia audio.
  app.dart             Raíz: MultiProvider + MaterialApp + tema.
  models/              Entidades puras (sin lógica de UI ni de BD).
  database/            Acceso a SQLite (DatabaseHelper) + datos de fábrica (SeedData).
  providers/           Estado y lógica de negocio (ChangeNotifier).
  screens/             Pantallas completas (rutas).
  widgets/             Componentes reutilizables.
  utils/               Ayudantes puros (audio, imágenes, sílabas, tiempo, parser...).
  theme/               Paleta pastel + tema Material 3.
```

### Capa `models/`
- `Item` — una ficha: `id`, `listId`, `position`, `text`, `imagePath?`.
  `matchKey` = clave estable para emparejar ficha↔casilla; `hasImage`.
- `LottoList` — lista guardada: `id`, `name`, `type`, `items`, `isSeed`,
  `createdAt`; `itemCount`, `canPlay`.
- `ListType` — `silabas`, `palabras`, `palabrasConDibujos`; `label`, `emoji`,
  `hasImages`, `isTextOnly`, `fromId`.
- `LetterCase` — `lower`, `school`, `upper`; `label`, `subtitle`, `fontFamily`,
  `apply()` (capitalización), `sample`, `fromId`. **Preselección al empezar:
  `lower` (minúsculas).**
- **`Difficulty`** — nivel de dificultad (ver §4).
- `GameHistory` — registro de partida: `listId`, `listName`, `playedAt`,
  `letterCase`, **`difficulty`**, `seconds`, `chipCount`; `toMap`/`fromMap`.

### Capa `database/`
`DatabaseHelper` (singleton `DatabaseHelper.instance`):
- Abre/crea `lotto_lectoescritura.db` en el directorio de documentos.
- **Versión de esquema `_dbVersion = 2`.** `PRAGMA foreign_keys = ON`.
- **Migración `onUpgrade`:** `v1 → v2` añade `history.difficulty`
  (`ALTER TABLE history ADD COLUMN difficulty TEXT NOT NULL DEFAULT 'piedra'`;
  las partidas antiguas quedan como nivel Piedra).
- **Esquema SQL:**
  - `lists(id PK AUTOINCREMENT, name, type, is_seed, created_at)`
  - `items(id PK AUTOINCREMENT, list_id FK→lists ON DELETE CASCADE, position, text, image_path)`
  - `history(id PK AUTOINCREMENT, list_id, list_name, played_at, letter_case, difficulty DEFAULT 'piedra', seconds, chip_count)`
- Operaciones transaccionales: `insertList`, `updateList`, `deleteList`
  (borra también fichas), `lists`, `listById`, `itemsForList`, `insertHistory`,
  `history`, `clearHistory`. `imagesDirectory()` crea `<docs>/images`.
- `SeedData` — al crear la BD vacía precarga 11 listas de fábrica
  (sílabas directas, sílabas inversas, palabras cortas, pseudopalabras y
  palabras con dibujo; imágenes en `Imagenes_Base/`).

### Capa `providers/`
- **`ListsProvider`** (`ChangeNotifier`): `lists`, `loadLists`, `createList`,
  `updateList`, `deleteList`, `byId`. Persiste vía `DatabaseHelper`.
- **`HistoryProvider`** (`ChangeNotifier`): `history`, `loadHistory`,
  `addEntry`, `clearHistory`, `bestTimeForList`, `bestTimeForListName`.
  - **Ordenación de la evolución** (`orderedHistory` + `compareHistory` +
    `groupedByList`): **Lista → Nivel de dificultad → Fecha y Hora**.
    Lista alfabética ascendente; dificultad Piedra→Bronce→Plata→Oro; fecha y
    hora ascendente (cronológico, para ver la evolución). Agrupado por lista
    manteniendo ese orden global. (Ver §4.)
- **`GameController`** (`ChangeNotifier`): motor de una partida (ver §3 y §4).

### Capa `screens/`
- `HomeScreen` — Modo Juego: elegir lista, tipo de letra (**minúsculas por
  defecto**), **nivel de dificultad**, ¡Jugar!; acceso a Zona de Padres.
- `GameScreen` — tablero de lotto con dificultad, temporizador, progreso,
  bandeja de fichas; al terminar registra histórico y abre `CelebrationScreen`.
- `CelebrationScreen` — confeti, tiempo, nivel; *Volver a jugar* (misma
  lista/letra/nivel) / *Elegir otra lista*.
- `ParentsZoneScreen` — **Modo Padre** (3 pestañas). Protegida por pulsación
  larga de 3 s (`LongPressParentsButton`).
  - `_MisListasTab`, `ListEditorScreen`, `AutoGeneratorTab`/`AutoGeneratorPanel`,
    `ProgressScreen`.
- `ListEditorScreen` — crear/editar lista; sílabas/palabras o palabras con
  imágenes; **botón *Cargar lista*** (diálogo, lista separada por comas) en
  sílabas y palabras; *Crear palabras automáticamente*; guardar.
- `AutoGeneratorScreen` — generador automático (consonantes+vocales; sílabas o
  palabras inventadas; pseudosílabas; 20/30; editable).
- `ProgressScreen` — evolución ordenada por lista/nivel/fecha; récord; borrar.

### Capa `widgets/`
`BigButton`, `DraggableChip` (ficha arrastrable, nunca misma columna,
feedback centrado, regreso suave + sonido de error), `TargetSlot` (casilla,
destello verde al acertar, área amplia, muestra imagen o texto),
`WordText`, `LetterCaseButton`, **`DifficultyButton`**, `ListCard`,
`LongPressParentsButton`, `DraggableChip`/`TargetSlot` usan `Item.matchKey`.

### Capa `utils/`
`SoundEffects`, `ImageStore` (copia/limpia imágenes internas; resuelve assets
vs fichero), `SyllableGenerator`, `time_format` (`mm:ss`, `dd/mm/aaaa hh:mm`),
**`list_parser`** (`parseCommaSeparatedList`), etc.

### `theme/`
`AppColors` (paleta pastel: cream, skyBlue, mint, coral, pastelYellow...),
`kBorderRadius`, `subtleShadow()`, `buildAppTheme()`.

---

## 3. Motor de juego (`GameController`)

`GameController(list, letterCase, difficulty, onFinish, random?)`.
Ciclo: `start()`, `onCorrectDrop(chip, target)`, `onWrongDrop()`, `restart()`,
`dispose()`. Estado reactivo vía `notifyListeners` + `Timer` (1 s por tick para
el temporizador; pausa automática de 1 s al completar pantalla; flash 550 ms).

- **Mazo:** fichas con `text` no vacío; si hay más de `maxChips` (20) se eligen
  20 al azar; `deck.shuffle`. Elementos inválidos se ignoran.
- **Pantallas (rondas):** `cardsPerScreen = difficulty.rows * difficulty.columns`.
  `_targets` = siguiente `cardsPerScreen` del mazo; `roundCount =
  ceil(deck / cardsPerScreen)`; la última pantalla puede tener menos (rejilla
  con huecos vacíos). Avance automático tras 1 s (`_onRoundComplete`).
- **Bandeja:** `tray.length == difficulty.columns`. Las `columns` fichas se
  eligen **al azar entre TODAS** las tarjetas de la pantalla (todas las
  FILAS x COLUMNAS no emparejadas; `unmatched.shuffle`), no por filas en orden.
  Una ficha por tarjeta a emparejar; barajado sin puntos fijos (`_deranged`,
  **nunca en la misma columna** que su casilla; hasta 60 intentos + rotación
  determinista; comprobación `_targetColumn(chip) != slot`; estricto en Piedra,
  best-effort con rejillas multifila + selección aleatoria). Al colocar bien
  una ficha, su hueco pasa a `null` **sin reacomodar** el resto; **cuando la
  bandeja se agota se repone** con `columns` fichas al azar de tarjetas aún no
  emparejadas (`_refillTrayIfNeeded` + `_fillTray`).
- **Emparejamiento:** `canAccept` = no estar avanzando/terminado, casilla no
  emparejada, `chip.matchKey == target.matchKey`. Acierto → sonido + destello;
  fallo → sonido suave y regreso. **Número de fichas sobre las que elegir =
  columnas.**
- **Temporizador:** `Stopwatch`; `elapsedSeconds`; se detiene al terminar.
- **Fin:** `_finish()` → sonidos de victoria/aplausos → `onFinish(seconds,
  chipCount)`. `GameScreen` persiste `GameHistory(..., difficulty, ...)` en
  `HistoryProvider` y navega a `CelebrationScreen`.
- **Reinicio:** `restart()` nueva barajada con misma lista/letra/nivel.

---

## 4. Niveles de dificultad (`Difficulty`)

`enum Difficulty { piedra, bronce, plata, oro }`. Cada nivel presenta **más
tarjetas por pantalla**. **FILAS x COLUMNAS**; **fichas = columnas**.

| Nivel | id | Filas x Columnas | Tarjetas/pantalla | Fichas |
|-------|----|------------------|-------------------|--------|
| **Piedra** | `piedra` | **1 x 4** | 4 | 4 |
| **Bronce** | `bronce` | **2 x 4** | 8 | 4 |
| **Plata** | `plata` | **2 x 5** | 10 | 5 |
| **Oro** | `oro` | **4 x 5** | 20 | 5 |

- `rows`, `columns`, `cardsPerScreen`, `chips`, `label`, `emoji`, `gridLabel`,
  `order` (Piedra→Oro para ordenar estadísticas), `fromId`.
- Se elige **antes de empezar a jugar** (`HomeScreen`), preselección Piedra;
  widget `DifficultyButton`. Se pasa a `GameScreen` → `GameController` y se
  **guarda en el histórico** (`GameHistory.difficulty`, `history.difficulty`).
- **Piedra** equivale al comportamiento clásico 1x4 + 4 fichas.

### Ordenación de estadísticas (evolución)
`HistoryProvider.compareHistory`:
1. **Lista** (`listName`, ascendente);
2. **Nivel de dificultad** (`order`: Piedra < Bronce < Plata < Oro);
3. **Fecha y Hora** (`playedAt`, ascendente).

`ProgressScreen` muestra, por partida: fecha/hora, nivel, tipo de letra,
**tiempo `mm:ss`**, nº de fichas; récord por lista; permite ver el tiempo en
cada categoría y dificultad.

---

## 5. Cargar lista (modo padre)

`ListEditorScreen` (listas de **palabras** o **sílabas**, no con imágenes):
botón **Cargar lista** → diálogo (`_LoadListDialog`) con área de texto para
pegar una lista **separada por comas**. Al **Procesar**:
`parseCommaSeparatedList` (`lib/utils/list_parser.dart`):
separa por comas, recorta espacios/saltos, descarta vacíos, mantiene orden y
capitalización; **se añaden** los elementos a la lista (al final; se quitan
huecos vacíos); aviso con el número de elementos añadidos. Cancelar no cambia
nada. Luego se guarda la lista normalmente.

---

## 6. Android

`android/app/src/main/AndroidManifest.xml`: `android.screenOrientation=landscape`;
permisos `READ_MEDIA_IMAGES` (Android 13+) y `READ_EXTERNAL_STORAGE`
(`maxSdkVersion=32`). Origen de imágenes: galería. Imágenes internas bajo
`<docs>/images`; assets bajo `assets/...` resueltos por `ImageStore`.

---

## 7. Calidad

- `flutter analyze` sin incidencias; `flutter test`.
- Tests (`test/`): unidad de `Difficulty`, `parseCommaSeparatedList`, ordenación
  de `HistoryProvider`, mecánica de `GameController` (rejilla, fichas=columnas,
  reposición, no misma columna) y **widget smoke tests** de `GameScreen` por
  nivel. `flutter build apk` / `appbundle`.

---

## 8. Dependencias clave (`pubspec.yaml`)

`provider`, `sqflite`, `path_provider`, `path`, `audioplayers`, `confetti`,
`image_picker`. Dev: `flutter_test`, `flutter_lints`. 3 familias tipográficas.
