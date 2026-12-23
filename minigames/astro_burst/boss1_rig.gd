extends Node2D
## Jefe del nivel 1 por piezas (pixel art): cuerpo, brazos articulados, alas y anillo de piedras.

const DIR: String = "res://assets/sprites/bosses/verdant_core/"
const STONE_COUNT: int = 8
const RING_CENTER := Vector2(0.0, -4.0)
const RING_RADIUS := Vector2(60.0, 43.0)
## Duración del ciclo completo. Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME
## y el anillo avanza piedras enteras, así que el final empalma exacto con el inicio.
const LOOP_TIME: float = 4.0
const STONES_PER_LOOP: int = 2

const SHOULDER := Vector2(-36.5, 18.6)
const UPPER_OFF := Vector2(-8.3, 4.3)
const ELBOW := Vector2(-6.7, 19.2)
const CLAW_OFF := Vector2(1.8, 8.5)
const WING_POS := Vector2(-37.0, 5.3)
const WING_OFF := Vector2(-14.5, 4.4)

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _body: Sprite2D
var _stones: Array[Sprite2D] = []
var _wings: Array[Sprite2D] = []
var _arms: Array[Sprite2D] = []
var _claws: Array[Sprite2D] = []


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo (de atrás hacia delante)
	for i in STONE_COUNT:
		_stones.append(_part("stone", Vector2.ZERO, Vector2.ZERO, self))
	# El lado derecho es el reflejo exacto del izquierdo (simetría garantizada)
	for side in [-1.0, 1.0]:
		_add_arm(side)
	for side in [-1.0, 1.0]:
		var wing := _part("wing_l", Vector2(-WING_POS.x * side, WING_POS.y), Vector2(-WING_OFF.x * side, WING_OFF.y), self)
		wing.flip_h = side > 0.0
		_wings.append(wing)
	_body = _part("body", Vector2.ZERO, Vector2.ZERO, self)
	animate(0.0, 0.0, 0.0)


func _part(tex_name: String, pos: Vector2, off: Vector2, parent: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(DIR + tex_name + ".png") as Texture2D
	s.position = pos
	s.offset = off
	parent.add_child(s)
	return s


func _add_arm(side: float) -> void:
	var mirror := Vector2(-side, 1.0)
	var upper := _part("arm_l_upper", SHOULDER * mirror, UPPER_OFF * mirror, self)
	# La garra hereda el giro del hombro y suma el suyo (codo)
	var claw := _part("arm_l_claw", ELBOW * mirror, CLAW_OFF * mirror, upper)
	upper.flip_h = side > 0.0
	claw.flip_h = side > 0.0
	_arms.append(upper)
	_claws.append(claw)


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
	var w: float = _time * TAU / LOOP_TIME # una vuelta de fase por ciclo
	var breath: float = sin(w * 2.0)
	_body.position = Vector2(0.0, breath * 1.5 - recoil * 3.0)
	_body.scale = Vector2(1.0 + breath * 0.012, 1.0 - breath * 0.012)

	var flap: float = sin(w * 2.0) + sin(w * 4.0) * 0.18
	var swing: float = sin(w)
	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		# Rotación positiva * side = abrir hacia arriba y afuera
		_wings[i].rotation = -side * (flap * 0.13 + charge * 0.18)
		_wings[i].scale.x = 1.0 + cos(w * 2.0) * 0.05
		_wings[i].position.y = WING_POS.y + _body.position.y * 0.7

		_arms[i].rotation = -side * (swing * 0.12 + charge * 0.25 - recoil * 0.2)
		_arms[i].position.y = SHOULDER.y + _body.position.y * 0.8
		# El codo va con retraso respecto al hombro (movimiento orgánico)
		_claws[i].rotation = -side * (sin(w - 1.0) * 0.2 + charge * 0.3)

	var step: float = TAU / float(STONE_COUNT)
	var spin: float = step * float(STONES_PER_LOOP) * _time / LOOP_TIME
	for i in STONE_COUNT:
		var a: float = spin + (float(i) + 0.5) * step
		# La ondulación depende del ángulo, no de la piedra: así el relevo es invisible
		var bob: float = sin(a * 4.0) * 1.2
		_stones[i].position = RING_CENTER + Vector2(cos(a) * RING_RADIUS.x, sin(a) * RING_RADIUS.y + bob)
		# Cada piedra sigue la tangente del óvalo; es simétrica, así que se limita a ±90°
		var tangent: float = atan2(cos(a) * RING_RADIUS.y, -sin(a) * RING_RADIUS.x)
		_stones[i].rotation = wrapf(tangent, -PI * 0.5, PI * 0.5)
