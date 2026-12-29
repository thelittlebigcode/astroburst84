extends Node
## Capa común de UX: botones táctiles, foco, animaciones, atrás, confirmaciones y transición.

const SHOW_TEST_TOOLS := false # true para ver los botones de prueba de jefes y niveles
const ACCENT := Color("#ffb84c")
var armed := {}

static func build_pixel_checkbox_tex(checked: bool) -> ImageTexture:
	var img := Image.create(18, 18, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var border := Color(0.9686, 0.9451, 0.8902, 1.0)
	var bg := Color(0.1686, 0.0980, 0.2392, 1.0)
	var fill := Color(0.3608, 0.8824, 0.9020, 1.0)
	var check_c := Color(1.0, 0.9608, 0.8392, 1.0)
	for y in range(18):
		for x in range(18):
			if x < 2 or x >= 16 or y < 2 or y >= 16:
				img.set_pixel(x, y, border)
			else:
				img.set_pixel(x, y, fill if checked else bg)
	if checked:
		var pts: Array[Vector2i] = [
			Vector2i(4, 9), Vector2i(5, 10), Vector2i(6, 11), Vector2i(7, 12),
			Vector2i(8, 11), Vector2i(9, 10), Vector2i(10, 9), Vector2i(11, 8), Vector2i(12, 7), Vector2i(13, 6),
			Vector2i(4, 10), Vector2i(5, 11), Vector2i(6, 12), Vector2i(7, 13),
			Vector2i(8, 12), Vector2i(9, 11), Vector2i(10, 10), Vector2i(11, 9), Vector2i(12, 8), Vector2i(13, 7)
		]
		for p in pts:
			img.set_pixel(p.x, p.y, check_c)
	return ImageTexture.create_from_image(img)

static func build_pixel_grabber_tex() -> ImageTexture:
	var img := Image.create(12, 18, false, Image.FORMAT_RGBA8)
	var border := Color(0.9686, 0.9451, 0.8902, 1.0)
	var core := Color(1.0, 0.7216, 0.2980, 1.0)
	for y in range(18):
		for x in range(12):
			var is_edge: bool = x < 2 or x >= 10 or y < 2 or y >= 16
			img.set_pixel(x, y, border if is_edge else core)
	return ImageTexture.create_from_image(img)

static func style_settings_controls(checks: Array, sliders: Array) -> void:
	var tex_on: ImageTexture = build_pixel_checkbox_tex(true)
	var tex_off: ImageTexture = build_pixel_checkbox_tex(false)
	var box_bg := StyleBoxFlat.new()
	box_bg.bg_color = Color(0.11, 0.06, 0.17, 0.9)
	box_bg.border_color = Color(0.3608, 0.8824, 0.9020, 0.65)
	box_bg.set_border_width_all(1)
	box_bg.set_corner_radius_all(4)
	box_bg.set_content_margin_all(6)
	for cb in checks:
		if cb == null:
			continue
		cb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cb.add_theme_icon_override("checked", tex_on)
		cb.add_theme_icon_override("unchecked", tex_off)
		cb.add_theme_stylebox_override("normal", box_bg)
		cb.add_theme_stylebox_override("hover", box_bg)
		cb.add_theme_stylebox_override("pressed", box_bg)
		cb.add_theme_stylebox_override("focus", box_bg)
		cb.add_theme_color_override("font_color", Color(0.9686, 0.9451, 0.8902, 1.0))
		cb.add_theme_font_size_override("font_size", 9)

	var grabber_tex: ImageTexture = build_pixel_grabber_tex()
	var track_bg := StyleBoxFlat.new()
	track_bg.bg_color = Color(0.11, 0.06, 0.17, 1.0)
	track_bg.border_color = Color(0.3608, 0.8824, 0.9020, 0.6)
	track_bg.set_border_width_all(1)
	track_bg.content_margin_top = 4
	track_bg.content_margin_bottom = 4
	var track_fill := StyleBoxFlat.new()
	track_fill.bg_color = Color(0.3608, 0.8824, 0.9020, 1.0)
	track_fill.content_margin_top = 4
	track_fill.content_margin_bottom = 4
	for sl in sliders:
		if sl == null:
			continue
		sl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sl.add_theme_icon_override("grabber", grabber_tex)
		sl.add_theme_icon_override("grabber_highlight", grabber_tex)
		sl.add_theme_stylebox_override("slider", track_bg)
		sl.add_theme_stylebox_override("grabber_area", track_fill)
		sl.add_theme_stylebox_override("grabber_area_highlight", track_fill)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup.call_deferred()

func _es() -> bool:
	return TranslationServer.get_locale().begins_with("es")

func _setup() -> void:
	var root := get_parent()
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = ACCENT
	ring.set_border_width_all(3)
	ring.set_corner_radius_all(6)
	ring.set_expand_margin_all(3)
	var dimmer: Control = root.get("ship_select_dimmer") as Control
	if dimmer == null:
		return
	var panel := dimmer.get_node("Center/ShipSelectPanel")
	var sel := preload("res://core/framework/ship_select_ui.gd").new()
	sel.game = root
	var box := panel.get_node("VBox")
	box.add_child(sel)
	box.move_child(sel, 0)
	dimmer.visibility_changed.connect(func() -> void:
		if dimmer.visible:
			sel.refresh.call_deferred())
	if dimmer.visible:
		sel.refresh.call_deferred()
	# Jerarquía común: dorado = acción principal
	var primary := StyleBoxFlat.new()
	primary.bg_color = ACCENT
	primary.set_corner_radius_all(6)
	for n in ["ResumeBtn", "RetryBtn", "ContinueBtn", "NextMissionBtn"]:
		var p := root.find_child(n, true, false) as Button
		if p:
			p.add_theme_stylebox_override("normal", primary)
			p.add_theme_stylebox_override("hover", primary)
			for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
				p.add_theme_color_override(c, Color("#2b193d"))
	for b: Button in root.find_children("*", "Button", true, false):
		b.add_theme_stylebox_override("focus", ring)
		var row := str(b.get_parent().name)
		if not row.ends_with("TestRow") and b.name != &"PauseBtn":
			b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 40.0)
		b.button_down.connect(_press.bind(b, 0.96))
		b.button_up.connect(_press.bind(b, 1.0))
	if not SHOW_TEST_TOOLS:
		for n in root.find_children("*TestRow", "", true, false) + root.find_children("*TestLabel", "", true, false):
			n.hide()
	for d: Control in root.find_children("*Dimmer", "ColorRect", true, false):
		d.visibility_changed.connect(_opened.bind(d))
		if d.visible:
			_opened(d)
	_confirm(root, "RestartBtn")
	_confirm(root, "PauseExitBtn")
	_confirm(root, "ResetScoreBtn")
	# Textos que estaban fijos en español
	if not _es():
		for pair in [["¡PERDISTE!", "GAME OVER"], ["REINTENTAR", "RETRY"], ["EXPULSAR CARTUCHO", "MAIN MENU"]]:
			for c in root.find_children("*", "", true, false):
				if (c is Label or c is Button) and c.text == pair[0]:
					c.text = pair[1]
	_fade_in()
	var start := root.find_child("StartButton", true, false) as Button
	if start:
		start.grab_focus()

