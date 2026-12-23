extends Node2D
## Jefe del nivel 5 por piezas (pixel art): cabina, turbinas giratorias, patas-cuchilla y propulsores.

const DIR: String = "res://assets/sprites/bosses/azure_unit09/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0
const ROTOR_TURNS: float = 3.0 # vueltas completas por ciclo

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const BLOCK_POS := Vector2(-31.4, 17.3)
const BLOCK_OFF := Vector2(0.0, 0.0)
const HOSE_POS := Vector2(-17.9, 8.8)
const HOSE_OFF := Vector2(-5.7, -5.1)
const FAN_POS := Vector2(-38.9, -18.0)
const FAN_OFF := Vector2(0.0, 0.0)
const ROTOR_POS := Vector2(-38.2, -16.2)
const ROTOR_OFF := Vector2(0.0, 0.0)
const CLAW_OUT_POS := Vector2(-41.4, 10.6)
const CLAW_OUT_OFF := Vector2(-7.0, 18.5)
const CLAW_IN_POS := Vector2(-20.0, 13.3)
const CLAW_IN_OFF := Vector2(-8.6, 21.5)
const TORSO_POS := Vector2(0.0, 13.1)
const TORSO_OFF := Vector2(0.0, 0.0)
const FLAMES_POS := Vector2(0.0, 31.0)
const FLAMES_OFF := Vector2(0.0, 8.0)
const ENGINE_POS := Vector2(0.0, 21.4)
const ENGINE_OFF := Vector2(0.0, 0.0)
const HEAD_POS := Vector2(0.0, -11.7)
const HEAD_OFF := Vector2(0.0, 0.0)

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _torso: Sprite2D
var _head: Sprite2D
var _engine: Sprite2D
var _flames: Sprite2D
var _fans: Array[Sprite2D] = []
var _rotors: Array[Sprite2D] = []
var _hoses: Array[Sprite2D] = []
var _blocks: Array[Sprite2D] = []
var _claws_out: Array[Sprite2D] = []
var _claws_in: Array[Sprite2D] = []


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo (de atrás hacia delante)
	for side in [-1.0, 1.0]:
		_blocks.append(_part("block", side, BLOCK_POS, BLOCK_OFF, self))
		_hoses.append(_part("hose", side, HOSE_POS, HOSE_OFF, self))
	for side in [-1.0, 1.0]:
		var fan := _part("fan", side, FAN_POS, FAN_OFF, self)
		_fans.append(fan)
		# La hélice va sobre la turbina, centrada en su eje
		_rotors.append(_part("rotor", side, ROTOR_POS - FAN_POS, ROTOR_OFF, fan))
	for side in [-1.0, 1.0]:
		_claws_out.append(_part("claw_out", side, CLAW_OUT_POS, CLAW_OUT_OFF, self))
		_claws_in.append(_part("claw_in", side, CLAW_IN_POS, CLAW_IN_OFF, self))
	_torso = _part("torso", -1.0, TORSO_POS, TORSO_OFF, self)
	_flames = _part("flames", -1.0, FLAMES_POS, FLAMES_OFF, self)
	_engine = _part("engine", -1.0, ENGINE_POS, ENGINE_OFF, self)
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
	var glow: float = 1.0 + (0.5 + 0.5 * sin(w * 4.0)) * 0.15 + charge * 0.4

	var body_y: float = sin(w * 2.0) * 1.2 - recoil * 2.0
	_torso.position.y = TORSO_POS.y + body_y
	var dip: float = sin(w * 2.0 - 1.1)
	_head.position.y = HEAD_POS.y + dip * 2.0 - charge * 1.5 - recoil * 2.0
	_head.scale = Vector2.ONE * (1.0 + dip * 0.025)
	_head.self_modulate = Color(glow, glow, glow)

	# Las llamas nacen en la tobera y solo cambian de largo
	_engine.position.y = ENGINE_POS.y + body_y
	_flames.position.y = FLAMES_POS.y + body_y
	_flames.scale.y = 1.0 + sin(w * 16.0) * 0.14 + sin(w * 28.0) * 0.07 + charge * 0.35

	var float_y: float = sin(w * 2.0 - 0.7) * 1.8
	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var spread: float = side * charge * 2.0
		_fans[i].position = Vector2(-FAN_POS.x * side + spread, FAN_POS.y + float_y)
		# Las dos turbinas giran en sentidos opuestos
		_rotors[i].rotation = -side * fposmod(w * ROTOR_TURNS, TAU)
		_rotors[i].self_modulate = Color(glow, glow, glow)
		_hoses[i].position.y = HOSE_POS.y + float_y * 0.7
		_blocks[i].position.y = BLOCK_POS.y + body_y
		# Patas: la interior va con retraso respecto a la exterior. Rotación * -side positiva = abrir
		_claws_out[i].position.y = CLAW_OUT_POS.y + body_y
		_claws_out[i].rotation = -side * (sin(w * 2.0 - 0.3) * 0.1 + charge * 0.24 - recoil * 0.1)
		_claws_in[i].position.y = CLAW_IN_POS.y + body_y
		_claws_in[i].rotation = -side * (sin(w * 2.0 - 1.5) * 0.09 + charge * 0.14 - recoil * 0.07)
