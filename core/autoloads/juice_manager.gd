extends Node

## Singleton / Gestor de Game Juice para sensaciones de juego modernas con gráficos retro.
## Maneja Screen Shake procedural, Freeze Frame (Hit-Stop) y efectos de retroalimentación.

static var instance: Node

var active_camera: Camera2D
var trauma: float = 0.0
var trauma_power: float = 2.0
var max_offset: Vector2 = Vector2(8.0, 6.0) # Desplazamiento máximo en píxeles (ideal para resoluciones bajas)
var max_roll: float = 0.05 # Rotación máxima en radianes
var decay: float = 2.2 # Velocidad a la que desaparece el temblor
var noise: FastNoiseLite = FastNoiseLite.new()
var noise_y: float = 0.0

func _enter_tree() -> void:
	instance = self
	noise.seed = randi()
	noise.frequency = 0.5

func _process(delta: float) -> void:
	if not is_instance_valid(active_camera):
		active_camera = get_viewport().get_camera_2d()
		return
		
	if trauma > 0.0:
		trauma = maxf(0.0, trauma - decay * delta)
		_apply_shake(delta)

## Añade trauma (0.0 a 1.0)
func add_shake(amount: float) -> void:
	trauma = clampf(trauma + amount, 0.0, 1.0)

func _apply_shake(delta: float) -> void:
	if not active_camera:
		return
	noise_y += delta * 60.0
	var shake_amount: float = pow(trauma, trauma_power)
	active_camera.offset = Vector2(
		max_offset.x * shake_amount * noise.get_noise_2d(noise_y, 0.0),
		max_offset.y * shake_amount * noise.get_noise_2d(0.0, noise_y)
	)
	active_camera.rotation = max_roll * shake_amount * noise.get_noise_2d(noise_y, noise_y)

## Pausa casi total del motor durante milisegundos para enfatizar un impacto fuerte
func hit_stop(duration: float = 0.06, time_scale: float = 0.02) -> void:
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

## Efecto de flash blanco en un nodo visual
func flash_node(target: CanvasItem, duration: float = 0.06, flash_color: Color = Color(5.0, 5.0, 5.0, 1.0)) -> void:
	if not is_instance_valid(target):
		return
	var original_modulate: Color = target.modulate
	target.modulate = flash_color
	var tween: Tween = target.create_tween()
	tween.tween_property(target, "modulate", original_modulate, duration).set_trans(Tween.TRANS_QUAD)

## Squash & Stretch para saltos o aterrizajes
func squash_and_stretch(target: Node2D, target_scale: Vector2, duration: float = 0.12) -> void:
	if not is_instance_valid(target):
		return
	var tween: Tween = target.create_tween()
	tween.tween_property(target, "scale", target_scale, duration * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(target, "scale", Vector2.ONE, duration * 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