func _press(b: Button, s: float) -> void:
	b.pivot_offset = b.size * 0.5
	create_tween().tween_property(b, "scale", Vector2(s, s), 0.07)

func _opened(d: Control) -> void:
	if not d.visible:
		armed.clear()
		return
	await get_tree().process_frame
	var panels := d.find_children("*", "PanelContainer", true, false)
	if panels.is_empty() or not d.visible:
		return
	var p: Control = panels[0]
	p.pivot_offset = p.size * 0.5
	p.scale = Vector2(0.92, 0.92)
	d.modulate.a = 0.0
	var tw := create_tween().set_parallel()
	tw.tween_property(p, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(d, "modulate:a", 1.0, 0.12)
	for n in ["ResumeBtn", "RetryBtn", "ContinueBtn", "NextMissionBtn", "CloseSettingsBtn"]:
		var b := d.find_child(n, true, false) as Button
		if b:
			b.grab_focus()

## Las acciones que borran la partida piden un segundo toque.
func _confirm(root: Node, btn_name: String) -> void:
	var b := root.find_child(btn_name, true, false) as Button
	if b == null:
		return
	var actions: Array[Callable] = []
	for c in b.pressed.get_connections():
		actions.append(c["callable"])
		b.pressed.disconnect(c["callable"])
	b.pressed.connect(func() -> void:
		if armed.has(b):
			b.text = armed[b]
			armed.clear()
			for a in actions:
				a.call()
			return
		var old := b.text
		armed[b] = old
		b.text = "¿SEGURO? TOCA OTRA VEZ" if _es() else "SURE? TAP AGAIN"
		await get_tree().create_timer(2.5).timeout
		if armed.erase(b):
			b.text = old)

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if get_parent().is_ship_select:
		get_viewport().set_input_as_handled()
		get_parent()._on_ship_select_cancel_pressed()
		return
	for n in ["CloseSettingsBtn"]:
		var b := get_parent().find_child(n, true, false) as Button
		if b and b.is_visible_in_tree():
			get_viewport().set_input_as_handled()
			b.pressed.emit()
			return

func _fade_in() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	var r := ColorRect.new()
	r.color = Color("#0d0818")
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(r)
	add_child(layer)
	var tw := create_tween()
	tw.tween_property(r, "modulate:a", 0.0, 0.3)
	tw.tween_callback(layer.queue_free)
