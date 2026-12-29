extends Node2D
## Jefe Drakor, el Almirante del Caos, por piezas (pixel art): torre con bandera, cráneo, alerones, cañones y propulsores.

const DIR: String = "res://assets/sprites/bosses/drakor/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0
const WARN_COLOR := Color(1.0, 0.35, 0.1)

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const TOWER_POS := Vector2(0.0, -17.0)
const TOWER_OFF := Vector2(1.0, -24.0)
const FLAG_POS := Vector2(3.6, -53.9)
const FLAG_OFF := Vector2(16.4, 0.9)
const THRUSTER_POS := Vector2(-24.3, 28.9)
const THRUSTER_OFF := Vector2(0.3, 7.1)
const FLAME_SIDE_POS := Vector2(-24.3, 45.6)
const FLAME_SIDE_OFF := Vector2(-0.7, 4.4)
const TAIL_POS := Vector2(0.0, 39.1)
const TAIL_OFF := Vector2(0.0, 6.9)
const FLAME_TAIL_POS := Vector2(0.0, 55.6)
const FLAME_TAIL_OFF := Vector2(0.0, 4.4)
const WING_POS := Vector2(-28.2, -8.5)
const WING_OFF := Vector2(-9.8, -12.5)
const CANNON_POS := Vector2(-32.5, 9.4)
const CANNON_OFF := Vector2(-8.5, -0.4)
const CHEST_POS := Vector2(0.0, 20.4)
const CHEST_OFF := Vector2(0.0, 6.6)
const SKULL_POS := Vector2(0.0, 5.1)
const SKULL_OFF := Vector2(0.0, 2.9)
const MARK_EYE_Y: float = 4.2
const MARK_MUZZLE := Vector2(19.9, -0.9) # desde el pivote del cañón, hacia fuera

## Temporizadores del hyper-rayo (opcionales, los actualiza el juego)
var warn: float = 0.0
var beam: float = 0.0

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _alert_soft := Vector2.ZERO
var _tower: Sprite2D
var _flag: Node2D
var _flag_tex: Texture2D
var _skull: Sprite2D
var _chest: Sprite2D
var _tail: Sprite2D
var _flame_tail: Sprite2D
var _wings: Array[Sprite2D] = []
var _cannons: Array[Sprite2D] = []
var _thrusters: Array[Sprite2D] = []
var _flames: Array[Sprite2D] = []
var _lights: Node2D


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo (de atrás hacia delante)
	for side in [-1.0, 1.0]:
		_wings.append(_part("wing", side, WING_POS, WING_OFF, self))
	_flag_tex = load(DIR + "flag.png") as Texture2D
	_flag = Node2D.new()
	_flag.draw.connect(_draw_flag)
	add_child(_flag)
	_tower = _part("tower", -1.0, TOWER_POS, TOWER_OFF, self)
	for side in [-1.0, 1.0]:
		_flames.append(_part("flame_side", side, FLAME_SIDE_POS, FLAME_SIDE_OFF, self))
		_thrusters.append(_part("thruster", side, THRUSTER_POS, THRUSTER_OFF, self))
	_flame_tail = _part("flame_tail", -1.0, FLAME_TAIL_POS, FLAME_TAIL_OFF, self)
	_tail = _part("tail", -1.0, TAIL_POS, TAIL_OFF, self)
	_chest = _part("chest", -1.0, CHEST_POS, CHEST_OFF, self)
	_skull = _part("skull", -1.0, SKULL_POS, SKULL_OFF, self)
	for side in [-1.0, 1.0]:
		_cannons.append(_part("cannon", side, CANNON_POS, CANNON_OFF, self))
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

	# Acorazado pesado: flota lento y retrocede al disparar
	var body_y: float = sin(w) * 1.8 - kick * 3.5
	_chest.position.y = CHEST_POS.y + body_y
	_skull.position.y = SKULL_POS.y + body_y + sin(w * 2.0 - 0.9) * 0.8 + open * 1.0
	_tower.position.y = TOWER_POS.y + body_y + sin(w * 2.0 - 1.6) * 0.6 - open * 2.0
	_flag.position.y = _tower.position.y - TOWER_POS.y
	_tail.position.y = TAIL_POS.y + body_y

	var fire: float = 1.0 + sin(w * 10.0) * 0.1 + open * 0.35
	_flame_tail.position.y = FLAME_TAIL_POS.y + body_y
	_flame_tail.scale = Vector2(1.0, fire + sin(w * 14.0) * 0.06)

	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		_wings[i].position.y = WING_POS.y + body_y
		_wings[i].rotation = side * (sin(w * 2.0 - 0.5) * 0.05 + open * 0.14)
		var cy: float = CANNON_POS.y + body_y + sin(w * 2.0 - 1.2) * 1.0
		_cannons[i].position = Vector2(-CANNON_POS.x * side + side * (open * 3.0 - kick * 4.0), cy)
		_cannons[i].rotation = side * sin(w * 2.0 - 1.8) * 0.03
		_thrusters[i].position.y = THRUSTER_POS.y + body_y + sin(w * 2.0) * 0.8
		_flames[i].position.y = FLAME_SIDE_POS.y + body_y + sin(w * 2.0) * 0.8
		_flames[i].scale = Vector2(1.0, fire)
	_flag.queue_redraw()
	_lights.queue_redraw()


## La bandera ondea por columnas, fija en el mástil y más amplia hacia la punta
func _draw_flag() -> void:
	var size: Vector2 = _flag_tex.get_size()
	var origin: Vector2 = FLAG_POS + FLAG_OFF - size * 0.5
	var w: float = _time * TAU / LOOP_TIME
	for x in int(size.x):
		var t: float = float(x) / size.x
		var dy: float = sin(w * 6.0 - float(x) * 0.34) * 2.4 * t
		_flag.draw_texture_rect_region(_flag_tex, Rect2(origin + Vector2(x, dy), Vector2(1.0, size.y)), Rect2(x, 0, 1, size.y))


## Brillo de los ojos y de las bocas de los cañones
func _draw_lights() -> void:
	var w: float = _time * TAU / LOOP_TIME
	var power: float = maxf(_charge_soft.y, _alert_soft.y)
	var pulse: float = 0.5 + 0.5 * sin(w * 4.0)
	var base := Vector2(0.0, _skull.position.y - SKULL_POS.y)
	for x in [-6.3, 6.3]:
		_lights.draw_circle(base + Vector2(x, MARK_EYE_Y), 3.0 + pulse + power * 2.0, Color(WARN_COLOR, 0.14 + pulse * 0.1 + power * 0.3))
	if power > 0.01:
		for i in 2:
			var side: float = -1.0 if i == 0 else 1.0
			var muzzle := Vector2(_cannons[i].position.x + side * MARK_MUZZLE.x, _cannons[i].position.y + MARK_MUZZLE.y)
			_lights.draw_circle(muzzle, 8.0 * power, Color(WARN_COLOR, 0.45 * power))
			_lights.draw_circle(muzzle, 3.5 * power, Color(1.0, 0.95, 0.75, power))
