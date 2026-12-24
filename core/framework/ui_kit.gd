extends Node
## Capa común de UX: botones táctiles, foco, animaciones, atrás, confirmaciones y transición.

const SHOW_TEST_TOOLS := false # true para ver los botones de prueba de jefes y niveles
const ACCENT := Color("#ffd23a")
var armed := {}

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
	for b: Button in root.find_children("*", "Button", true, false):
		b.add_theme_stylebox_override("focus", ring)
		var row := str(b.get_parent().name)
		if not row.ends_with("TestRow") and row != "DifficultyRow" and b.name != &"PauseBtn":
			b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 40.0)
		b.button_down.connect(_press.bind(b, 0.96))
		b.button_up.connect(_press.bind(b, 1.0))
	if not SHOW_TEST_TOOLS:
		for n in root.find_children("*TestRow", "", true, false) + root.find_children("*TestLabel", "", true, false):
			n.hide()
	var dup := root.find_child("ShipSectionLabel", true, false)
	if dup:
		dup.hide() # repetía el título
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
	for n in ["ResumeBtn", "PlayBtn", "RetryBtn", "ContinueBtn", "NextMissionBtn", "CloseSettingsBtn"]:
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
	for n in ["CloseSettingsBtn", "CancelBtn"]:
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
