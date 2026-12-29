extends Node2D
## Jefe Taron, el Fénix Mecánico, por piezas (pixel art): cabeza, torso, alas, brazos con garras y propulsor.

const DIR: String = "res://assets/sprites/bosses/taron/"
## Todas las frecuencias son múltiplos enteros de 1/LOOP_TIME: el ciclo empalma exacto.
const LOOP_TIME: float = 4.0
const WARN_COLOR := Color(1.0, 0.45, 0.1)

# Posiciones del lado izquierdo; el derecho es su reflejo exacto
const WING_POS := Vector2(-21.6, -17.1)
const WING_OFF := Vector2(-18.4, -14.9)
const BLADE_POS := Vector2(-14.4, 18.0)
const BLADE_OFF := Vector2(-0.6, 18.0)
const POD_POS := Vector2(-25.7, -3.6)
const POD_OFF := Vector2(5.7, 1.6)
const ARM_POS := Vector2(-24.7, 9.7)
const ARM_OFF := Vector2(-10.3, 7.3)
const CLAW_POS := Vector2(-12.2, 12.2) # relativo al hombro
const CLAW_OFF := Vector2(-2.1, 10.0)
const HEAD_POS := Vector2(0.0, -22.5)
const HEAD_OFF := Vector2(0.0, -10.5)
const TORSO_POS := Vector2(0.0, -3.6)
const TORSO_OFF := Vector2(0.0, -0.4)
const HIPS_POS := Vector2(0.0, 14.4)
const HIPS_OFF := Vector2(0.0, 4.6)
const TAIL_POS := Vector2(0.0, 28.8)
const TAIL_OFF := Vector2(0.0, 22.2)
const CORE := Vector2(0.0, -2.2)

## Temporizadores del hyper-rayo (opcionales, los actualiza el juego)
var warn: float = 0.0
var beam: float = 0.0

var _time: float = 0.0
# Carga y retroceso suavizados: el juego los cambia de golpe al disparar
var _charge_soft := Vector2.ZERO
var _recoil_soft := Vector2.ZERO
var _alert_soft := Vector2.ZERO
var _head: Sprite2D
var _torso: Sprite2D
var _hips: Sprite2D
var _tail: Sprite2D
var _wings: Array[Sprite2D] = []
var _blades: Array[Sprite2D] = []
var _pods: Array[Sprite2D] = []
var _arms: Array[Sprite2D] = []
var _claws: Array[Sprite2D] = []
var _lights: Node2D


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# El orden de creación define el orden de dibujo (de atrás hacia delante)
	for side in [-1.0, 1.0]:
		_wings.append(_part("wing", side, WING_POS, WING_OFF, self))
	for side in [-1.0, 1.0]:
		_blades.append(_part("blade", side, BLADE_POS, BLADE_OFF, self))
	_tail = _part("tail", -1.0, TAIL_POS, TAIL_OFF, self)
	_hips = _part("hips", -1.0, HIPS_POS, HIPS_OFF, self)
	for side in [-1.0, 1.0]:
		var arm := _part("arm_upper", side, ARM_POS, ARM_OFF, self)
		var claw := _part("arm_claw", side, CLAW_POS, CLAW_OFF, arm)
		claw.show_behind_parent = true
		_arms.append(arm)
		_claws.append(claw)
	_torso = _part("torso", -1.0, TORSO_POS, TORSO_OFF, self)
	for side in [-1.0, 1.0]:
		_pods.append(_part("pod", side, POD_POS, POD_OFF, self))
	_head = _part("head", -1.0, HEAD_POS, HEAD_OFF, self)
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

	var body_y: float = sin(w * 2.0) * 1.8 - kick * 3.0
	var breath: float = sin(w * 2.0 - 0.8)
	_torso.position.y = TORSO_POS.y + body_y
	_torso.scale = Vector2(1.0 + breath * 0.015, 1.0 - breath * 0.01)
	_hips.position.y = HIPS_POS.y + body_y
	_head.position.y = HEAD_POS.y + body_y + sin(w * 2.0 - 1.2) * 1.0 - open * 1.5
	_tail.position.y = TAIL_POS.y + body_y
	_tail.scale = Vector2(1.0 + sin(w * 12.0) * 0.04, 1.0 + sin(w * 8.0) * 0.07 + open * 0.16)

	# Aleteo de fénix: subida amplia con un segundo armónico
	var flap: float = sin(w * 2.0 - 0.6) + sin(w * 4.0 - 1.4) * 0.25
	var wing_glow: float = 1.0 + (0.5 + 0.5 * sin(w * 4.0)) * 0.12 + open * 0.3
	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		# Rotación * -side positiva = abrir hacia fuera
		_wings[i].position.y = WING_POS.y + body_y
		_wings[i].rotation = -side * (flap * 0.13 + open * 0.2 - kick * 0.08)
		_wings[i].self_modulate = Color(wing_glow, wing_glow, wing_glow)
		_pods[i].position = Vector2(-POD_POS.x * side + side * open * 1.5, POD_POS.y + body_y)
		_blades[i].position.y = BLADE_POS.y + body_y
		_blades[i].rotation = -side * (sin(w * 2.0 - 1.6) * 0.06 + open * 0.18)
		# La garra sigue al brazo con retraso
		_arms[i].position.y = ARM_POS.y + body_y
		_arms[i].rotation = -side * (sin(w) * 0.09 + open * 0.2 - kick * 0.12)
		_claws[i].rotation = -side * (sin(w - 1.0) * 0.14 + open * 0.25 - kick * 0.08)
	_lights.queue_redraw()


## Brillo de los núcleos: late suave (regeneración) y se enciende al cargar
func _draw_lights() -> void:
	var w: float = _time * TAU / LOOP_TIME
	var power: float = maxf(_charge_soft.y, _alert_soft.y)
	var pulse: float = 0.5 + 0.5 * sin(w * 4.0)
	var centers: Array[Vector2] = [CORE + Vector2(0.0, _torso.position.y - TORSO_POS.y)]
	for pod in _pods:
		centers.append(pod.position + Vector2(0.0, -0.2))
	for p in centers:
		_lights.draw_circle(p, 6.0 + pulse + power * 4.0, Color(WARN_COLOR, 0.12 + pulse * 0.08 + power * 0.25))
		if power > 0.01:
			_lights.draw_circle(p, 3.5 * power, Color(1.0, 0.9, 0.6, power * 0.8))
