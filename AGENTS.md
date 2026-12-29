# Reglas del Proyecto: Astro Burst '84 (Godot 4)

## 1. Visión: Calidad "PREMIUM" en Móviles
**Astro Burst '84** es un *shoot 'em up* vertical retro inspirado en los años 80, diseñado como producto de pago **Premium** (sin anuncios ni compras integradas agresivas).

### Pilares Implementados en V1:
1. **Sensación Táctil Háptica**: Micro-vibraciones (`Haptics.pulse_light/medium/heavy`) configurables (ON/OFF) desde Ajustes.
2. **Presentación Retro**: Menú estilo arcade con filtro CRT (ON/OFF), tarjetas de historia ilustradas (ES/EN), mapa galáctico en espiral y 11 jefes animados por piezas.
3. **Rendimiento 60 / 90 / 120 FPS**: Negociación automática de tasa de refresco mediante `MobileMgr`, pausa automática en segundo plano y soporte para teclado, táctil y mandos Bluetooth/Gamepad.
4. **Audio Balanceado**: Buses separados (`Master`, `Music`, `SFX`, `UI`) con `AudioEffectLimiter`, control de volumen independiente para Música y SFX y silencio total/parcial persistente.

---

## 2. Convenciones Técnicas de Godot 4
- **Resolución nativa**: `360 x 640` (Vertical / Portrait), `stretch/mode = "viewport"`, `stretch/aspect = "expand"`, filtro `Nearest`.
- **Lenguaje**: **GDScript** con tipado estático estricto (`var score: int = 0`, `func start_game() -> void:`).
- **Idiomas**: Todos los textos visibles al jugador deben soportarse en Español e Inglés (`_t(es, en)` o `TranslationServer`).

---

## 3. Estructura de Carpetas del Proyecto
```text
res://
├── autoloads/                  # Haptics, RetroAudio
├── core/                       # Launcher, MinigameBase, SaveManager, JuiceManager, MobileManager, Shaders CRT
├── minigames/
│   └── astro_burst/            # Shmup vertical (11 niveles, 3 naves, LevelTactics, BossProfiles, LaserFx)
└── assets/                     # Fuentes, música, SFX, sprites de jefes e ilustraciones de historia
```

---

## 4. Skills del Proyecto (`.agents/skills/`)
1. **`godot-mobile-adaptability`**: Safe Area, relaciones de aspecto, ciclo de vida móvil y 60/90/120 Hz.
2. **`retro-minigame-framework`**: Arquitectura de `MinigameBase` y launcher.
3. **`retro-game-juice`**: *Screen Shake*, *Hit-Stop*, *Hit Flash* y *Squash & Stretch*.
4. **`retro-shaders-crt`**: Shaders CRT (scanlines, curvatura y aberración cromática).
5. **`retro-pixel-physics`**: Movimiento arcade responsivo y alineación pixel-perfect.
6. **`retro-chiptune-audio`**: Buses de audio 8-bit y SFX arcade.
