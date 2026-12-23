extends Node2D
## Jefe final (nivel 7) por piezas (pixel art): tres pares de alas, cañones, motores y núcleos.

const DIR: String = "res://assets/sprites/bosses/crimson_omega/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0
const WARN_COLOR := Color(1.0, 0.25, 0.4)
const ENERGY := Color(0.75, 0.25, 1.0)
const GOLD := Color(1.0, 0.78, 0.2)
const SPARKS: int = 14

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const WING_TOP_POS := Vector2(-34.2, -18.4)
const WING_TOP_OFF := Vector2(-18.0, -18.4)
const WING_MID_POS := Vector2(-34.9, -9.2)
const WING_MID_OFF := Vector2(-17.7, -5.3)
const WING_LOW_POS := Vector2(-36.2, 2.4)
const WING_LOW_OFF := Vector2(-18.4, 3.1)
const JOINT_POS := Vector2(-33.5, 8.8)
const JOINT_OFF := Vector2(0.0, 0.0)
const CANNON_POS := Vector2(-34.2, 15.3)
const CANNON_OFF := Vector2(-6.0, 13.6)
const FIN_POS := Vector2(-15.0, 24.7)
const FIN_OFF := Vector2(-0.3, 11.1)
const TAIL_POS := Vector2(0.0, 59.8)
const TAIL_OFF := Vector2(0.0, 0.0)
const PLATE_POS := Vector2(0.0, 42.8)
const PLATE_OFF := Vector2(0.0, 0.0)
const HIP_POS := Vector2(0.0, 33.7)
const HIP_OFF := Vector2(0.0, 0.0)
const CHEST_POS := Vector2(0.0, 6.8)
const CHEST_OFF := Vector2(0.0, 0.0)
const HEAD_POS := Vector2(0.0, -5.1)
const HEAD_OFF := Vector2(0.0, -9.2)
const ORB_POS := Vector2(-30.6, -4.4)
const ORB_OFF := Vector2(0.0, 0.0)
const ENGINE_POS := Vector2(-15.8, -23.8)
const ENGINE_OFF := Vector2(0.0, -1.7)
const FLAME_POS := Vector2(-15.8, -41.2)
const FLAME_OFF := Vector2(0.5, -12.1)

## Temporizadores del hyper-rayo (los actualiza el juego)
var warn: float = 0.0
var beam: float = 0.0

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _space: Node2D # estelas y chispas detrás del jefe
var _ship: Node2D # todo el cuerpo: aquí se aplica el vuelo
var _lights: Node2D
var _chest: Sprite2D
var _head: Sprite2D
var _hip: Sprite2D
var _plate: Sprite2D
var _tail: Sprite2D
var _wings: Array = [[], [], []] # [superiores, medias, inferiores]
var _cannons: Array[Sprite2D] = []
var _engines: Array[Sprite2D] = []
var _flames: Array[Sprite2D] = []
var _orbs: Array[Sprite2D] = []
var _fins: Array[Sprite2D] = []
var _joints: Array[Sprite2D] = []
var _charge: float = 0.0


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_space = Node2D.new()
	_space.draw.connect(_draw_space)
	add_child(_space)
	_ship = Node2D.new()
	add_child(_ship)
	# El orden de creación define el orden de dibujo (de atrás hacia delante)
	for side in [-1.0, 1.0]:
		_flames.append(_part("flame", side, FLAME_POS, FLAME_OFF, _ship))
		_engines.append(_part("engine", side, ENGINE_POS, ENGINE_OFF, _ship))
	for side in [-1.0, 1.0]:
		_wings[2].append(_part("wing_low", side, WING_LOW_POS, WING_LOW_OFF, _ship))
		_wings[1].append(_part("wing_mid", side, WING_MID_POS, WING_MID_OFF, _ship))
		_wings[0].append(_part("wing_top", side, WING_TOP_POS, WING_TOP_OFF, _ship))
		_joints.append(_part("joint", side, JOINT_POS, JOINT_OFF, _ship))
		_cannons.append(_part("cannon", side, CANNON_POS, CANNON_OFF, _ship))
		_fins.append(_part("fin", side, FIN_POS, FIN_OFF, _ship))
	_tail = _part("tail", -1.0, TAIL_POS, TAIL_OFF, _ship)
	_plate = _part("plate", -1.0, PLATE_POS, PLATE_OFF, _ship)
	_hip = _part("hip", -1.0, HIP_POS, HIP_OFF, _ship)
	_chest = _part("chest", -1.0, CHEST_POS, CHEST_OFF, _ship)
	_head = _part("head", -1.0, HEAD_POS, HEAD_OFF, _ship)
	for side in [-1.0, 1.0]:
		_orbs.append(_part("orb", side, ORB_POS, ORB_OFF, _ship))
	_lights = Node2D.new()
	_lights.draw.connect(_draw_lights)
	_ship.add_child(_lights)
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
	_charge = charge
	_time = fposmod(_time + delta, LOOP_TIME)
	var w: float = _time * TAU / LOOP_TIME
	var alert: float = 1.0 if warn > 0.0 or beam > 0.0 else 0.0

	# Vuelo espacial: trayectoria en ocho, leve alabeo y acercamiento
	_ship.position = Vector2(sin(w) * 3.5, sin(w * 2.0) * 3.0 - recoil * 3.0)
	_ship.rotation = sin(w - 0.6) * 0.035
	_ship.scale = Vector2.ONE * (1.0 + sin(w * 2.0 - 1.2) * 0.025 + charge * 0.03)

	# Alas en oleada: la superior guía y las otras la siguen; ambos lados a la vez
	var amps: Array[float] = [0.17, 0.15, 0.13]
	for k in 3:
		var phase: float = w * 3.0 - float(k) * 0.75
		var flap: float = sin(phase) + sin(phase * 2.0) * 0.18
		var glint: float = 1.0 + pow(maxf(0.0, sin(w * 4.0 - float(k) * 1.2)), 3.0) * 0.5 + charge * 0.3
		for i in 2:
			var side: float = -1.0 if i == 0 else 1.0
			var wing: Sprite2D = _wings[k][i]
			# Rotación * -side positiva = subir la punta
			wing.rotation = -side * (flap * amps[k] + charge * (0.24 - float(k) * 0.1))
			wing.scale.x = 1.0 + cos(phase) * 0.06
			wing.self_modulate = Color(glint, glint, glint)

	var float_y: float = sin(w * 2.0 - 0.8) * 1.6
	var heat: float = 1.0 + (0.5 + 0.5 * sin(w * 4.0)) * 0.22 + charge * 0.3 + alert * 0.25
	var hot := Color(heat, heat, heat)
	_chest.position.y = CHEST_POS.y + float_y * 0.5
	_chest.self_modulate = hot
	_head.position.y = HEAD_POS.y + sin(w * 2.0 - 1.4) * 1.8 - charge * 1.0
	_hip.position.y = HIP_POS.y + sin(w * 2.0 - 1.6) * 1.4
	_plate.position.y = PLATE_POS.y + sin(w * 2.0 - 2.0) * 1.8
	_tail.position.y = TAIL_POS.y + sin(w * 2.0 - 2.4) * 2.4 + charge * 2.0
	_tail.self_modulate = hot

	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var spread: float = side * charge * 2.5
		_orbs[i].position = Vector2(-ORB_POS.x * side + spread * 0.5, ORB_POS.y + float_y)
		_orbs[i].self_modulate = hot
		_cannons[i].position = Vector2(-CANNON_POS.x * side + spread, CANNON_POS.y + float_y - recoil * 4.0)
		_cannons[i].rotation = -side * (sin(w * 2.0 - 0.5) * 0.09 + charge * 0.16 - recoil * 0.08)
		_joints[i].position.y = JOINT_POS.y + float_y
		_engines[i].position.y = ENGINE_POS.y + sin(w * 2.0 - 0.4) * 1.2
		_flames[i].position.y = FLAME_POS.y + sin(w * 2.0 - 0.4) * 1.2
		_flames[i].scale = Vector2(1.0 + sin(w * 24.0) * 0.07, 1.0 + sin(w * 16.0) * 0.16 + sin(w * 28.0) * 0.08 + charge * 0.3)
		_fins[i].rotation = -side * (sin(w * 2.0 - 2.0) * 0.12 + charge * 0.22)
	_space.queue_redraw()
	_lights.queue_redraw()


