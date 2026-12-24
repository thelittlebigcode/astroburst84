"""Genera los efectos retro de Astroburst84 (WAV 16 bits mono, 22050 Hz). Uso: python tools/make_sfx.py"""
import os, wave
import numpy as np
R = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sfx')
rng = np.random.default_rng(1984)

def T(d): return np.arange(int(R * d)) / R

def osc(f, d, kind='sq', duty=0.5, vib=0.0, vrate=8.0):
    """f: frecuencia fija, par (inicio, fin) o arreglo."""
    t = T(d)
    if isinstance(f, tuple): f = f[0] * (f[1] / f[0]) ** (t / d)
    f = np.broadcast_to(f, t.shape) * (1 + vib * np.sin(2 * np.pi * vrate * t))
    ph = (np.cumsum(f) / R) % 1.0
    if kind == 'sq': return np.where(ph < duty, 1.0, -1.0)
    if kind == 'tri': return np.round((4 * np.abs(ph - 0.5) - 1) * 7) / 7  # triángulo de 4 bits (NES)
    return np.sin(2 * np.pi * ph)

def noise(d, f):
    """Ruido por muestreo y retención: f baja = grave y granulado."""
    t = T(d)
    if isinstance(f, tuple): f = f[0] * (f[1] / f[0]) ** (t / d)
    idx = (np.cumsum(np.broadcast_to(f, t.shape)) / R).astype(int)
    return rng.choice([-1.0, -0.5, 0.5, 1.0], idx[-1] + 1)[idx]

def dec(x, p=2.0): return x * (1 - np.arange(len(x)) / len(x)) ** p

def fade(x, a=0.004, r=0.02):
    n, m = int(R * a), int(R * r)
    x = x.copy(); x[:n] *= np.linspace(0, 1, n); x[-m:] *= np.linspace(1, 0, m)
    return x

def mix(*parts):
    """parts: (señal, ganancia, inicio en s)."""
    n = max(int(s * R) + len(x) for x, g, s in parts)
    out = np.zeros(n)
    for x, g, s in parts:
        i = int(s * R); out[i:i + len(x)] += x * g
    return out

def jingle(notes, step, duty=0.25, tail=0.12):
    parts = []
    for i, n in enumerate(notes):
        d = step + (tail if i == len(notes) - 1 else 0.0)
        parts += [(dec(osc(n, d, 'sq', duty), 0.8), 0.6, i * step), (dec(osc(n / 2, d, 'tri'), 0.8), 0.4, i * step)]
    return mix(*parts)

def save(name, x, peak=0.8):
    x = fade(x)
    x = x / np.max(np.abs(x)) * peak
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes((x * 32767).astype('<i2').tobytes())
    return x

C5, D5, E5, F5, G5, A5, C6, E6, G6 = 523, 587, 659, 698, 784, 880, 1047, 1319, 1568
S = {}
# --- Disparos de las 3 naves ---
S['shot_ship1'] = mix((dec(osc((900, 420), 0.09, 'sq', 0.5)), .6, 0), (dec(osc((1800, 900), 0.05, 'tri')), .5, 0))
S['shot_ship2'] = mix((dec(osc((2400, 300), 0.11, 'sq', 0.125)), .8, 0), (dec(noise(0.03, 9000)), .3, 0))
S['shot_ship3'] = dec(osc((300, 720), 0.14, 'tri', vib=0.18, vrate=34), 1.2)
# --- Ataques especiales: 4 s, igual que HYPER_DURATION ---
# Nave 1: ráfagas radiales cada 0.14 s
p = [(dec(osc((200, 1600), 0.35, 'sq', 0.25)), .8, 0), (osc(98, 4.0, 'tri'), .25, 0)]
for k in range(28):
    p += [(dec(osc((1500 - (k % 4) * 140, 380), 0.12, 'sq', 0.25)), .5, k * 0.14), (dec(noise(0.05, (8000, 2000))), .25, k * 0.14)]
S['hyper_ship1'] = fade(mix(*p)[:R * 4], r=0.35)
# Nave 2: súper láser continuo
t = T(4.0); sweep = np.minimum(t / 0.3, 1) * 640 + 220
S['hyper_ship2'] = fade(mix((osc(sweep, 4.0, 'sq', 0.25, 0.09, 14), .4, 0), (osc(sweep * 1.505, 4.0, 'sq', 0.125, 0.06, 21), .2, 0),
                            (osc(110, 4.0, 'tri'), .45, 0), (noise(4.0, 11000), .1, 0), (dec(noise(0.4, (9000, 500))), .5, 0)), r=0.4)
# Nave 3: marea de ondas cada 0.13 s
p = [(osc(131, 4.0, 'tri', vib=0.05, vrate=4), .3, 0)]
for k in range(30):
    p.append((fade(dec(osc((260 + (k % 5) * 45, 760 + (k % 5) * 60), 0.2, 'tri', vib=0.12, vrate=28), 1.0)), .55, k * 0.13))
