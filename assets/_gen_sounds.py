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

import math
import random
import struct
import wave
import os

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), 'sounds')
os.makedirs(OUT, exist_ok=True)


def write_wav(name, samples):
    path = os.path.join(OUT, name)
    with wave.open(path, 'w') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = b''.join(struct.pack('<h', int(max(-1.0, min(1.0, s)) * 32767)) for s in samples)
        w.writeframes(frames)
    print('OK', name, len(samples))


def tone(freq, dur, vol=0.5, attack=0.005, release=None, shape='sine'):
    n = int(SR * dur)
    release = dur if release is None else release
    out = []
    for i in range(n):
        t = i / SR
        if shape == 'square':
            v = 1.0 if math.sin(2 * math.pi * freq * t) >= 0 else -1.0
        elif shape == 'triangle':
            v = 2.0 * abs(2.0 * (t * freq - math.floor(t * freq + 0.5))) - 1.0
        else:
            v = math.sin(2 * math.pi * freq * t)
        # envolvente
        a = min(1.0, t / attack) if attack > 0 else 1.0
        r = min(1.0, max(0.0, (dur - t) / release)) if release > 0 else 1.0
        out.append(v * vol * a * r)
    return out


def mix(*tracks):
    length = max(len(t) for t in tracks)
    out = [0.0] * length
    for t in tracks:
        for i, s in enumerate(t):
            out[i] += s
    peak = max(1e-6, max(abs(x) for x in out))
    if peak > 1.0:
        out = [x / peak for x in out]
    return out


def shift(track, offset_sec):
    return [0.0] * int(SR * offset_sec) + track


def pad_end(track, total_sec):
    target = int(SR * total_sec)
    if len(track) < target:
        return track + [0.0] * (target - len(track))
    return track[:target]


# --- acierto: acorde alegre de dos notas ---
acierto = mix(tone(880, 0.12, 0.45), tone(1320, 0.12, 0.35, attack=0.004))
acierto = pad_end(acierto, 0.18)
write_wav('acierto.wav', acierto)

# --- error: "bum" suave y grave, no agresivo ---
err = tone(180, 0.16, 0.4, attack=0.004, release=0.12, shape='triangle')
# ligera caída de tono
n = len(err)
err = [err[i] * (1.0 - 0.3 * i / n) for i in range(n)]
write_wav('error.wav', pad_end(err, 0.20))

# --- pantalla completada: arpegio corto ---
notes = [523.25, 659.25, 783.99]
arp = mix(*[shift(tone(f, 0.14, 0.4), i * 0.07) for i, f in enumerate(notes)])
write_wav('pantalla.wav', pad_end(arp, 0.45))

# --- victoria: fanfarria alegre ---
fan = []
seq = [(523.25, 0.14), (523.25, 0.14), (523.25, 0.14), (659.25, 0.30),
       (587.33, 0.14), (659.25, 0.30), (783.99, 0.5)]
t = 0.0
for f, d in seq:
    fan.append(shift(tone(f, d, 0.45), t))
    t += d * 0.92
victoria = mix(*fan)
write_wav('victoria.wav', pad_end(victoria, t + 0.4))

# --- aplausos / celebración final: ruido en ráfagas ---
random.seed(7)
claps = [0.0] * int(SR * 1.2)
num_claps = 28
for _ in range(num_claps):
    start = random.randint(0, len(claps) - int(SR * 0.05))
    burst_len = int(SR * random.uniform(0.02, 0.05))
    amp = random.uniform(0.25, 0.6)
    for i in range(burst_len):
        idx = start + i
        if idx < len(claps):
            env = math.exp(-3.0 * i / burst_len)
            claps[idx] += random.uniform(-1, 1) * amp * env
# mezclar con un poco de brillo
shimmer = tone(2000, 1.2, 0.04, attack=0.3, release=0.5)
aplausos = mix(claps, shimmer)
peak = max(1e-6, max(abs(x) for x in aplausos))
aplausos = [x / peak * 0.9 for x in aplausos]
write_wav('aplausos.wav', aplausos)

print('Sonidos generados en', OUT)
