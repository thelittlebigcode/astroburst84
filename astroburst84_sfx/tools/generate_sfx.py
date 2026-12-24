#!/usr/bin/env python3
"""Sintetizador de los SFX de ASTRO BURST '84.  Uso: python3 generate_sfx.py [carpeta_salida]
Salida: WAV PCM 16-bit, 44.1 kHz, mono. Sintetiza a 4x y diezma para evitar aliasing."""
import sys, os, wave
import numpy as np
from scipy.signal import resample_poly, butter, sosfilt

SR, OS = 44100, 4
FS = SR * OS
rng = np.random.default_rng(1984)

def T(d): return np.arange(int(round(d * FS))) / FS
def phase(f, t):
    f = np.broadcast_to(f, t.shape)
    return np.cumsum(f) / FS
def sweep(a, b, t): return a * (b / a) ** (t / max(t[-1], 1e-9))
def sq(f, t, duty=0.5):
    return np.where(np.mod(phase(f, t), 1) < duty, 1.0, -1.0) - (2 * duty - 1)
def tri(f, t): return 2 * np.abs(2 * np.mod(phase(f, t) + 0.25, 1) - 1) - 1
def saw(f, t): return 2 * np.mod(phase(f, t), 1) - 1
def sine(f, t): return np.sin(2 * np.pi * phase(f, t))
def fm(f, t, ratio=2.0, index=1.0):
    f = np.broadcast_to(f, t.shape)
    return np.sin(2 * np.pi * phase(f, t) + index * np.sin(2 * np.pi * phase(f * ratio, t)))
