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

"""Genera ilustraciones PNG sencillas (flat design) para la lista 'Animales con dibujo'.

No requiere acceso a ningún servicio externo. Cada animal es una cara/figura
simple y reconocible, con fondo pastel.
"""
import os
from PIL import Image, ImageDraw

SIZE = 256
OUT = os.path.join(os.path.dirname(__file__), 'seed_images')
os.makedirs(OUT, exist_ok=True)

# Paleta pastel
CREAM = (250, 248, 245, 255)
SKY = (168, 218, 220, 255)
MINT = (183, 228, 199, 255)
CORAL = (255, 173, 173, 255)
YELLOW = (253, 255, 182, 255)

INK = (74, 74, 74, 255)
WHITE = (255, 255, 255, 255)
BLACK = (60, 60, 60, 255)


def canvas(bg):
    img = Image.new('RGBA', (SIZE, SIZE), bg)
    return img, ImageDraw.Draw(img)


def ellipse(d, box, fill, outline=None, width=0):
    d.ellipse(box, fill=fill, outline=outline, width=width)


def eyes(d, cx, cy, dx=26, r=9, pupil=5):
    for ex in (cx - dx, cx + dx):
        ellipse(d, (ex - r, cy - r, ex + r, cy + r), WHITE, INK, 2)
        ellipse(d, (ex - pupil, cy - pupil, ex + pupil, cy + pupil), INK)
        # brillo
        ellipse(d, (ex - pupil + 2, cy - pupil, ex - pupil + 5, cy - pupil + 3), WHITE)


