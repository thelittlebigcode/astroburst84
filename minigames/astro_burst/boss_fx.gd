extends Node2D
## Vuelo y efectos especiales de los jefes 2 a 6, envolviendo su rig de piezas.
## Todo depende de la fase del ciclo (0..1) con multiplicadores enteros: el loop es continuo.

const LOOP_TIME: float = 4.0
const LIGHT_SHADER := preload("res://minigames/astro_burst/boss_fx.gdshader")

## Estilo de cada nivel: colores, vuelo (vaivén x, y, alabeo), órbita y núcleos de energía
const STYLES: Dictionary = {
	2: {"a": Color(1.0, 0.55, 0.1), "b": Color(1.0, 0.9, 0.35), "fly": Vector3(3.5, 2.6, 0.030),
		"orbit": Vector2(78, 24), "cores": [Vector2(0, 4), Vector2(-46, -8), Vector2(46, -8)]},
	3: {"a": Color(0.15, 0.75, 1.0), "b": Color(0.85, 1.0, 1.0), "fly": Vector3(2.0, 3.4, 0.022),
		"orbit": Vector2(72, 30), "cores": [Vector2(0, 8), Vector2(0, -40)]},
	4: {"a": Color(1.0, 0.3, 0.05), "b": Color(1.0, 0.8, 0.15), "fly": Vector3(3.0, 2.2, 0.026),
		"orbit": Vector2(80, 28), "cores": [Vector2(0, -5), Vector2(-37, 12), Vector2(37, 12)]},
	5: {"a": Color(0.1, 0.55, 1.0), "b": Color(0.45, 1.0, 1.0), "fly": Vector3(4.5, 2.0, 0.040),
		"orbit": Vector2(78, 22), "cores": [Vector2(0, -12), Vector2(-39, -18), Vector2(39, -18)]},
	6: {"a": Color(0.95, 0.15, 0.85), "b": Color(1.0, 0.65, 0.2), "fly": Vector3(3.0, 3.6, 0.032),
		"orbit": Vector2(76, 30), "cores": [Vector2(0, -34), Vector2(-47, 0), Vector2(47, 0)]},
}

var warn: float = 0.0
var beam: float = 0.0

var _level: int = 2
var _style: Dictionary = {}
var _rig: Node2D
var _ship: Node2D
var _back: Node2D
var _front: Node2D
var _material: ShaderMaterial
var _time: float = 0.0
var _charge: float = 0.0


func setup(rig: Node2D, level: int) -> void:
	_rig = rig
	_level = level
	_style = STYLES[level]
	_back = Node2D.new()
	_back.draw.connect(_draw_back)
	add_child(_back)
	_ship = Node2D.new()
	add_child(_ship)
	_ship.add_child(_rig)
	_material = ShaderMaterial.new()
	_material.shader = LIGHT_SHADER
	var light: Color = _style["b"]
	_material.set_shader_parameter("glow_color", Vector3(light.r, light.g, light.b))
	_apply_material(_rig)
	_front = Node2D.new()
	_front.draw.connect(_draw_front)
	add_child(_front)
	animate(0.0, 0.0, 0.0)


func _apply_material(node: Node) -> void:
	if node is Sprite2D:
		(node as Sprite2D).material = _material
	for child in node.get_children():
		_apply_material(child)


func animate(delta: float, charge: float, recoil: float) -> void:
	if _level == 6:
		_rig.warn = warn
		_rig.beam = beam
	_rig.animate(delta, charge, recoil)
	_time = fposmod(_time + delta, LOOP_TIME)
	_charge = lerpf(_charge, charge, 1.0 - exp(-10.0 * delta))
	var w: float = _time * TAU / LOOP_TIME
	var fly: Vector3 = _style["fly"]
	_ship.position = Vector2(sin(w) * fly.x, sin(w * 2.0) * fly.y)
	_ship.rotation = sin(w - 0.6) * fly.z
	_material.set_shader_parameter("u", _time / LOOP_TIME)
	_material.set_shader_parameter("charge", _charge)
	if is_inside_tree():
		_material.set_shader_parameter("origin", _ship.global_position)
	_back.queue_redraw()
	_front.queue_redraw()


func _u() -> float:
	return _time / LOOP_TIME


func _core(i: int) -> Vector2:
	var cores: Array = _style["cores"]
	return _ship.transform * (cores[i] as Vector2)


# ---------------------------------------------------------------- capas