S['hyper_ship3'] = fade(mix(*p)[:R * 4], r=0.4)
S['hyper_ready'] = jingle([G5, C6, G5, C6, E6], 0.06, 0.125)
# --- Enemigos y jefes ---
S['enemy_shot'] = dec(osc((520, 190), 0.10, 'sq', 0.125))
S['enemy_beam'] = dec(mix((osc((700, 180), 0.5, 'sq', 0.25, 0.1, 30), .6, 0), (noise(0.5, 7000), .2, 0)), 1.2)
S['boss_shot'] = mix((dec(osc((330, 90), 0.18, 'sq', 0.5)), .6, 0), (dec(noise(0.10, (3000, 600))), .5, 0))
S['boss_charge'] = osc((110, 990), 1.2, 'sq', 0.25, 0.08, 18) * np.linspace(0.2, 1, int(R * 1.2))
S['boss_beam'] = fade(mix((osc(92, 0.8, 'sq', 0.25, 0.2, 40), .6, 0), (noise(0.8, (6000, 1500)), .45, 0), (osc((600, 140), 0.8, 'tri'), .4, 0)), r=0.25)
S['boss_warning'] = mix(*[(fade(osc((330, 660), 0.3, 'sq', 0.5)), .6, i * 0.4) for i in range(4)])
# --- Explosiones ---
def boom(d, f0, f1, sub):
    return mix((dec(noise(d, (f0, f1)), 1.8), .8, 0), (dec(osc((sub, sub * 0.3), d, 'tri'), 1.5), .7, 0))
S['explosion_small'] = boom(0.30, 9000, 700, 190)
S['explosion_big'] = boom(0.60, 6000, 300, 140)
S['explosion_boss'] = mix((boom(1.8, 5000, 120, 110), 1.0, 0), *[(boom(0.35, 8000, 600, 200), .6, s) for s in (0.12, 0.34, 0.55, 0.83, 1.1)])
S['explosion_player'] = mix((boom(0.9, 7000, 200, 160), .8, 0), (dec(osc((880, 55), 0.9, 'sq', 0.5, 0.1, 12), 1.0), .5, 0))
S['hit'] = mix((dec(osc((260, 70), 0.22, 'sq', 0.5)), .7, 0), (dec(noise(0.14, 2500)), .5, 0))
S['graze'] = dec(osc((1400, 2300), 0.05, 'sq', 0.5), 1.0)
S['bomb'] = mix((dec(osc((1600, 200), 0.25, 'sq', 0.25), 0.3), .5, 0), (boom(1.3, 8000, 150, 120), 1.0, 0.22))
# --- Objetos ---
S['powerup'] = jingle([C5, E5, G5, C6, E6], 0.045)
S['weapon_up'] = jingle([G5, D5, G5, A5, D5 * 2, G6], 0.055, 0.5)
S['heal'] = jingle([E5, G5, C6, G5, E6], 0.07, 0.5)
S['shield'] = mix((dec(osc((200, 800), 0.6, 'tri', vib=0.1, vrate=24), 0.7), .8, 0), (dec(osc((400, 1600), 0.6, 'sq', 0.125), 1.0), .25, 0))
S['freeze'] = mix(*[(dec(osc(n, 0.18, 'tri'), 1.2), .6, i * 0.07) for i, n in enumerate([2093, 1760, 1568, 1319, 1047, 880])])
# --- Interfaz y partida ---
S['ui_click'] = dec(osc((880, 440), 0.06, 'sq', 0.5), 1.0)
S['pause'] = jingle([E6, C6, E6, C6], 0.06, 0.5, 0.0)
S['insert_coin'] = jingle([988, 1319], 0.08, 0.5, 0.3)
S['victory'] = jingle([C5, C5, C5, C5, 415, 466, C5, 466, C5], 0.12, 0.25, 0.5)
S['gameover'] = jingle([392, 349, 311, 262, 196], 0.2, 0.5, 0.5)
S['tv_static'] = fade(noise(0.42, 14000), r=0.1)

os.makedirs(OUT, exist_ok=True)
full = [save(n, x) for n, x in S.items()]
demo = os.environ.get('SFX_DEMO')
if demo:  # muestrario: todos seguidos
    gap = np.zeros(int(R * 0.45))
    y = np.concatenate([np.concatenate([x, gap]) for x in full])
    with wave.open(demo, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((y * 32767 * 0.8).astype('<i2').tobytes())
    at = 0.0
    for n, x in zip(S, full):
        print('%d:%02d %s %.2fs' % (at // 60, at % 60, n, len(x) / R)); at += (len(x) + len(gap)) / R
