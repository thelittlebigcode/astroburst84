extends Node2D
## Jefe del nivel 3 por piezas (pixel art): cabeza flotante con cristales, torso y brazos con garras de hielo.

const DIR: String = "res://assets/sprites/bosses/frost_crion/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const BODY_POS := Vector2(0.0, 24.6)
const HEAD_POS := Vector2(0.0, -40.8)
const ARM_POS := Vector2(-28.9, -20.5)
const ARM_OFF := Vector2(-9.0, 17.0)
const CLAW_POS := Vector2(-8.4, 37.9)
const CLAW_OFF := Vector2(0.6, 7.7)
# Cristales, relativos a la cabeza: [textura, posición, desplazamiento, amplitud, retraso, lados]
const CRYSTALS: Array = [
	["crystal_out", Vector2(-20.0, -9.9), Vector2(0.0, 0.7), 2.6, 2.0, [-1.0, 1.0]],
	["crystal_in", Vector2(-13.6, -10.5), Vector2(0.0, -1.3), 3.0, 1.0, [-1.0, 1.0]],
	["crystal_c", Vector2(0.0, -11.0), Vector2(0.0, -5.6), 3.4, 0.0, [-1.0]],
]

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _body: Sprite2D
var _head: Sprite2D
var _arms: Array[Sprite2D] = []
var _claws: Array[Sprite2D] = []
var _crystals: Array[Sprite2D] = []
var _crystal_data: Array[Array] = [] # [y de reposo, amplitud, retraso]


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo: brazos, torso, cabeza
	for side in [-1.0, 1.0]:
		var arm := _part("arm", side, ARM_POS, ARM_OFF, self)
		var claw := _part("claw", side, CLAW_POS, CLAW_OFF, arm)
		claw.show_behind_parent = true
		_arms.append(arm)
		_claws.append(claw)
	_body = _part("body", -1.0, BODY_POS, Vector2.ZERO, self)
	_head = _part("head", -1.0, HEAD_POS, Vector2.ZERO, self)
	for c in CRYSTALS:
		for side in c[5]:
			var crystal := _part(c[0], side, c[1], c[2], _head)
			crystal.show_behind_parent = true # la base queda encajada en la corona
			_crystals.append(crystal)
			_crystal_data.append([c[1].y, c[3], c[4]])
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

	var body_y: float = sin(w * 2.0) * 1.2 - recoil * 2.0
	_body.position.y = BODY_POS.y + body_y

	# Cabeza: sube y baja; al bajar "se acerca" (crece un poco) para dar profundidad
	var dip: float = sin(w * 2.0 - 1.3)
	_head.position.y = HEAD_POS.y + dip * 3.5 - charge * 3.0 - recoil * 2.0
	_head.scale = Vector2.ONE * (1.0 + dip * 0.035)

	# Cristales: onda del centro hacia fuera. Solo suben desde su encaje
	for i in _crystals.size():
		var d: Array = _crystal_data[i]
		var wave: float = 0.5 + 0.5 * sin(w * 3.0 - d[2] * 1.1)
		_crystals[i].position.y = d[0] - wave * d[1] - charge * 2.0
		var glint: float = 1.0 + pow(wave, 3.0) * 0.35 + charge * 0.4
		_crystals[i].self_modulate = Color(glint, glint, glint)

	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		# Rotación * -side positiva = abrir hacia fuera y arriba
		_arms[i].position = Vector2(-ARM_POS.x * side + side * (sin(w) * 1.0 + charge * 2.5), ARM_POS.y + sin(w * 2.0 - 0.8) * 2.0)
		_arms[i].rotation = -side * (sin(w) * 0.09 + charge * 0.2 - recoil * 0.12)
		_claws[i].rotation = -side * (sin(w - 1.1) * 0.16 + sin(w * 3.0 - 0.6) * 0.04 + charge * 0.25)
