extends Node2D
## Jefe Vylan, el Señor del Enjambre, por piezas (pixel art): cúpula, torso, propulsores, pinzas y patas.

const DIR: String = "res://assets/sprites/bosses/vylan/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0
const WARN_COLOR := Color(0.55, 1.0, 0.1)

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const THRUSTER_POS := Vector2(-24.9, -17.1)
const THRUSTER_OFF := Vector2(-7.1, -6.9)
const LEG_OUT_POS := Vector2(-23.0, 16.1)
const LEG_OUT_OFF := Vector2(-3.0, 11.9)
const LEG_IN_POS := Vector2(-9.7, 18.1)
const LEG_IN_OFF := Vector2(-2.3, 11.9)
const RING_POS := Vector2(-24.9, 6.7)
const RING_OFF := Vector2(1.9, 3.3)
const ARM_POS := Vector2(-35.5, 3.1)
const ARM_OFF := Vector2(-9.5, 3.9)
const CLAW_POS := Vector2(-11.9, 8.9) # relativo al hombro
const CLAW_OFF := Vector2(-2.7, 14.0)
const TAIL_POS := Vector2(0.0, 12.3)
const TAIL_OFF := Vector2(1.0, 6.7)
const HIPS_POS := Vector2(0.0, 10.4)
const HIPS_OFF := Vector2(0.0, 3.6)
const DOME_POS := Vector2(0.0, -12.3)
const DOME_OFF := Vector2(0.0, -6.7)
const TORSO_POS := Vector2(0.0, 1.9)
const TORSO_OFF := Vector2(0.0, 1.1)
## Núcleos luminosos del torso, relativos a TORSO_POS
const CORES: Array[Vector2] = [Vector2(0.0, -1.0), Vector2(-17.5, -0.8), Vector2(17.5, -0.8)]

## Temporizadores del hyper-rayo (opcionales, los actualiza el juego)
var warn: float = 0.0
var beam: float = 0.0

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _alert_soft := Vector2.ZERO
var _dome: Sprite2D
var _torso: Sprite2D
var _hips: Sprite2D
var _tail: Sprite2D
var _thrusters: Array[Sprite2D] = []
var _legs_out: Array[Sprite2D] = []
var _legs_in: Array[Sprite2D] = []
var _rings: Array[Sprite2D] = []
var _arms: Array[Sprite2D] = []
var _claws: Array[Sprite2D] = []
var _lights: Node2D


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo (de atrás hacia delante)
	for side in [-1.0, 1.0]:
		_thrusters.append(_part("thruster", side, THRUSTER_POS, THRUSTER_OFF, self))
		_legs_out.append(_part("leg_out", side, LEG_OUT_POS, LEG_OUT_OFF, self))
		_legs_in.append(_part("leg_in", side, LEG_IN_POS, LEG_IN_OFF, self))
		_rings.append(_part("ring", side, RING_POS, RING_OFF, self))
	_tail = _part("tail", -1.0, TAIL_POS, TAIL_OFF, self)
	_hips = _part("hips", -1.0, HIPS_POS, HIPS_OFF, self)
	_dome = _part("dome", -1.0, DOME_POS, DOME_OFF, self)
	_torso = _part("torso", -1.0, TORSO_POS, TORSO_OFF, self)
	for side in [-1.0, 1.0]:
		var arm := _part("arm", side, ARM_POS, ARM_OFF, self)
		_arms.append(arm)
		_claws.append(_part("claw", side, CLAW_POS, CLAW_OFF, arm))
	_lights = Node2D.new()
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lights.material = add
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
	_alert_soft = _ease(_alert_soft, 1.0 if warn > 0.0 or beam > 0.0 else 0.0, delta)
	var open: float = maxf(_charge_soft.y, _alert_soft.y)
	var kick: float = _recoil_soft.y
	_time = fposmod(_time + delta, LOOP_TIME)
	var w: float = _time * TAU / LOOP_TIME

	var body_y: float = sin(w * 2.0) * 1.6 - kick * 3.0
	var breath: float = sin(w * 2.0 - 0.8)
	_torso.position.y = TORSO_POS.y + body_y
	_torso.scale = Vector2(1.0 + breath * 0.014, 1.0 - breath * 0.01)
	_hips.position.y = HIPS_POS.y + body_y
	_tail.position.y = TAIL_POS.y + body_y + sin(w * 4.0 - 1.0) * 0.6
	# La mente del enjambre late dentro de la cúpula
	_dome.position.y = DOME_POS.y + body_y + sin(w * 2.0 - 1.2) * 0.8 - open * 2.0
	_dome.scale = Vector2.ONE * (1.0 + maxf(0.0, sin(w * 4.0)) * 0.025 + open * 0.035)
	var glow: float = 1.0 + (0.5 + 0.5 * sin(w * 4.0)) * 0.12 + open * 0.3
	_dome.self_modulate = Color(glow, glow, glow)

	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		# Rotación * -side positiva = abrir hacia fuera
		_thrusters[i].position = Vector2(-THRUSTER_POS.x * side + side * open * 2.0, THRUSTER_POS.y + body_y + sin(w * 2.0 - 0.7) * 1.0)
		_thrusters[i].rotation = -side * (sin(w * 2.0 - 1.4) * 0.04 - open * 0.08)
		# Patas en ola: la interior va detrás de la exterior
		_legs_out[i].position.y = LEG_OUT_POS.y + body_y
		_legs_out[i].rotation = -side * (sin(w * 4.0) * 0.12 + open * 0.24 - kick * 0.1)
		_legs_in[i].position.y = LEG_IN_POS.y + body_y
		_legs_in[i].rotation = -side * (sin(w * 4.0 - 1.3) * 0.11 + open * 0.14 - kick * 0.07)
		_rings[i].position.y = RING_POS.y + body_y
		# Pinzas: el brazo se abre y la garra lo sigue con retraso, chasqueando
		_arms[i].position.y = ARM_POS.y + body_y
		_arms[i].rotation = -side * (sin(w) * 0.08 + open * 0.18 - kick * 0.12)
		_claws[i].rotation = -side * (sin(w - 1.0) * 0.1 + sin(w * 3.0 - 0.5) * 0.06 + open * 0.28 - kick * 0.14)
	_lights.queue_redraw()


## Brillo de los núcleos: late suave y se enciende al cargar
func _draw_lights() -> void:
	var w: float = _time * TAU / LOOP_TIME
	var power: float = maxf(_charge_soft.y, _alert_soft.y)
	var pulse: float = 0.5 + 0.5 * sin(w * 4.0)
	var base := Vector2(0.0, _torso.position.y)
	for i in CORES.size():
		var r: float = 6.0 if i == 0 else 3.5
		_lights.draw_circle(base + CORES[i], r + pulse + power * 3.0, Color(WARN_COLOR, 0.1 + pulse * 0.08 + power * 0.22))
		if power > 0.01:
			_lights.draw_circle(base + CORES[i], r * 0.6 * power, Color(0.95, 1.0, 0.7, power * 0.8))