def nose(d, cx, cy, color, r=7):
    d.polygon([(cx - r, cy - r // 2), (cx + r, cy - r // 2), (cx, cy + r)], fill=color)


def save(img, name):
    img.convert('RGB').save(os.path.join(OUT, name), 'PNG')
    print('OK', name)


# ---------------------------------------------------------------- gato
img, d = canvas(MINT)
# orejas
d.polygon([(66, 96), (86, 56), (116, 92)], fill=(231, 130, 90, 255))
d.polygon([(190, 96), (170, 56), (140, 92)], fill=(231, 130, 90, 255))
d.polygon([(76, 88), (86, 66), (104, 88)], fill=(255, 182, 193, 255))
d.polygon([(180, 88), (170, 66), (152, 88)], fill=(255, 182, 193, 255))
# cabeza
ellipse(d, (48, 70, 208, 216), (231, 130, 90, 255))
eyes(d, 128, 128, dx=30, r=12, pupil=6)
nose(d, 128, 152, (255, 182, 193, 255), r=8)
# boca
d.line([(128, 160), (128, 170)], fill=INK, width=3)
d.arc((108, 150, 128, 178), start=10, end=90, fill=INK, width=3)
d.arc((128, 150, 148, 178), start=90, end=170, fill=INK, width=3)
# bigotes
for y in (156, 168):
    d.line([(70, y), (104, y + 2)], fill=INK, width=2)
    d.line([(152, y + 2), (186, y)], fill=INK, width=2)
save(img, 'gato.png')

# ---------------------------------------------------------------- perro
img, d = canvas(SKY)
BROWN = (150, 100, 60, 255)
# orejas caídas
ellipse(d, (36, 96, 84, 190), BROWN)
ellipse(d, (172, 96, 220, 190), BROWN)
# cabeza
ellipse(d, (56, 64, 200, 208), (181, 136, 90, 255))
# hocico
ellipse(d, (92, 140, 164, 200), (230, 200, 170, 255))
eyes(d, 128, 118, dx=30, r=11, pupil=6)
nose(d, 128, 158, INK, r=9)
d.arc((104, 168, 152, 196), start=10, end=170, fill=INK, width=3)
# lengua
d.ellipse((116, 190, 140, 210), fill=(231, 130, 130, 255))
save(img, 'perro.png')

# ---------------------------------------------------------------- leon
img, d = canvas(YELLOW)
# melena
ellipse(d, (28, 44, 228, 232), (200, 150, 60, 255))
# mechones
import math
for a in range(0, 360, 30):
    rad = math.radians(a)
    x = 128 + int(100 * math.cos(rad))
    y = 128 + int(100 * math.sin(rad))
    ellipse(d, (x - 14, y - 14, x + 14, y + 14), (200, 150, 60, 255))
# cabeza
ellipse(d, (70, 70, 186, 186), (231, 190, 130, 255))
eyes(d, 128, 116, dx=26, r=11, pupil=6)
nose(d, 128, 142, INK, r=8)
d.arc((108, 138, 148, 172), start=10, end=170, fill=INK, width=3)
save(img, 'leon.png')

# ---------------------------------------------------------------- pato
img, d = canvas(MINT)
YEL = (250, 215, 70, 255)
ORANGE = (240, 150, 60, 255)
# cuerpo
ellipse(d, (56, 150, 200, 228), YEL)
# cabeza
ellipse(d, (86, 56, 170, 150), YEL)
# pico
d.polygon([(150, 104), (214, 116), (150, 134)], fill=ORANGE)
d.line([(150, 119), (210, 119)], fill=(200, 110, 30, 255), width=2)
# ojo
ellipse(d, (116, 96, 136, 116), WHITE, INK, 2)
ellipse(d, (122, 102, 130, 110), INK)
save(img, 'pato.png')

# ---------------------------------------------------------------- vaca
img, d = canvas(SKY)
WHITE2 = (255, 255, 255, 255)
PINK = (231, 150, 150, 255)
GREY = (90, 90, 90, 255)
# cuernos
d.polygon([(70, 78), (56, 52), (86, 66)], fill=(230, 220, 200, 255))
d.polygon([(186, 78), (200, 52), (170, 66)], fill=(230, 220, 200, 255))
# orejas
ellipse(d, (44, 92, 78, 122), PINK)
ellipse(d, (178, 92, 212, 122), PINK)
# cabeza
ellipse(d, (62, 72, 194, 200), WHITE2)
# manchas
ellipse(d, (78, 88, 112, 120), BLACK)
ellipse(d, (150, 150, 186, 186), BLACK)
# hocico
ellipse(d, (96, 152, 160, 196), PINK)
ellipse(d, (112, 168, 128, 184), GREY)
ellipse(d, (136, 168, 152, 184), GREY)
eyes(d, 128, 118, dx=30, r=10, pupil=5)
save(img, 'vaca.png')

# ---------------------------------------------------------------- rana
img, d = canvas(MINT)
GREEN = (110, 190, 120, 255)
# ojos saltones
ellipse(d, (74, 56, 118, 100), GREEN)
ellipse(d, (138, 56, 182, 100), GREEN)
ellipse(d, (86, 68, 108, 90), WHITE, INK, 2)
ellipse(d, (148, 68, 170, 90), WHITE, INK, 2)
ellipse(d, (93, 75, 101, 83), INK)
ellipse(d, (155, 75, 163, 83), INK)
# cabeza
ellipse(d, (58, 88, 198, 200), GREEN)
# boca ancha
d.arc((66, 108, 190, 184), start=5, end=175, fill=(60, 130, 70, 255), width=4)
save(img, 'rana.png')

# ---------------------------------------------------------------- oso
img, d = canvas(CREAM)
BROWNB = (150, 105, 70, 255)
# orejas
ellipse(d, (62, 52, 98, 88), BROWNB)
ellipse(d, (158, 52, 194, 88), BROWNB)
ellipse(d, (72, 62, 88, 78), (110, 75, 50, 255))
ellipse(d, (168, 62, 184, 78), (110, 75, 50, 255))
# cabeza
ellipse(d, (58, 78, 198, 212), BROWNB)
# hocico
ellipse(d, (96, 138, 160, 196), (190, 150, 110, 255))
eyes(d, 128, 116, dx=28, r=10, pupil=5)
nose(d, 128, 152, INK, r=9)
d.arc((112, 156, 144, 184), start=10, end=170, fill=INK, width=3)
save(img, 'oso.png')

# ---------------------------------------------------------------- pez
img, d = canvas(SKY)
FISH = (255, 150, 90, 255)
# cola
d.polygon([(150, 128), (228, 86), (228, 170)], fill=FISH)
# cuerpo
ellipse(d, (52, 86, 176, 172), FISH)
# aleta dorsal
d.polygon([(108, 86), (132, 52), (150, 86)], fill=(240, 120, 70, 255))
# aleta inferior
d.polygon([(108, 172), (128, 200), (150, 172)], fill=(240, 120, 70, 255))
# escamas
d.arc((92, 110, 130, 150), start=90, end=270, fill=(240, 120, 70, 255), width=3)
# ojo
ellipse(d, (78, 112, 100, 134), WHITE, INK, 2)
ellipse(d, (84, 118, 94, 128), INK)
# boca
d.line([(52, 128), (60, 128)], fill=INK, width=3)
save(img, 'pez.png')

print('Imágenes de semilla generadas en', OUT)