func _draw_back() -> void:
	_draw_orbit(false)


func _draw_front() -> void:
	_draw_orbit(true)
	_draw_glints()
	_draw_charge()
	match _level:
		2: # plasma entre el torso y los propulsores
			_draw_arc_bolt(_core(1), _core(0), 0)
			_draw_arc_bolt(_core(2), _core(0), 0)
		5: # descargas entre la cabina y las turbinas, y aros de escaneo
			_draw_arc_bolt(_core(1), _core(0), 1)
			_draw_arc_bolt(_core(2), _core(0), 1)
		6: # relámpagos psíquicos de la cúpula a los cañones
			_draw_arc_bolt(_core(0), _core(1), 2)
			_draw_arc_bolt(_core(0), _core(2), 2)


## Elementos en órbita inclinada: pasan por detrás y por delante de la nave
func _draw_orbit(front: bool) -> void:
	if _level != 3 and _level != 6:
		return
	var layer: Node2D = _front if front else _back
	var orbit: Vector2 = _style["orbit"]
	var count: int = 6
	for i in count:
		var a: float = TAU * (_u() + float(i) / float(count))
		if (sin(a) >= 0.0) != front:
			continue
		var depth: float = 0.65 + 0.35 * sin(a)
		var p := Vector2(cos(a) * orbit.x, sin(a) * orbit.y + cos(a) * 8.0 + 6.0)
		var size: float = 2.0 + depth * 2.5
		var spin: float = TAU * _u() * 4.0 + float(i)
		if _level == 3: # cristales de hielo
			_diamond(layer, p, Vector2(size * 0.7, size * 1.6), sin(spin) * 0.35, _style["a"], _style["b"])
		else: # esferas psíquicas
			layer.draw_circle(p, size, Color(_style["a"], 0.6))
			layer.draw_circle(p, size * 0.45, Color.WHITE)


func _diamond(layer: Node2D, p: Vector2, half: Vector2, angle: float, body: Color, core: Color) -> void:
	var pts := PackedVector2Array()
	for v in [Vector2(0, -half.y), Vector2(half.x, 0), Vector2(0, half.y), Vector2(-half.x, 0)]:
		pts.append(p + (v as Vector2).rotated(angle))
	layer.draw_colored_polygon(pts, body)
	layer.draw_line(p, pts[0], core, 1.0)
	layer.draw_line(p, pts[1], core, 1.0)


## Destellos en cruz que aparecen sobre el casco
func _draw_glints() -> void:
	var spots: Array[Vector2] = [Vector2(24, -26), Vector2(46, -6), Vector2(14, 20), Vector2(36, 24), Vector2(6, -44)]
	for i in spots.size():
		var k: float = fposmod(_u() * 2.0 + float(i) * 0.37, 1.0)
		if k > 0.22:
			continue
		var s: float = sin(k / 0.22 * PI)
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var p: Vector2 = (_ship.transform * Vector2(spots[i].x * side, spots[i].y)).round()
		var r: float = 1.0 + s * 5.0
		var col := Color(_style["b"], s)
		_front.draw_line(p - Vector2(r, 0), p + Vector2(r, 0), col, 1.0)
		_front.draw_line(p - Vector2(0, r), p + Vector2(0, r), col, 1.0)
		_front.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color(1, 1, 1, s))


## Relámpago quebrado que aparece a ratos; su forma sale del instante del ciclo
func _draw_arc_bolt(from: Vector2, to: Vector2, offset: int) -> void:
	var step: int = int(_u() * 48.0) % 48 # 12 formas por segundo
	if (step / 6 + offset) % 2 != 0:
		return
	var pts := PackedVector2Array()
	var normal: Vector2 = (to - from).orthogonal().normalized()
	for s in 7:
		var k: float = float(s) / 6.0
		var jitter: float = sin(float(step * 7 + s * 13)) * 5.0 * sin(k * PI)
		pts.append(from.lerp(to, k) + normal * jitter)
	_front.draw_polyline(pts, Color(_style["a"], 0.7), 3.0)
	_front.draw_polyline(pts, Color(_style["b"], 0.95), 1.0)


## Al cargar un disparo, el núcleo se enciende
func _draw_charge() -> void:
	if _charge < 0.05:
		return
	var center: Vector2 = _core(0)
	_front.draw_circle(center, 7.0 * _charge, Color(_style["a"], 0.45))
	_front.draw_circle(center, 2.5 * _charge, Color.WHITE)
