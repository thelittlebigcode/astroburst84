extends Node2D
## Jefe del nivel 6 por piezas (pixel art): cúpula, cañones laterales, cuchillas y brazos segmentados.

const DIR: String = "res://assets/sprites/bosses/violet_zoltar/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0
const WARN_COLOR := Color(1.0, 0.3, 0.45)

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const ARM_ROOT_POS := Vector2(-17.1, 13.5)
const ARM_ROOT_OFF := Vector2(-12.9, 0.2)
const ARM_TIP_POS := Vector2(-15.3, 10.3)
const ARM_TIP_OFF := Vector2(-11.8, -0.2)
const CLAW_POS := Vector2(-14.4, 12.6)
const CLAW_OFF := Vector2(2.9, 9.5)
const BLADE_POS := Vector2(-39.6, -18.9)
const BLADE_OFF := Vector2(-4.1, -9.9)
const DOME_POS := Vector2(0.0, -36.4)
const DOME_OFF := Vector2(0.0, 0.0)
const LOWER_POS := Vector2(0.0, 19.1)
const LOWER_OFF := Vector2(0.0, 0.0)
const MID_POS := Vector2(0.0, 9.0)
const MID_OFF := Vector2(0.0, 0.0)
const PLATE_POS := Vector2(0.0, -2.5)
const PLATE_OFF := Vector2(0.0, 0.0)
const POD_POS := Vector2(-42.3, 0.0)
const POD_OFF := Vector2(-4.3, 0.0)
const NOZZLE_POS := Vector2(0.0, 30.5)
const NOZZLE_OFF := Vector2(0.0, 0.0)
const FLAME_POS := Vector2(0.0, 36.1)
const FLAME_OFF := Vector2(0.0, 10.7)

## Temporizadores del hyper-rayo (los actualiza el juego)
var warn: float = 0.0
var beam: float = 0.0

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _dome: Sprite2D
var _plate: Sprite2D
var _mid: Sprite2D
var _lower: Sprite2D
var _nozzle: Sprite2D
var _flame: Sprite2D
var _roots: Array[Sprite2D] = []
var _tips: Array[Sprite2D] = []
var _claws: Array[Sprite2D] = []
var _blades: Array[Sprite2D] = []
var _pods: Array[Sprite2D] = []
var _lights: Node2D


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo (de atrás hacia delante)
	for side in [-1.0, 1.0]:
		var root := _part("arm_root", side, ARM_ROOT_POS, ARM_ROOT_OFF, self)
		var tip := _part("arm_tip", side, ARM_TIP_POS, ARM_TIP_OFF, root)
		_roots.append(root)
		_tips.append(tip)
		_claws.append(_part("claw", side, CLAW_POS, CLAW_OFF, tip))
	for side in [-1.0, 1.0]:
		_blades.append(_part("blade", side, BLADE_POS, BLADE_OFF, self))
	_dome = _part("dome", -1.0, DOME_POS, DOME_OFF, self)
	_flame = _part("flame", -1.0, FLAME_POS, FLAME_OFF, self)
	_nozzle = _part("nozzle", -1.0, NOZZLE_POS, NOZZLE_OFF, self)
	_lower = _part("lower", -1.0, LOWER_POS, LOWER_OFF, self)
	_mid = _part("mid", -1.0, MID_POS, MID_OFF, self)
	_plate = _part("plate", -1.0, PLATE_POS, PLATE_OFF, self)
	for side in [-1.0, 1.0]:
		_pods.append(_part("pod", side, POD_POS, POD_OFF, self))
	_lights = Node2D.new()
	_lights.draw.connect(_draw_lights)
	add_child(_lights)
	animate(0.0, 0.0, 0.0)


## side: -1 = izquierda (original), 1 = derecha (reflejada)
func _part(tex_name: String, side: float, pos: Vector2, off: Vector2, parent: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(DIR + tex_name + ".png") as Texture2D
	s.position = Vector2(-pos.x * side, pos.y)
	s.offset = Vector2(-off.x * side, off.y)
	s.flip_h = side > 0.0
	parent.add_child(s)
	return s


## Filtro doble: la pose arranca y frena sin saltos (x = paso intermedio, y = salida)
func _ease(state: Vector2, target: float, delta: float) -> Vector2:
	var k: float = 1.0 - exp(-10.0 * delta)
	state.x = lerpf(state.x, target, k)
	state.y = lerpf(state.y, state.x, k)
	return state


func animate(delta: float, charge: float, recoil: float) -> void:
	_charge_soft = _ease(_charge_soft, charge, delta)
	_recoil_soft = _ease(_recoil_soft, recoil, delta)
	charge = _charge_soft.y
	recoil = _recoil_soft.y
	_time = fposmod(_time + delta, LOOP_TIME)
	var w: float = _time * TAU / LOOP_TIME
	var alert: float = 1.0 if warn > 0.0 or beam > 0.0 else 0.0

	var body_y: float = sin(w * 2.0) * 1.2 - recoil * 2.0
	_plate.position.y = PLATE_POS.y + body_y
	_mid.position.y = MID_POS.y + body_y
	_lower.position.y = LOWER_POS.y + body_y
	_nozzle.position.y = NOZZLE_POS.y + body_y
	_flame.position.y = FLAME_POS.y + body_y
	_flame.scale.y = 1.0 + sin(w * 16.0) * 0.13 + sin(w * 28.0) * 0.06 + charge * 0.3

	# La cúpula sube y baja y "respira" para dar profundidad
	var dip: float = sin(w * 2.0 - 1.1)
	_dome.position.y = DOME_POS.y + dip * 2.4 - charge * 1.5 - recoil * 2.0
	_dome.scale = Vector2.ONE * (1.0 + dip * 0.025)
	var glow: float = 1.0 + (0.5 + 0.5 * sin(w * 3.0)) * 0.18 + charge * 0.25 + alert * 0.25
	_dome.self_modulate = Color(glow, glow, glow)

	var float_y: float = sin(w * 2.0 - 0.7) * 1.8
	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var spread: float = side * charge * 2.0
		_pods[i].position = Vector2(-POD_POS.x * side + spread, POD_POS.y + float_y)
		_blades[i].position.y = BLADE_POS.y + float_y * 0.8
		_blades[i].rotation = -side * (sin(w - 0.5) * 0.07 + charge * 0.16)
		# Brazo en cadena: cada tramo sigue al anterior con retraso. Rotación * -side positiva = abrir
		_roots[i].position.y = ARM_ROOT_POS.y + body_y
		_roots[i].rotation = -side * (sin(w) * 0.08 + charge * 0.14 - recoil * 0.08)
		_tips[i].rotation = -side * (sin(w - 0.9) * 0.11 + charge * 0.12)
		_claws[i].rotation = -side * (sin(w - 1.8) * 0.16 + charge * 0.2)
	_lights.queue_redraw()


## Aviso del hyper-rayo sobre los núcleos de los cañones
func _draw_lights() -> void:
	if warn <= 0.0 and beam <= 0.0:
		return
	var pulse: float = 0.65 + 0.35 * sin(_time * TAU * 4.0)
	for pod in _pods:
		var core: Vector2 = pod.position
		if warn > 0.0:
			_lights.draw_circle(core, 10.0 * pulse, Color(WARN_COLOR, 0.5))
			_lights.draw_circle(core, 3.5, Color.WHITE)
		else:
			_lights.draw_circle(core, 7.0, Color(WARN_COLOR, 0.7))
			_lights.draw_circle(core, 4.5, Color.WHITE)
