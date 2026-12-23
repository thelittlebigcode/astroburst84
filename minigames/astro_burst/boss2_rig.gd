extends Node2D
## Jefe del nivel 2 por piezas (pixel art): torso, módulos propulsores, brazos articulados y alas.

const DIR: String = "res://assets/sprites/bosses/ember_warlord/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const BODY_POS := Vector2(0.0, 8.5)
const POD_POS := Vector2(-45.8, -8.2)
const WING_POS := Vector2(-17.6, 5.1)
const WING_OFF := Vector2(-25.2, 18.2)
const WING_ANGLE: float = -0.16 # inclinación de reposo
const SHOULDER := Vector2(-26.1, 15.4)
const UPPER_OFF := Vector2(-8.4, 3.8)
const ELBOW := Vector2(-17.1, 9.1)
const CLAW_OFF := Vector2(-5.7, 8.4)

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _body: Sprite2D
var _pods: Array[Sprite2D] = []
var _wings: Array[Sprite2D] = []
var _arms: Array[Sprite2D] = []
var _claws: Array[Sprite2D] = []


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo: alas, brazos, propulsores, torso
	for side in [-1.0, 1.0]:
		_wings.append(_part("wing", side, WING_POS, WING_OFF, self))
	for side in [-1.0, 1.0]:
		var upper := _part("arm_upper", side, SHOULDER, UPPER_OFF, self)
		_arms.append(upper)
		_claws.append(_part("arm_claw", side, ELBOW, CLAW_OFF, upper))
	for side in [-1.0, 1.0]:
		_pods.append(_part("pod", side, POD_POS, Vector2.ZERO, self))
	_body = _part("body", -1.0, BODY_POS, Vector2.ZERO, self)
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
	var hover: float = sin(w * 2.0)
	_body.position.y = BODY_POS.y + hover * 1.4 - recoil * 3.0

	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		# Los propulsores flotan con retraso respecto al torso
		var float_y: float = sin(w * 2.0 - 0.9) * 2.2
		_pods[i].position = Vector2(-POD_POS.x * side + side * (sin(w) * 1.0 + charge * 3.0), POD_POS.y + float_y)
		_pods[i].rotation = side * sin(w * 2.0 - 1.4) * 0.035

		# Alas: batido amplio con un armónico suave. Rotación * side positiva = subir la punta
		var flap: float = sin(w * 2.0 - 0.5) + sin(w * 4.0 - 1.0) * 0.18
		_wings[i].rotation = -side * (WING_ANGLE + flap * 0.14 + charge * 0.2)
		_wings[i].position.y = WING_POS.y + float_y * 0.8

		# Brazos: hombro y codo desfasados para un gesto orgánico
		_arms[i].position.y = SHOULDER.y + float_y * 0.8
		_arms[i].rotation = -side * (sin(w) * 0.11 + charge * 0.22 - recoil * 0.18)
		_claws[i].rotation = -side * (sin(w - 1.1) * 0.2 + charge * 0.28)
