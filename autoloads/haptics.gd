extends Node

## Singleton global para feedback háptico de precisión en móviles.
## Proporciona micro-vibraciones táctiles al interactuar con botones, cartuchos y eventos arcade.

var enabled: bool = true

func set_enabled(val: bool) -> void:
	enabled = val

func pulse_light() -> void:
	if enabled:
		Input.vibrate_handheld(15)

func pulse_medium() -> void:
	if enabled:
		Input.vibrate_handheld(30)

func pulse_heavy() -> void:
	if enabled:
		Input.vibrate_handheld(60)
