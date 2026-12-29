# Astro Burst '84

**Astro Burst '84** es un *shoot 'em up* vertical retro de los años 80 desarrollado en **Godot 4** (GDScript con tipado estático estricto), diseñado como producto móvil **Premium** sin anuncios ni compras integradas.

## Características Principales (V1)
- **Campaña de 11 Niveles**: 10 sectores espaciales con formaciones tácticas (`LevelTactics`), oleadas dinámicas y jefes de sector, culminando en el **Nivel 11: Emperador Omega-Core**, con mapa galáctico en espiral y pantalla de final feliz.
- **3 Naves Jugables**:
  1. **Nova Spread** (disparo en abanico progresivo)
  2. **Rayo Láser** (haz de alta precisión)
  3. **Onda Sónica** (ondas semicirculares de amplio alcance)
- **Bullet Graze y Hiper Rayo**: rozar proyectiles enemigos recarga el *Hiper Rayo* (doble toque en pantalla, `Espacio` en teclado o `A`/`X` en mando).
- **11 Jefes Animados por Piezas**: rigs pixel-art con ataques únicos, patrones de láseres con preaviso visual (`LaserFx`), explosiones multi-fase y tarjetas de historia bilingües (**Español / Inglés**).
- **Acabado Móvil Premium**:
  - Resolución nativa vertical `360 x 640` con filtro `Nearest` y Safe Area adaptable.
  - Negociación automática de `60 / 90 / 120 Hz` (`MobileMgr`) y pausa automática en segundo plano.
  - Modo CRT (encendido / apagado), control de volumen de Música y SFX, interruptor de Vibración háptica, y soporte para **mandos Bluetooth / Gamepad** (Stick izquierdo, D-Pad, `A`/`X` para Hyper, `Start` para Pausa).

## Requisitos y Ejecución
- **Motor**: Godot 4.x (probado en Godot 4.8 Mobile renderer).
- **Ejecución local**: abrir `project.godot` en Godot y pulsar `F5` (launcher principal `res://core/launcher/arcade_launcher.tscn`).
- **Exportación Android**:
  - `export_presets.cfg` está excluido en `.gitignore` para proteger las claves de firma (`keystore`).
  - Al crear el preset de Android en Godot, habilitar el permiso `VIBRATE` y configurar orientación `Portrait`.

## Estructura del Proyecto
- `autoloads/`: `Haptics`, `RetroAudio`
- `core/`: `launcher/`, `framework/`, `autoloads/` (`JuiceManager`, `MobileManager`), `save/` (`SaveManager`), `shaders/`
- `minigames/astro_burst/`: lógica principal, rigs de jefes (`boss*_rig.gd`), tácticas (`level_tactics.gd`), perfiles (`boss_profiles.gd`) y efectos (`laser_fx.gd`, `boss_explosion.gd`, `meteor_fx.gd`, `fx_layer.gd`)
- `assets/`: música, SFX, sprites de jefes, fuentes e ilustraciones de historia
