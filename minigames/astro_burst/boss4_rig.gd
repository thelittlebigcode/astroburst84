extends Node2D
## Jefe del nivel 4 por piezas (pixel art): núcleo de magma, propulsores, garras y crestas de roca.

const DIR: String = "res://assets/sprites/bosses/magma_vulkan/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const CREST_POS := Vector2(0.0, -30.4)
const CREST_OFF := Vector2(0.0, 0.0)
const HORN_POS := Vector2(-31.6, -28.9)
const HORN_OFF := Vector2(8.2, -10.9)
const BLADE_POS := Vector2(-41.0, -10.2)
const BLADE_OFF := Vector2(3.4, 16.8)
const TAIL_POS := Vector2(0.0, 31.1)
const TAIL_OFF := Vector2(0.0, 0.0)
const TORSO_POS := Vector2(0.0, 20.3)
const TORSO_OFF := Vector2(0.0, 0.0)
const POD_POS := Vector2(-37.6, -11.9)
const POD_OFF := Vector2(-3.6, 6.1)
const HEAD_POS := Vector2(0.0, -12.1)
const HEAD_OFF := Vector2(0.0, 0.0)

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _torso: Sprite2D
var _head: Sprite2D
var _crest: Sprite2D
var _tail: Sprite2D
var _horns: Array[Sprite2D] = []
var _blades: Array[Sprite2D] = []
var _pods: Array[Sprite2D] = []


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo (de atrás hacia delante)
	_crest = _part("crest", -1.0, CREST_POS, CREST_OFF, self)
	for side in [-1.0, 1.0]:
		_horns.append(_part("horn", side, HORN_POS, HORN_OFF, self))
	for side in [-1.0, 1.0]:
		_blades.append(_part("blade", side, BLADE_POS, BLADE_OFF, self))
	_tail = _part("tail", -1.0, TAIL_POS, TAIL_OFF, self)
	_torso = _part("torso", -1.0, TORSO_POS, TORSO_OFF, self)
	for side in [-1.0, 1.0]:
		_pods.append(_part("pod", side, POD_POS, POD_OFF, self))
	_head = _part("head", -1.0, HEAD_POS, HEAD_OFF, self)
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
	var breath: float = sin(w * 2.0)
	# El magma late: brilla más al cargar un disparo
	var heat: float = 1.0 + (0.5 + 0.5 * sin(w * 4.0)) * 0.18 + charge * 0.35
	var hot := Color(heat, heat, heat)

	var torso_y: float = breath * 1.0 - recoil * 2.0
	_torso.position.y = TORSO_POS.y + torso_y
	_torso.self_modulate = hot

	var dip: float = sin(w * 2.0 - 1.1)
	_head.position.y = HEAD_POS.y + dip * 2.6 - charge * 2.0 - recoil * 2.0
	_head.scale = Vector2.ONE * (1.0 + dip * 0.03)
	_head.self_modulate = hot
	_crest.position.y = CREST_POS.y + sin(w * 2.0 - 2.0) * 2.0 - charge * 3.0
	_tail.position.y = TAIL_POS.y + sin(w * 2.0 - 0.9) * 2.0 + charge * 2.0

	var float_y: float = sin(w * 2.0 - 0.6) * 2.0
	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var spread: float = side * (sin(w) * 1.0 + charge * 2.5)
		# Rotación * -side positiva = abrir hacia fuera
		_pods[i].position = Vector2(-POD_POS.x * side + spread, POD_POS.y + float_y)
		_pods[i].rotation = -side * (sin(w - 0.4) * 0.05 + charge * 0.08 - recoil * 0.08)
		_pods[i].self_modulate = hot
		# Garras: siguen al propulsor con retraso
		_blades[i].position = Vector2(-BLADE_POS.x * side + spread * 1.4, BLADE_POS.y + sin(w * 2.0 - 1.4) * 2.0)
		_blades[i].rotation = -side * (sin(w - 1.2) * 0.14 + charge * 0.24 - recoil * 0.12)
		_horns[i].position.y = HORN_POS.y + sin(w * 2.0 - 1.8) * 1.6
		_horns[i].rotation = -side * (sin(w - 2.0) * 0.08 + charge * 0.16)
