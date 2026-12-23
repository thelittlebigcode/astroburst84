extends Node2D
## Capa aditiva: brillos, nebulosas, ondas de choque, textos flotantes y combo.

const COMBO_WINDOW := 2.5
var game: Node
var combo := 0
var combo_left := 0.0
var rings: Array[Dictionary] = []
var texts: Array[Dictionary] = []
var glow: GradientTexture2D
var t := 0.0

func _init(p_game: Node) -> void:
	game = p_game
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = m
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	glow = GradientTexture2D.new()
	glow.gradient = g
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func reset() -> void:
	combo = 0
	combo_left = 0.0
	rings.clear()
	texts.clear()

func multiplier() -> int:
	return mini(5, 1 + combo / 5)

## Registra una baja y devuelve los puntos ya multiplicados.
func kill(pos: Vector2, base: int, col: Color) -> int:
	combo += 1
	combo_left = COMBO_WINDOW
	var pts := base * multiplier()
	rings.append({"pos": pos, "age": 0.0, "col": col})
	texts.append({"pos": pos, "age": 0.0, "txt": str(pts), "col": col.lightened(0.5)})
	return pts

func _process(delta: float) -> void:
	if game.is_paused or game.is_story_card:
		return
	t += delta
	combo_left -= delta
	if combo_left <= 0.0:
		combo = 0
	for list in [rings, texts]:
		for i in range(list.size() - 1, -1, -1):
			list[i]["age"] += delta
			if list[i]["age"] > 0.6:
				list.remove_at(i)
	queue_redraw()

func _blob(pos: Vector2, r: float, col: Color, a: float) -> void:
	draw_texture_rect(glow, Rect2(pos - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(col.r, col.g, col.b, a))

func _draw() -> void:
	var lo: Vector2 = game.play_min
	var size: Vector2 = game.play_max - lo
	var tint: Color = game.LEVEL_COLORS[clampi(game.current_level - 1, 0, 6)]
	# Nebulosas lentas para dar profundidad
	for i in 3:
		var y := fposmod(t * (7.0 + i * 4.0) + i * 270.0, size.y + 440.0) - 220.0
		_blob(lo + Vector2(size.x * (0.15 + 0.35 * i), y), 190.0, tint, 0.10)
	if game.is_active:
		for b in game.player_bullets:
			_blob(b.pos, b.width * 3.0, b.color, 0.45)
		for b in game.enemy_bullets:
			_blob(b.pos, b.radius * 3.2, game.COL_STRAWBERRY, 0.55)
		var flame := 1.0 + 0.25 * sin(t * 38.0)
		_blob(game.player_pos + Vector2(0, 15), 11.0 * flame, game.COL_APRICOT, 0.8)
		_blob(game.player_pos, 26.0, game.COL_SKY, 0.2)
	for p in game.particles:
		_blob(p.pos, p.size * 3.0, p.color, 0.5 * p.life / p.max_life)
	for r in rings:
		var k: float = r["age"] / 0.6
		var c: Color = r["col"]
		draw_arc(r["pos"], 8.0 + 42.0 * sqrt(k), 0.0, TAU, 32, Color(c.r, c.g, c.b, 1.0 - k), 3.0 * (1.0 - k) + 0.5)
	var font := ThemeDB.fallback_font
	for s in texts:
		var c: Color = s["col"]
		c.a = 1.0 - s["age"] / 0.6
		draw_string(font, s["pos"] + Vector2(-20, -10.0 - 40.0 * s["age"]), s["txt"], HORIZONTAL_ALIGNMENT_CENTER, 40, 12, c)
	if game.is_active and combo >= 3:
		var at := Vector2(game.play_max.x - 110.0, lo.y + size.y * 0.22)
		draw_string(font, at, "x%d  %d" % [multiplier(), combo], HORIZONTAL_ALIGNMENT_RIGHT, 100, 20, game.COL_VANILLA)
		draw_rect(Rect2(at + Vector2(40, 6), Vector2(60.0 * combo_left / COMBO_WINDOW, 3)), game.COL_APRICOT)
