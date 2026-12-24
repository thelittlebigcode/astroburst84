extends RefCounted
## Asteroides en pixel art (lava y cristal) con cola de cometa.

const N := 32
const VARIANTS := 3
const MAX_PARTS := 450
# contorno, sombra, medio, claro, brillo
const ROCK := [
	["#12080c", "#2e171c", "#54302c", "#825043", "#b98062"],
	["#0b1026", "#1c2748", "#33456e", "#55709e", "#8fb0d0"],
]
const HOT := [["#c8210a", "#ff6a00", "#ffd23a"], ["#0077b6", "#00d5ff", "#d8ffff"]]
# cabeza -> final de la cola
const TAIL := [["#fff6c2", "#ffc21f", "#ff6a00", "#c8210a", "#4a2430"], ["#ffffff", "#9ff6ff", "#00c8ff", "#2a5cff", "#3a2470"]]

var parts: Array[Dictionary] = []
var texs: Array = []

func _init() -> void:
	for kind in 2:
		var list: Array[ImageTexture] = []
		for v in VARIANTS:
			list.append(_build(kind, 71 + kind * 10 + v))
		texs.append(list)

func clear() -> void:
	parts.clear()

func _build(kind: int, rseed: int) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = rseed
	var edge: Array[float] = []
	for i in 11:
		edge.append(rng.randf_range(11.0, 14.5))
	var craters: Array[Vector3] = []
	for i in 5:
		var p := Vector2.from_angle(i * TAU / 5.0 + rng.randf()) * rng.randf_range(4.0, 9.0)
		craters.append(Vector3(p.x, p.y, rng.randf_range(1.8, 3.6)))
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var mid := Vector2(N, N) * 0.5
	for y in N:
		for x in N:
			var p := Vector2(x + 0.5, y + 0.5) - mid
			var f := fposmod(p.angle(), TAU) / TAU * edge.size()
			var rad: float = lerpf(edge[int(f) % 11], edge[(int(f) + 1) % 11], f - floorf(f))
			var d := p.length()
			if d > rad:
				continue
			var light := 2.1 - (p.x + p.y) / rad * 1.5 - pow(d / rad, 3.0) * 0.8
			light += rng.randf_range(-0.35, 0.35) + (0.25 if (x + y) % 2 == 0 else -0.25)
			for c in craters:
				var q := p - Vector2(c.x, c.y)
				if q.length() < c.z:
					light += 1.3 if (q.x + q.y) > c.z * 0.5 else -1.4
			var tone := 0 if d > rad - 1.2 else clampi(roundi(light), 1, 4)
			img.set_pixel(x, y, Color(ROCK[kind][tone]))
	# Grietas incandescentes desde el centro
	for i in 4:
		var p := mid + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3))
		var a := i * TAU / 4.0 + rng.randf()
		for k in 11:
			a += rng.randf_range(-0.8, 0.8)
			p += Vector2.from_angle(a)
			var c := Vector2i(p)
			if img.get_pixelv(c).a == 0.0 or (p - mid).length() > 11.0:
				break
			img.set_pixelv(c, Color(HOT[kind][2 if k < 3 else 1 if k < 7 else 0]))
			if k < 5:
				img.set_pixelv(c + Vector2i.DOWN, Color(HOT[kind][0]))
	return ImageTexture.create_from_image(img)

## Llamar una vez por frame de juego (no avanza en pausa).
func update(delta: float, meteors: Array) -> void:
	for i in range(parts.size() - 1, -1, -1):
		var p := parts[i]
		p["life"] -= delta
		p["pos"] += p["vel"] * delta
		if p["life"] <= 0.0:
			parts.remove_at(i)
	for m in meteors:
		# Más velocidad = cola más densa; al frenarlo a tiros se apaga
		m["emit"] = float(m.get("emit", 0.0)) + delta * (35.0 + float(m["speed"]) * 0.4)
		while m["emit"] >= 1.0 and parts.size() < MAX_PARTS:
			m["emit"] -= 1.0
			var r: float = m["radius"]
			var off := Vector2(randf_range(-0.75, 0.75) * r, randf_range(-0.6, 0.1) * r)
			var spark := randf() < 0.12
			var life := randf_range(0.25, 0.6)
			parts.append({
				"pos": (m["pos"] as Vector2) + off,
				"vel": Vector2(off.x * (2.2 if spark else -0.9), -randf_range(20.0, 90.0)),
				"life": life, "max": life, "kind": m["kind"],
				"size": 2.0 if spark else randf_range(5.0, 10.0),
			})

func draw(canvas: CanvasItem, meteors: Array, t: float) -> void:
	# Estela de luz detrás de cada roca
	for m in meteors:
		var pos: Vector2 = m["pos"]
		var r: float = m["radius"]
		var glow := Color(TAIL[m["kind"]][2])
		var length: float = 30.0 + float(m["speed"]) * 0.35
		for k in [1.0, 0.6]:
			canvas.draw_polygon(
				PackedVector2Array([pos + Vector2(-r * k, 0), pos + Vector2(sin(t * 17.0) * 3.0, -length * (0.7 + k * 0.6)), pos + Vector2(r * k, 0)]),
				PackedColorArray([Color(glow, 0.28), Color(glow, 0.0), Color(glow, 0.28)]))
		canvas.draw_circle(pos, r * 1.2, Color(glow, 0.14))
	for p in parts:
		var k: float = 1.0 - p["life"] / p["max"]
		var s := maxf(2.0, roundf(p["size"] * (1.0 - k) / 2.0) * 2.0)
		var col := Color(TAIL[p["kind"]][mini(4, int(k * 5.0))])
		col.a = 1.0 - k * 0.7
		var at: Vector2 = (p["pos"] as Vector2).snapped(Vector2(2, 2))
		canvas.draw_rect(Rect2(at - Vector2(s, s) * 0.5, Vector2(s, s)), col)
	for m in meteors:
		if not m.has("variant"):
			m["variant"] = randi() % VARIANTS
		var flash: float = clampf(m["flash"], 0.0, 1.0)
		var sc: float = float(m["radius"]) / 13.0
		canvas.draw_set_transform((m["pos"] as Vector2).round(), m["rot"], Vector2(sc, sc))
		canvas.draw_texture(texs[m["kind"]][m["variant"]], Vector2(-N, -N) * 0.5, Color.WHITE.lerp(Color(4, 4, 4), flash))
		canvas.draw_set_transform(Vector2.ZERO)
