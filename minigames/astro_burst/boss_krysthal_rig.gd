extends Node2D
## Jefe Krysthal, el Núcleo Cristalino, por piezas (pixel art): cráneo, mandíbula, cañones, garras y cristales flotantes.

const DIR: String = "res://assets/sprites/bosses/krysthal/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0
const WARN_COLOR := Color(1.0, 0.8, 0.1)

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const HORN_POS := Vector2(-16.3, -16.2)
const HORN_OFF := Vector2(-9.7, -12.8)
const TUBE_POS := Vector2(-17.2, 27.2)
const TUBE_OFF := Vector2(-11.8, 3.8)
const CLAW_POS := Vector2(-23.1, 33.2)
const CLAW_OFF := Vector2(2.1, 7.8)
const TAIL_POS := Vector2(0.0, 37.4)
const TAIL_OFF := Vector2(0.0, 11.6)
const JAW_POS := Vector2(0.0, 19.6)
const JAW_OFF := Vector2(0.0, 5.4)
const CANNON_POS := Vector2(-26.5, 7.7)
const CANNON_OFF := Vector2(-10.5, 0.3)
const SKULL_POS := Vector2(0.0, -5.1)
const SKULL_OFF := Vector2(0.0, -2.9)
const CROWN_POS := Vector2(0.0, -42.5)
const CROWN_OFF := Vector2(0.0, -0.5)
const GEM_TOP_POS := Vector2(-42.2, -30.3)
const GEM_TOP_OFF := Vector2(0.2, 0.3)
const GEM_MID_POS := Vector2(-52.2, -5.4)
const GEM_MID_OFF := Vector2(0.2, 0.4)
const GEM_LOW_POS := Vector2(-50.7, 28.1)
const GEM_LOW_OFF := Vector2(0.7, -0.1)

## Temporizadores del hyper-rayo (opcionales, los actualiza el juego)
var warn: float = 0.0
var beam: float = 0.0

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _alert_soft := Vector2.ZERO
var _skull: Sprite2D
var _jaw: Sprite2D
var _tail: Sprite2D
var _crown: Sprite2D
var _horns: Array[Sprite2D] = []
var _tubes: Array[Sprite2D] = []
var _claws: Array[Sprite2D] = []
var _cannons: Array[Sprite2D] = []
var _gems: Array = [] # [sprite, lado, posición de reposo, fase]
var _lights: Node2D


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo (de atrás hacia delante)
	for side in [-1.0, 1.0]:
		_horns.append(_part("horn", side, HORN_POS, HORN_OFF, self))
		_tubes.append(_part("tube", side, TUBE_POS, TUBE_OFF, self))
		_claws.append(_part("claw", side, CLAW_POS, CLAW_OFF, self))
	_tail = _part("tail", -1.0, TAIL_POS, TAIL_OFF, self)
	_jaw = _part("jaw", -1.0, JAW_POS, JAW_OFF, self)
	for side in [-1.0, 1.0]:
		_cannons.append(_part("cannon", side, CANNON_POS, CANNON_OFF, self))
	_skull = _part("skull", -1.0, SKULL_POS, SKULL_OFF, self)
	_crown = _part("crown", -1.0, CROWN_POS, CROWN_OFF, self)
	var gems: Array = [["gem_top", GEM_TOP_POS, GEM_TOP_OFF, 0.0], ["gem_mid", GEM_MID_POS, GEM_MID_OFF, 2.1], ["gem_low", GEM_LOW_POS, GEM_LOW_OFF, 4.2]]
	for g in gems:
		for side in [-1.0, 1.0]:
			var s := _part(g[0], side, g[1], g[2], self)
			_gems.append([s, side, g[1], g[3]])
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
	_skull.position.y = SKULL_POS.y + body_y
	_skull.scale = Vector2.ONE * (1.0 + sin(w * 2.0 - 0.8) * 0.01)
	_jaw.position.y = JAW_POS.y + body_y + maxf(0.0, sin(w * 3.0)) * 0.8 + open * 4.0
	_tail.position.y = TAIL_POS.y + body_y + open * 2.0
	_tail.scale = Vector2(1.0, 1.0 + sin(w * 8.0) * 0.05 + open * 0.1)
	var shine: float = 1.0 + (0.5 + 0.5 * sin(w * 4.0)) * 0.14 + open * 0.35
	_crown.position.y = CROWN_POS.y + body_y + sin(w * 2.0 - 1.4) * 2.0 - open * 4.0
	_crown.self_modulate = Color(shine, shine, shine)

	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		# Rotación * -side positiva = abrir hacia fuera (piezas inferiores)
		_horns[i].position.y = HORN_POS.y + body_y
		_horns[i].rotation = side * (sin(w * 2.0 - 0.6) * 0.06 + open * 0.14)
		_tubes[i].position.y = TUBE_POS.y + body_y
		_tubes[i].rotation = -side * (sin(w - 0.4) * 0.05 + open * 0.08)
		_claws[i].position = Vector2(-CLAW_POS.x * side + side * open * 2.0, CLAW_POS.y + body_y)
		_claws[i].rotation = -side * (sin(w * 2.0 - 1.5) * 0.13 + open * 0.3 - kick * 0.12)
		_cannons[i].position = Vector2(-CANNON_POS.x * side + side * (open * 3.0 - kick * 3.0), CANNON_POS.y + body_y)

	# Cristales en órbita corta: el par derecho es el reflejo exacto del izquierdo
	for g in _gems:
		var s: Sprite2D = g[0]
		var side: float = g[1]
		var rest: Vector2 = g[2]
		var a: float = w * 2.0 + g[3]
		var spread := Vector2(absf(rest.x), rest.y).normalized() * open * 7.0
		var x: float = -rest.x + cos(a) * 2.5 + spread.x
		s.position = Vector2(x * side, rest.y + sin(a) * 3.5 + spread.y)
		s.self_modulate = Color(shine, shine, shine)
	_lights.queue_redraw()


## Brillo de ojos y núcleo: late suave y se enciende al cargar
func _draw_lights() -> void:
	var w: float = _time * TAU / LOOP_TIME
	var power: float = maxf(_charge_soft.y, _alert_soft.y)
	var pulse: float = 0.5 + 0.5 * sin(w * 4.0)
	var base := Vector2(0.0, _skull.position.y - SKULL_POS.y)
	for p in [Vector2(-11.9, 6.8), Vector2(11.9, 6.8), Vector2(0.0, -9.0)]:
		_lights.draw_circle(base + p, 4.0 + pulse + power * 4.0, Color(WARN_COLOR, 0.1 + pulse * 0.08 + power * 0.22))
		if power > 0.01:
			_lights.draw_circle(base + p, 2.8 * power, Color(1.0, 0.97, 0.75, power * 0.85))