def noise(t, rate=FS):
    """Ruido blanco; con rate bajo suena a NES (sample & hold)."""
    step = max(1, int(FS / rate))
    return np.repeat(rng.uniform(-1, 1, len(t) // step + 1), step)[:len(t)]
def lp(x, f, order=2): return sosfilt(butter(order, f, "low", fs=FS, output="sos"), x)
def hp(x, f, order=2): return sosfilt(butter(order, f, "high", fs=FS, output="sos"), x)
def bp(x, lo, hi): return sosfilt(butter(2, [lo, hi], "band", fs=FS, output="sos"), x)
def env(t, a=0.002, curve=2.0, hold=0.0):
    d = t[-1]
    attack = np.clip(t / max(a, 1e-4), 0, 1)
    decay = np.clip(1 - np.clip(t - hold, 0, None) / max(d - hold, 1e-4), 0, 1) ** curve
    return attack * decay
def mix(total, *parts):
    """parts = (inicio_en_segundos, señal)"""
    out = np.zeros(int(round(total * FS)))
    for start, sig in parts:
        i = int(round(start * FS))
        n = min(len(sig), len(out) - i)
        if n > 0: out[i:i + n] += sig[:n]
    return out
def echo(x, delay, gain):
    d = int(delay * FS); y = x.copy(); y[d:] += x[:-d] * gain; return y

def note(f, d, kind="sq", duty=0.5, curve=1.0, a=0.003, hold=0.0):
    t = T(d)
    w = {"sq": lambda: sq(f, t, duty), "tri": lambda: tri(f, t), "sine": lambda: sine(f, t),
         "bell": lambda: fm(f, t, 3.5, 1.6 * np.exp(-t * 14))}[kind]()
    return w * env(t, a, curve, hold)

C4, Eb4, F4, G4 = 261.63, 311.13, 349.23, 392.00
C5, E5, G5, B5, C6, E6, G6 = 523.25, 659.25, 783.99, 987.77, 1046.50, 1318.51, 1567.98
S = {}
def sfx(peak_db, lowpass=14000):
    def deco(fn):
        S[fn.__name__] = (fn, peak_db, lowpass); return fn
    return deco

# ---------- 1. UI ----------
@sfx(-9, 9000)
def ui_click():
    t = T(.05); return sq(sweep(900, 1200, t), t) * env(t, .0005, 1.5)
@sfx(-9)
def pause():
    return echo(mix(.12, (0, note(C5, .045, duty=.25, curve=.6)), (.042, note(G5, .05, duty=.25))), .03, .3)
@sfx(-6)
def insert_coin():
    a = note(B5, .07, curve=.3) * .7 + note(B5, .07, "bell") * .5
    b = note(E6, .18, curve=1.6) * .7 + note(E6, .18, "bell") * .5
    return mix(.25, (0, a), (.07, b))
def _tick(f): return note(f, .08, "tri", curve=2) + note(f, .08, duty=.5, curve=3) * .25
@sfx(-9, 7000)
def continue_tick(): return _tick(440)
@sfx(-7, 8000)
def continue_tick_urgent(): return _tick(660)
@sfx(-6)
def continue_accept():
    return mix(.3, (0, note(C5, .09, curve=.5)), (.07, note(E5, .09, curve=.5)), (.14, note(G5, .16, curve=1.2)))

# ---------- 2. Disparos del jugador ----------
@sfx(-12, 4500)
def shot_ship1():
    t = T(.08); f = sweep(880, 260, t)
    return (tri(f, t) * .8 + sq(f, t, .25) * .25) * env(t, .006, 1.8)
@sfx(-13, 8000)
def shot_ship2():
    t = T(.065); f = sweep(1500, 420, t)
    return (fm(f, t, 1.41, 1.3) * .8 + lp(saw(f, t), 5000) * .25) * env(t, .004, 1.7)
@sfx(-10, 3000)
def shot_ship3():
    t = T(.095); f = sweep(420, 140, t)
    body = (sine(f, t) * .7 + tri(f, t) * .35) * (1 + .3 * sine(55, t))
    return (body + bp(noise(t), 400, 1800) * .18) * env(t, .006, 1.6)

# ---------- 3. Hyper ----------
@sfx(-5)
def hyper_ready():
    n = lambda f, d, c: note(f, d, duty=.5, curve=c) * .4 + note(f, d, "bell", curve=c) * .8
    return mix(.35, (0, n(E5 * 1.0, .1, .6)), (.08, n(G5, .1, .6)), (.16, n(C6, .19, 1.4)))
@sfx(-4)
def hyper_ship1():
    d = 1.35; t = T(.35)
    whoosh = (bp(noise(t), 500, 5000) * .5 + tri(sweep(120, 900, t), t) * .5) * (t / .35) ** 1.5 * np.clip((.35 - t) / .02, 0, 1)
    t2 = T(1.0)
    boom = fm(sweep(130, 55, t2), t2, .5, 3 * np.exp(-t2 * 3) + .5) * env(t2, .004, 1.4)
    spark = [(.36 + i * .055, note([C6, E6, G6, E6 * 1.5][i % 4], .09, duty=.25, curve=2) * .3 * (1 - i / 18)) for i in range(16)]
    return mix(d, (0, whoosh), (.33, boom), (.33, bp(noise(t2), 200, 2500) * env(t2, .002, 4) * .5), *spark)
def _beam(t):
    vib = 1 + .012 * sine(11, t)
    return (fm(220 * vib, t, 1.0, 2.2) * .6 + sq(440 * vib, t, .25) * .18 + sine(880 * vib, t) * .15
            + bp(noise(t), 2000, 7000) * .06) * (1 + .12 * sine(23, t))
@sfx(-6, 9000)
def hyper_ship2():
    t = T(1.9); x = _beam(t)
    start = T(.12)
    x[:len(start)] += sq(sweep(200, 1760, start), start, .25) * env(start, .002, 1) * .35
    return x * np.clip(t / .02, 0, 1) * np.clip((1.9 - t) / .25, 0, 1)
@sfx(-7, 9000)
def hyper_ship2_loop():
    # 1 s exacto: todas las frecuencias/LFO son enteras, así que el bucle no chasquea
    return _beam(T(1.0))
@sfx(-4, 8000)
def hyper_ship3():
    t = T(1.4)
    sub = sine(sweep(110, 30, t), t) * env(t, .01, 1.3) + tri(sweep(220, 60, t), t) * env(t, .01, 2.5) * .4
    src = noise(t); wave_ = np.zeros_like(t); n = int(.02 * FS)
    centers = 250 + 2600 * np.sin(np.pi * t / 1.4) ** 2
    zi = None
    for i in range(0, len(t), n):
        c = centers[i]; sos = butter(2, [c * .6, c * 1.6], "band", fs=FS, output="sos")
        if zi is None: zi = np.zeros((sos.shape[0], 2))
        wave_[i:i + n], zi = sosfilt(sos, src[i:i + n], zi=zi)
    return sub * .8 + wave_ * np.sin(np.pi * np.clip(t / 1.4, 0, 1)) ** .7 * 1.1

# ---------- 4. Enemigos y jefes ----------
@sfx(-14, 2500)
def enemy_shot():
    t = T(.06); f = sweep(500, 180, t)
    return (tri(f, t) * .7 + sq(f, t) * .25) * env(t, .003, 1.5)
@sfx(-10, 5000)
def enemy_beam():
    t = T(.25); f = sweep(700, 900, t)
    return lp(saw(f, t) * (.7 + .3 * sq(60, t)), 3500) * env(t, .006, 1.0, .15)
@sfx(-9, 6000)
def meteor_hit():
    t = T(.06)
    return bp(noise(t), 300, 600) * env(t, .001, 2) * 2 + sine(110, t) * env(t, .002, 1.5)
@sfx(-9, 8000)
def boss_warning():
    t = T(1.2); f = np.where(np.mod(t, .3) < .15, 440, 880)
    return sq(f, t) * (.65 + .35 * np.abs(np.sin(np.pi * t / .15))) * np.clip(t / .005, 0, 1) * np.clip((1.2 - t) / .08, 0, 1)
@sfx(-7, 8000)
def boss_charge():
    t = T(.8); f = sweep(200, 1400, t)
    return fm(f, t, .5, .3 + 4 * (t / .8) ** 2) * (.3 + .7 * t / .8) * np.clip(t / .01, 0, 1) * np.clip((.8 - t) / .03, 0, 1)
@sfx(-8, 4000)
def boss_shot():
    t = T(.14); f = sweep(320, 90, t)
    return (sq(f, t) * .7 + noise(t, 8000) * .3) * env(t, .002, 1.4)
@sfx(-5, 6000)
def boss_beam():
    t = T(1.4); f = 82 * (1 + .03 * sine(7, t))
    x = fm(f, t, 1.5, 3.5) * .6 + saw(f * 1.01, t) * .25 + bp(noise(t, 11025), 150, 1800) * .7
    return x * (.8 + .2 * sine(17, t)) * np.clip(t / .04, 0, 1) * np.clip((1.4 - t) / .35, 0, 1)

# ---------- 5. Explosiones, daño y coleccionables ----------
@sfx(-12, 7000)
def hit():
    t = T(.035)
    return (hp(noise(t), 2000) * .6 + sq(300, t) * .5 + fm(1200, t, 1.41, 2) * .3) * env(t, .0005, 2)
def _boom(d, f0, f1, rate, nlp, curve):
    t = T(d)
    n = lp(noise(t, rate), nlp)
    return (n * .8 + tri(sweep(f0, f1, t), t) * .8 + sine(sweep(f0, f1, t), t) * .3) * env(t, .001, curve)
@sfx(-6, 7000)
def explosion_small(): return _boom(.22, 180, 45, 11025, 5000, 2.0)
@sfx(-4, 6000)
def explosion_big(): return _boom(.4, 120, 30, 7000, 3200, 1.7)
@sfx(-2, 7000)
def explosion_boss():
    t = T(.75)
    return mix(1.2, (0, _boom(.3, 180, 45, 11025, 5000, 2) * .7), (.16, _boom(.3, 150, 40, 8000, 4000, 2) * .7),
               (.31, _boom(.35, 130, 35, 9000, 4500, 2) * .8), (.45, _boom(.75, 110, 25, 5000, 2500, 1.6)),
               (.45, sine(sweep(70, 25, t), t) * env(t, .005, 1.3) * .7))
@sfx(-3, 8000)
def explosion_player():
    t = T(.55); f = sweep(600, 50, t)
    x = np.tanh(fm(f, t, .73, 5) * 2) * .6 + noise(t, sweep(12000, 2500, t)[0]) * .45 * (.6 + .4 * sq(31, t))
    return x * env(t, .001, 1.4)
@sfx(-6, 6000)
def player_damage():
    t = T(.2); f = sweep(280, 70, t)
    return (sq(f, t) * .6 + noise(t, 6000) * .45) * env(t, .001, 1.3)
@sfx(-13, 9000)
def graze():
    t = T(.028); f = sweep(2200, 2800, t)
    return (sq(f, t, .25) * .6 + tri(f, t) * .5) * env(t, .001, 1.2)
@sfx(-8, 9000)
def powerup():
    return mix(.18, *[(i * .05, note(f, .08, "tri", curve=1) + note(f, .08, duty=.25, curve=1.5) * .35) for i, f in enumerate([E5, G5, C6])])
@sfx(-6)
def weapon_up():
    n = lambda f, d: note(f, d, duty=.25, curve=1) + note(f, d, "tri") * .5
    return mix(.32, (0, n(C5, .075)), (.06, n(E5, .075)), (.12, n(G5, .075)), (.18, n(C6, .14)))
@sfx(-7, 7000)
def heal():
    return mix(.25, *[(i * .055, note(f, .13, "sine", curve=1.5, a=.008) + note(f * 2, .13, "tri", curve=3) * .2) for i, f in enumerate([C5, G5, E6])])
@sfx(-8, 9000)
def shield():
    t = T(.28); f = sweep(350, 1500, t) * (1 + .03 * sine(25, t))
    return (fm(f, t, 2.0, .9) * .6 + tri(f * 1.5, t) * .3) * env(t, .02, 1.0, .12)
@sfx(-8, 12000)
def freeze():
    return mix(.3, *[(i * .04, note(f, .3 - i * .04, "bell", curve=2)) for i, f in enumerate([E6 * 1.5, C6 * 1.5, G5 * 1.5, E5 * 1.5])])
@sfx(-3, 10000)
def bomb():
    t = T(.45); s = T(.12)
    wave_ = lp(noise(t, 14000), 3500) * env(t, .012, 1.8) + sine(sweep(160, 35, t), t) * env(t, .003, 1.4)
    return mix(.45, (0, wave_), (0, fm(sweep(3000, 1200, s), s, 2.0, 1) * env(s, .001, 2) * .5))
@sfx(-5)
def victory():
    def n(f, d, c=.6): return note(f, d, duty=.25, curve=c) * .7 + note(f / 2, d, "tri", curve=c) * .6
    return mix(1.5, (0, n(G5, .15)), (.14, n(G5, .15)), (.28, n(G5, .15)), (.42, n(C6, .36)),
               (.76, n(G5, .18)), (.93, n(C6, .57, 1.2)), (.93, note(E6, .57, "tri", curve=1.2) * .5))
@sfx(-5, 8000)
def gameover():
    def n(f, d, c): 
        t = T(d); v = f * (1 + .008 * sine(6, t))
        return (sq(v, t, .5) * .5 + tri(v / 2, t) * .6) * env(t, .006, c)
    return mix(1.2, (0, n(G4, .25, .5)), (.24, n(F4, .25, .5)), (.48, n(Eb4, .25, .5)), (.72, n(C4, .48, 1.2)))

def render(name):
    fn, peak_db, cut = S[name]
    x = fn()
    loop = name.endswith("_loop")
    if loop:   # filtrar en régimen estacionario y conservar la última vuelta
        x = np.tile(x, 3)
    x = lp(x, cut)
    x = resample_poly(x, 1, OS)
    if loop:
        x = x[SR:2 * SR]
    else:
        x = x - np.mean(x)
        fi, fo = int(.0007 * SR), int(.004 * SR)
        x[:fi] *= np.linspace(0, 1, fi); x[-fo:] *= np.linspace(1, 0, fo)
    return x / np.max(np.abs(x)) * 10 ** (peak_db / 20)

if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "assets/sfx"
    os.makedirs(out, exist_ok=True)
    for name in S:
        x = render(name)
        with wave.open(os.path.join(out, name + ".wav"), "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
            w.writeframes((x * 32767).astype("<i2").tobytes())
        print(f"{name:22s} {len(x)/SR*1000:6.0f} ms  pico {20*np.log10(np.abs(x).max()):6.1f}  rms {20*np.log10(np.sqrt(np.mean(x*x))):6.1f}")
    print(len(S), "archivos")
