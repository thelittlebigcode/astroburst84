# ROADMAP: Astro Burst '84 (Edición Premium Móvil)

Este documento resume el estado real de **Astro Burst '84** (V1) y las mejoras planificadas para futuras versiones.

## Estado Actual — V1 (Listo para Producción)
- [x] **Núcleo Técnico**: `project.godot` vertical `360 x 640`, filtro `Nearest`, buses de audio con limitador (`Music`, `SFX`, `UI`), `SaveManager`, `JuiceManager`, `Haptics`, `RetroAudio` y `MobileMgr` (60/90/120 Hz).
- [x] **Launcher Retro**: Menú arcade con selector de idioma (ES/EN), modo CRT (ON/OFF), volumen de Música y SFX, interruptor de Vibración, reseteo de récord y soporte de botón Atrás en Android.
- [x] **Campaña Completa (11 Niveles)**: 10 sectores + Jefe Final (Emperador Omega-Core), 3 naves jugables, *Bullet Graze*, *Hiper Rayo*, `LevelTactics`, 11 jefes animados por piezas, mapa galáctico en espiral y pantalla de final feliz.
- [x] **Controles**: Táctil relativo multi-dedo, teclado (`WASD`/flechas + `Espacio` + `Esc`) y mando Bluetooth / Gamepad (Stick izquierdo, D-Pad, `A`/`X` para Hyper, `Start` para Pausa).

## Próximas Versiones (V1.1+)
- [ ] **Refactor Modular**: Dividir `minigame_astro_burst.gd` en módulos separados (jugador, enemigos, jefes, HUD e historia) y migrar traducciones a archivos `.csv`/`.po`.
- [ ] **Personalización Avanzada**: Regulador continuo de intensidad CRT y paletas cosméticas desbloqueables.
- [ ] **Nuevos Cartuchos (Opcional)**: Expansión futura del launcher con minijuegos adicionales sobre `MinigameBase`.