## Chispas en órbita inclinada y estelas de los motores; todo periódico
func _draw_space() -> void:
	var u: float = _time / LOOP_TIME
	for i in SPARKS:
		var a: float = TAU * (u + float(i) / float(SPARKS))
		var p := Vector2(cos(a) * 80.0, sin(a) * 26.0 + cos(a) * 10.0)
		var depth: float = 0.55 + 0.45 * sin(a)
		var col: Color = ENERGY if i % 2 == 0 else GOLD
		for t in 4: # cola de cada chispa
			var b: float = a - float(t) * 0.07
			var q := Vector2(cos(b) * 80.0, sin(b) * 26.0 + cos(b) * 10.0)
			_space.draw_rect(Rect2(q.round(), Vector2(2, 2)), Color(col, (0.35 + depth * 0.6) * (1.0 - float(t) * 0.24)))
	for i in 12:
		var k: float = fposmod(u * 6.0 + float(i) * 0.37, 1.0)
		var x: float = (-1.0 if i % 2 == 0 else 1.0) * (-ENGINE_POS.x + sin(float(i) * 2.3) * 5.0)
		_space.draw_rect(Rect2(Vector2(x, -52.0 - k * 34.0).round(), Vector2(1, 3)), Color(GOLD, (1.0 - k) * 0.8))


## Brillo de cañones al cargar y aviso del hyper-rayo sobre los núcleos
func _draw_lights() -> void:
	var pulse: float = 0.65 + 0.35 * sin(_time * TAU * 4.0)
	if _charge > 0.05:
		for i in 2:
			var side: float = -1.0 if i == 0 else 1.0
			var muzzle: Vector2 = _cannons[i].transform * (_cannons[i].offset + Vector2(side * 11.0, 16.0))
			_lights.draw_circle(muzzle, 6.0 * _charge * pulse, Color(ENERGY, 0.55))
			_lights.draw_circle(muzzle, 2.5 * _charge, Color.WHITE)
	if warn <= 0.0 and beam <= 0.0:
		return
	for orb in _orbs:
		if warn > 0.0:
			_lights.draw_circle(orb.position, 12.0 * pulse, Color(WARN_COLOR, 0.5))
			_lights.draw_circle(orb.position, 4.0, Color.WHITE)
		else:
			_lights.draw_circle(orb.position, 8.0, Color(WARN_COLOR, 0.7))
			_lights.draw_circle(orb.position, 5.0, Color.WHITE)
