# Funcionalidad — Lotto de Lectoescritura

Aplicación infantil de lotto educativo para trabajar **sílabas**, **palabras** y
**palabras con dibujos**. Flat design pastel, español, **100 % local**, sin
conexión y sin texto a voz. Tablet Android horizontal.

La app tiene **dos modos** claramente separados:

| | **Modo Juego** (niño) | **Modo Padre** (familia/educador) |
|---|---|---|
| Acceso | Pantalla principal | Pulsación larga de 3 s en 🔐 "Zona de Padres" |
| Objetivo | Jugar y divertirse | Configurar listas y revisar el progreso |
| Contenido | Elegir lista, letra, nivel, jugar | Crear/editar/borrar listas, generar, cargar, estadísticas |

---

## Modo Juego (niño)

### Pantalla de inicio — Selección de juego
1. **Elige una lista**: tarjetas grandes con nombre, tipo y nº de fichas.
2. **Elige el tipo de letra**: `MAYÚSCULAS`, `minúsculas`, `Letra Escolar`.
   **Preseleccionado: `minúsculas`.**
3. **Elige la dificultad** (antes de empezar a jugar): **Piedra**, **Bronce**,
   **Plata**, **Oro** (preselección Piedra). Ver niveles abajo.
4. Botón grande **¡Jugar!**.

### Niveles de dificultad
Cada nivel presenta **más tarjetas por pantalla**. El tablero se divide en
**FILAS x COLUMNAS** y **el número de fichas sobre las que elegir siempre es
igual al número de columnas**.

| Nivel | Tablero | Tarjetas por pantalla | Fichas a elegir |
|-------|---------|-----------------------|-----------------|
| **Piedra** 🪨 | 1 x 4 | 4 | 4 |
| **Bronce** 🥉 | 2 x 4 | 8 | 4 |
| **Plata** 🥈 | 2 x 5 | 10 | 5 |
| **Oro** 🥇 | 4 x 5 | 20 | 5 |

### Partida (tablero)
- Si la lista tiene más de **20** fichas, se eligen **20 al azar**; todas en
  orden aleatorio.
- Tarjetas de destino en rejilla FILAS x COLUMNAS; la última pantalla puede
  tener menos (huecos vacíos); progreso `Pantalla X de N` + barra.
- Bandeja inferior con **COLUMNAS** fichas barajadas, elegidas **al azar entre
  TODAS** las cartas de la pantalla (todas las FILAS x COLUMNAS), no por filas;
  **nunca en la misma columna** que su casilla (cuando es posible); las fichas
  **no cambian de sitio**; un hueco se vacía al colocar y **se repone** con
  fichas al azar cuando se agota.
- **Arrastrar** la ficha a su casilla idéntica (palabra/sílaba o misma imagen):
  - **Acierto:** sonido, destello verde + ✓, la casilla se marca; pausa 1 s y
    avance automático a la siguiente pantalla; al final, **pantalla
    `Pantalla X de N` completa**.
  - **Fallo:** sonido suave y la ficha **regresa** a su sitio.
- **Tipo de letra** aplicado a casillas y fichas; **temporizador `mm:ss`**;
  `Salir` con confirmación.
- **Celebración:** confeti, `¡Lo conseguiste!`, lista, **nivel**, tiempo, nº de
  fichas; `Volver a jugar` (misma lista/letra/nivel) / `Elegir otra lista`.
- **Registro automático** de la partida en el histórico (ver Modo Padre →
  Progreso) con lista, tipo de letra, **nivel de dificultad**, tiempo y fichas.
- Efectos de sonido: acierto, error, pantalla, victoria, aplausos. **Sin TTS.**

---

## Modo Padre

Acceso discreto en la esquina; **mantener pulsado 3 s** con anillo de progreso.
3 pestañas:

### A. Mis Listas
- **Crear lista nueva** / **Editar** / **Borrar** (con confirmación).
- **Tipo:** `Sílabas`, `Palabras`, o `Palabras con imágenes`.
  - Sílabas/palabras: texto.
  - Palabras con imágenes: cada palabra + dibujo de la **galería**; imagen
    copiada al almacenamiento interno; si falta el dibujo no se guarda.
- **Listas de fábrica** (no es necesario borrar): sílabas directas, sílabas
  inversas, palabras cortas, pseudopalabras y palabras con dibujo
  (imágenes en `Imagenes_Base/`).
- Añadir/quitar fichas; nombre obligatorio; al menos una ficha.

#### Cargar lista (sílabas y palabras)
En crear/editar una lista de **palabras** o **sílabas**, botón **Cargar lista**:
- Abre un **diálogo** para **pegar** una lista de palabras o sílabas
  **separadas por comas** (p. ej. `gato, perro, vaca, casa` o `ma, me, mi, mo, mu`).
- Se recortan espacios, se ignoran comas vacías y líneas en blanco; se mantiene
  el orden y la capitalización escrita.
- Al **procesar**, **se añaden** esos elementos a la lista (al final, sin
  borrar lo existente); aviso con el número añadido; **Cancelar** no cambia nada.
- Luego se guarda la lista normalmente. (No disponible en *palabras con
  imágenes*, porque no incluye dibujo.)

### B. Crear palabras automáticamente
Generador: elige consonantes y vocales; **sílabas** directas o **palabras
inventadas**; longitud; **pseudosílabas** (vocal al principio/final);
**20 o 30** elementos; resultado **editable**; guardar con nombre.
También disponible dentro de crear lista de texto.

### C. Progreso del peque — Evolución
Histórico de partidas completadas. **Ordenado por Lista, Nivel de dificultad y
Fecha y Hora** (lista ascendente; Piedra→Bronce→Plata→Oro; cronológico), para
ver **el tiempo que tarda en cada categoría y dificultad**.

- **Agrupado por lista**; por partida: **fecha y hora**, **nivel de
  dificultad**, tipo de letra, **tiempo `mm:ss`**, nº de fichas.
- **Récord** (medalla) por lista; las partidas que marcan el mejor tiempo se
  resaltan.
- **Borrar historial** (con confirmación).
- **Persistencia:** histórico en SQLite local; sobrevive a reinicios; las
  partidas antiguas sin nivel cuentan como **Piedra**.

---

## Principios transversales
- **Offline 100 %**, datos en el dispositivo; nada sale de la app.
- **Sin texto a voz**; solo efectos de sonido cortos.
- **Accesibilidad infantil:** botones/fichas grandes, áreas amplias, feedback
  visual+sonoro, movimiento suave, paleta pastel.
- **Seguridad del modo padre:** acceso por pulsación larga de 3 s; el modo juego
  no expone edición ni estadísticas.

> Detalle de arquitectura técnica, modelo de datos y motor de juego:
> [`ARQUITECTURA_TECNICA.md`](ARQUITECTURA_TECNICA.md).
