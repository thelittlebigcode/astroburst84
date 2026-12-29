class_name ArcadeLauncher
extends Control

## Launcher Arcade Principal (Edición Synthwave '80s).
## TV retro de los 80s fija al cambiar cartuchos, estática TV (~0.45s),
## música MP3 por cartucho y navegación limpia entre juegos.

const CARTRIDGES: Array[Dictionary] = [
	{
		"id": "astro_burst",
		"channel": "CH-03",
		"title": "ASTRO BURST '84",
		"genre": "SHMUP · BULLET GRAZE",
		"year": "1984",
		"accent_color": Color(1.0000, 0.3020, 0.4275, 1.0),
		"scene_path": "res://minigames/astro_burst/minigame_astro_burst.tscn",
		"music_path": "res://assets/music/welcome.mp3",
		"high_score": 0
	}
]

@onready var launcher_ui: Control = $SafeAreaRoot/LauncherUI
@onready var minigame_container: Node2D = $MinigameContainer

# Cabecera
@onready var header_tv_icon: TextureRect = $SafeAreaRoot/LauncherUI/MainVBox/TopBar/HeaderTVIcon
@onready var music_icon_rect: TextureRect = $SafeAreaRoot/LauncherUI/MainVBox/TopBar/MusicToggleRow/MusicIcon
@onready var music_status_label: Label = $SafeAreaRoot/LauncherUI/MainVBox/TopBar/MusicToggleRow/MusicStatusLabel
@onready var music_switch_btn: Button = $SafeAreaRoot/LauncherUI/MainVBox/TopBar/MusicToggleRow/MusicSwitch
@onready var music_switch_knob: Panel = $SafeAreaRoot/LauncherUI/MainVBox/TopBar/MusicToggleRow/MusicSwitch/Knob

# Zona de Cartucho / TV Retro 80s
@onready var meta_pill: PanelContainer = $SafeAreaRoot/LauncherUI/MainVBox/MetaPill
@onready var game_icon_rect: TextureRect = $SafeAreaRoot/LauncherUI/MainVBox/MetaPill/MetaRow/GameIcon
@onready var cart_year_label: Label = $SafeAreaRoot/LauncherUI/MainVBox/MetaPill/MetaRow/YearGenreLabel
@onready var cart_title_label: Label = $SafeAreaRoot/LauncherUI/MainVBox/TitleLabel

@onready var monitor_frame: PanelContainer = $SafeAreaRoot/LauncherUI/MainVBox/MonitorFrame
@onready var screen_bezel: PanelContainer = $SafeAreaRoot/LauncherUI/MainVBox/MonitorFrame/TVBodyHBox/ScreenBezel
@onready var cartridge_preview: CartridgePreview = $SafeAreaRoot/LauncherUI/MainVBox/MonitorFrame/TVBodyHBox/ScreenBezel/ScreenVBox/PreviewArea/CartridgePreview
@onready var tv_static_overlay: ColorRect = $SafeAreaRoot/LauncherUI/MainVBox/MonitorFrame/TVBodyHBox/ScreenBezel/ScreenVBox/PreviewArea/TVStaticOverlay
@onready var no_signal_label: Label = $SafeAreaRoot/LauncherUI/MainVBox/MonitorFrame/TVBodyHBox/ScreenBezel/ScreenVBox/PreviewArea/NoSignalLabel
@onready var divider_top: ColorRect = $SafeAreaRoot/LauncherUI/MainVBox/MonitorFrame/TVBodyHBox/ScreenBezel/ScreenVBox/Divider1
@onready var cart_score_label: Label = $SafeAreaRoot/LauncherUI/MainVBox/MonitorFrame/TVBodyHBox/ScreenBezel/ScreenVBox/HighScoreLabel

# Controles inferiores
@onready var prev_button: Button = $SafeAreaRoot/LauncherUI/MainVBox/SelectorRow/PrevButton
@onready var next_button: Button = $SafeAreaRoot/LauncherUI/MainVBox/SelectorRow/NextButton
@onready var page_indicator_label: Label = $SafeAreaRoot/LauncherUI/MainVBox/SelectorRow/PageIndicator
@onready var play_button: Button = $SafeAreaRoot/LauncherUI/MainVBox/ActionButtons/PlayButton
@onready var home_high_score_label: Label = $SafeAreaRoot/LauncherUI/MainVBox/HomeHighScoreLabel
@onready var hero_flight_view: Control = $SafeAreaRoot/LauncherUI/MainVBox/HeroFlightView
@onready var settings_button: Button = $SafeAreaRoot/LauncherUI/MainVBox/ActionButtons/SettingsButton
@onready var exit_button: Button = $SafeAreaRoot/LauncherUI/MainVBox/ActionButtons/ExitButton
@onready var starfield_canvas: Control = $StarfieldCanvas
@onready var settings_dimmer: ColorRect = $SettingsLayer/SettingsDimmer
@onready var settings_title_label: Label = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/Title
@onready var sound_check: CheckBox = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/SoundCheck
@onready var music_vol_label: Label = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/MusicVolBox/MusicVolLabel
@onready var music_vol_slider: HSlider = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/MusicVolBox/MusicVolSlider
@onready var sfx_vol_label: Label = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/SfxVolBox/SfxVolLabel
@onready var sfx_vol_slider: HSlider = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/SfxVolBox/SfxVolSlider
@onready var haptics_check: CheckBox = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/HapticsCheck
@onready var crt_check: CheckBox = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/CrtCheck
@onready var lang_toggle_btn: Button = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/LangToggleBtn
@onready var reset_score_btn: Button = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/ResetScoreBtn
@onready var close_settings_btn: Button = $SettingsLayer/SettingsDimmer/Center/Panel/VBox/CloseSettingsBtn
@onready var crt_overlay: ColorRect = $CRTLayer/CRTOverlay

var crt_enabled: bool = true
var _menu_stars: Array[Dictionary] = []
var _hero_ship_texs: Array[ImageTexture] = []
var _home_time: float = 0.0
var _p1_pos: Vector2 = Vector2(240.0, 6.0)
var _p2_pos: Vector2 = Vector2(90.0, 150.0)

var current_index: int = 0
var active_minigame: MinigameBase = null
var is_transitioning: bool = false
var high_scores: Dictionary = {}
var _channel_switch_id: int = 0

func _ready() -> void:
	add_child(preload("res://core/framework/ui_kit.gd").new())
	_init_locale()
	_apply_safe_area()
	_setup_retro_icons()
	_setup_settings_controls()
	_init_menu_stars()
	crt_enabled = SaveManager.crt_enabled
	if crt_overlay:
		crt_overlay.visible = crt_enabled
	RetroAudio.set_music_muted(SaveManager.music_muted)
	RetroAudio.set_sound_muted(SaveManager.sound_muted)
	RetroAudio.set_music_volume(SaveManager.music_volume)
	RetroAudio.set_sfx_volume(SaveManager.sfx_volume)
	Haptics.set_enabled(SaveManager.haptics_enabled)
	_init_scores()
	_update_cartridge_display(false)
	_update_music_switch_visual()
	_show_studio_splash()
	tv_static_overlay.visible = false
	no_signal_label.visible = false
	if prev_button:
		prev_button.visible = false
	if next_button:
		next_button.visible = false
	if page_indicator_label:
		page_indicator_label.visible = false

func _show_studio_splash() -> void:
	if not ResourceLoader.exists("res://assets/android/logo-rz.png"):
		return
	is_transitioning = true
	launcher_ui.visible = false
	RetroAudio.stop_cartridge_music()
	var splash_layer := CanvasLayer.new()
	splash_layer.layer = 120
	add_child(splash_layer)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color.WHITE
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	splash_layer.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.add_child(center)

	var logo := TextureRect.new()
	logo.texture = load("res://assets/android/logo-rz.png") as Texture2D
	logo.custom_minimum_size = Vector2(240.0, 240.0)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.modulate.a = 0.0
	center.add_child(logo)

	var tw: Tween = create_tween()
	tw.tween_property(logo, "modulate:a", 1.0, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.0)
	tw.tween_property(logo, "modulate:a", 0.0, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.finished.connect(func() -> void:
		if is_instance_valid(splash_layer):
			splash_layer.queue_free()
		launcher_ui.visible = true
		is_transitioning = false
		RetroAudio.play_cartridge_music(CARTRIDGES[current_index]["music_path"])
	)

func _init_menu_stars() -> void:
	_menu_stars.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var sizes: Array[float] = [1.5, 2.5, 4.0]
	for i in range(48):
		var sz: float = sizes[i % 3]
		var spd: float = 16.0 + sz * 11.0
		_menu_stars.append({
			"pos": Vector2(rng.randf_range(0.0, 360.0), rng.randf_range(0.0, 1.0)),
			"size": sz,
			"speed": spd,
			"alpha": rng.randf_range(0.35, 0.90)
		})
	if starfield_canvas:
		starfield_canvas.draw.connect(_on_starfield_draw)
	if hero_flight_view:
		hero_flight_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_build_hero_ship_pixel_art()
		hero_flight_view.draw.connect(_on_hero_flight_draw)

func _build_hero_ship_pixel_art() -> void:
	_hero_ship_texs.clear()
	var grids: Array = [
		[ # Nave 1: Interceptor Cian/Coral (20x20)
			"....................",
			"..DDDD..............",
			"..DRRRD.............",
			"...DCCDD............",
			"...DCCCCDD..........",
			".DDDCCCCCCDD........",
			"DRRCCCCCCCCCDDD.....",
			"DRRRCCCCWWCCCCCDD...",
			"DAAWCCCWWWWWWWWCCDD.",
			"DWWWCCWWWWWWWWWWCCWD",
			"DWWWCCWWWWWWWWWWCCWD",
			"DAAWCCCWWWWWWWWCCDD.",
			"DRRRCCCCWWCCCCCDD...",
			"DRRCCCCCCCCCDDD.....",
			".DDDCCCCCCDD........",
			"...DCCCCDD..........",
			"...DCCDD............",
			"..DRRRD.............",
			"..DDDD..............",
			"...................."
		],
		[ # Nave 2: Caza Lanza Verde/Cian (20x20)
			"....................",
			"....................",
			"...DDDDDDD..........",
			"..DGGGGGGGDD........",
			"...DDDGGGGGGDD......",
			"....DDGGGGGGGGDD....",
			".DDDGGGGCCCCCCCCDD..",
			"DAAWGGGGWWWWWGGGGWD.",
			"DWWWGGGWWWWWWWGGGGWD",
			"DWWWGGGWWWWWWWGGGGWD",
			"DWWWGGGWWWWWWWGGGGWD",
			"DAAWGGGGWWWWWGGGGWD.",
			".DDDGGGGCCCCCCCCDD..",
			"....DDGGGGGGGGDD....",
			"...DDDGGGGGGDD......",
			"..DGGGGGGGDD........",
			"...DDDDDDD..........",
			"....................",
			"....................",
			"...................."
		],
		[ # Nave 3: Crucero Ámbar/Coral (20x20)
			"....................",
			".DDDDD..............",
			".DAAADD.............",
			"..DAAAADD...........",
			"..DDAAAAADD.........",
			"...DDAAAAAADDD......",
			"DRRAAAAAAAAAAAADDD..",
			"DRRRAAWWWWAAAAAWWWDD",
			"DAAWAAWWWWWWWWWWWWWD",
			"DWWWAAWWWWWWWWWWWWWD",
			"DWWWAAWWWWWWWWWWWWWD",
			"DAAWAAWWWWWWWWWWWWWD",
			"DRRRAAWWWWAAAAAWWWDD",
			"DRRAAAAAAAAAAAADDD..",
			"...DDAAAAAADDD......",
			"..DDAAAAADD.........",
			"..DAAAADD...........",
			".DAAADD.............",
			".DDDDD..............",
			"...................."
		]
	]
	for g in grids:
		var img: Image = Image.create(20, 20, false, Image.FORMAT_RGBA8)
		for y in range(20):
			var line: String = g[y]
			for x in range(20):
				var col := Color(0, 0, 0, 0)
				match line[x]:
					"D": col = Color(0.1686, 0.0980, 0.2392, 1.0)
					"C": col = Color(0.3608, 0.8824, 0.9020, 1.0)
					"G": col = Color(0.4941, 0.8510, 0.3412, 1.0)
					"A": col = Color(1.0000, 0.7216, 0.2980, 1.0)
					"R": col = Color(1.0000, 0.3020, 0.4275, 1.0)
					"W": col = Color(1.0000, 0.9608, 0.8392, 1.0)
				img.set_pixel(x, y, col)
		_hero_ship_texs.append(ImageTexture.create_from_image(img))

func _process(delta: float) -> void:
	if _menu_stars.is_empty() or active_minigame != null:
		return
	_home_time += delta
	var w: float = maxf(360.0, size.x)
	var h_view: float = hero_flight_view.size.y if hero_flight_view and hero_flight_view.size.y > 0.0 else 180.0
	_p1_pos.x -= 6.0 * delta
	if _p1_pos.x < -30.0:
		_p1_pos.x = w + 24.0
		_p1_pos.y = randf_range(0.0, h_view * 0.24)
	_p2_pos.x -= 9.5 * delta
	if _p2_pos.x < -20.0:
		_p2_pos.x = w + 18.0
		_p2_pos.y = randf_range(h_view * 0.72, h_view * 0.92)
	for s in _menu_stars:
		s["pos"].x -= float(s["speed"]) * 2.2 * delta
		if s["pos"].x < -6.0:
			s["pos"].x = w + 6.0
	if starfield_canvas:
		starfield_canvas.queue_redraw()
	if hero_flight_view:
		hero_flight_view.queue_redraw()

func _on_hero_flight_draw() -> void:
	if not hero_flight_view or _hero_ship_texs.size() < 3:
		return
	var sz: Vector2 = hero_flight_view.size
	# Planeta 1: sólido opaco arriba, reaparece rápido en otra altura
	var gr: float = 44.0
	var gp: Vector2 = _p1_pos
	hero_flight_view.draw_circle(gp, gr, Color(0.1686, 0.0980, 0.2392, 1.0))
	hero_flight_view.draw_circle(gp + Vector2(-8.0, -9.0), gr * 0.70, Color(0.3608, 0.8824, 0.9020, 0.16))
	hero_flight_view.draw_circle(gp + Vector2(-13.0, -14.0), gr * 0.42, Color(1.0, 0.9608, 0.8392, 0.12))

	# Planeta 2: más pequeño, sólido opaco, reaparece rápido en otra altura
	var gr2: float = 26.0
	var gp2: Vector2 = _p2_pos
	hero_flight_view.draw_circle(gp2, gr2, Color(0.28, 0.08, 0.22, 1.0))
	hero_flight_view.draw_circle(gp2 + Vector2(-5.0, -5.0), gr2 * 0.68, Color(1.0, 0.7216, 0.2980, 0.20))
	hero_flight_view.draw_circle(gp2 + Vector2(-8.0, -8.0), gr2 * 0.38, Color(1.0, 0.9608, 0.8392, 0.14))
	# Primer plano: 3 naves distintas en formación en V
	var center: Vector2 = sz * 0.5
	var offsets: Array[Vector2] = [Vector2(38.0, 0.0), Vector2(-34.0, -44.0), Vector2(-34.0, 44.0)]
	var scales: Array[float] = [66.0, 52.0, 52.0]
	for idx in range(3):
		var bob_y: float = sin(_home_time * 3.2 + float(idx) * 1.2) * 5.5
		var sp: Vector2 = center + offsets[idx] + Vector2(0.0, bob_y)
		var sc: float = scales[idx]
		var fl: float = (12.0 if idx == 0 else 8.0) + float(int(_home_time * 32.0 + float(idx) * 3.0) % 7)
		hero_flight_view.draw_rect(Rect2(sp + Vector2(-sc * 0.45 - fl, -4.0), Vector2(fl, 8.0)), Color(1.0, 0.3020, 0.4275, 0.90))
		hero_flight_view.draw_rect(Rect2(sp + Vector2(-sc * 0.45 - fl * 0.6, -2.0), Vector2(fl * 0.6, 4.0)), Color(1.0, 0.9608, 0.8392, 0.95))
		hero_flight_view.draw_texture_rect(_hero_ship_texs[idx], Rect2(sp - Vector2(sc * 0.5, sc * 0.5), Vector2(sc, sc)), false)

func _on_starfield_draw() -> void:
	if not starfield_canvas:
		return
	var h: float = maxf(640.0, starfield_canvas.size.y)
	for s in _menu_stars:
		var sz: float = float(s["size"])
		var a: float = float(s["alpha"])
		var col: Color = Color(1.0, 0.9608, 0.8392, a) if sz < 3.0 else Color(0.3608, 0.8824, 0.9020, a)
		var p := Vector2(float(s["pos"].x), float(s["pos"].y) * h)
		starfield_canvas.draw_rect(Rect2(p, Vector2(sz, sz)), col)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if settings_dimmer.visible:
			_on_settings_close_pressed()
		elif active_minigame == null and not is_transitioning:
			_on_exit_game_pressed()

func _unhandled_input(event: InputEvent) -> void:
	if active_minigame != null or is_transitioning:
		return

	if event.is_action_pressed("ui_left"):
		_on_prev_pressed()
	elif event.is_action_pressed("ui_right"):
		_on_next_pressed()
	elif event.is_action_pressed("ui_accept"):
		_on_play_pressed()

func _setup_settings_controls() -> void:
	preload("res://core/framework/ui_kit.gd").style_settings_controls(
		[sound_check, haptics_check, crt_check],
		[music_vol_slider, sfx_vol_slider]
	)

func _setup_retro_icons() -> void:
	var sky: Color = Color(0.4980, 0.6863, 0.7686, 1.0)     # #7FAFC4
	var vanilla: Color = Color(0.9686, 0.9451, 0.8902, 1.0) # #F7F1E3
	var ocean: Color = Color(0.2392, 0.4353, 0.5569, 1.0)   # #3D6F8E
	header_tv_icon.texture = RetroIcons.create_icon("crt", sky, ocean)
	music_icon_rect.texture = RetroIcons.create_icon("music_on", vanilla)
	prev_button.icon = RetroIcons.create_icon("prev", vanilla)
	next_button.icon = RetroIcons.create_icon("next", vanilla)
	play_button.icon = null

func _apply_safe_area() -> void:
	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	var window_size: Vector2i = DisplayServer.window_get_size()
	if window_size.x == 0 or window_size.y == 0:
		return
	var safe_root: Control = $SafeAreaRoot
	var top_margin: float = float(safe_area.position.y) / float(window_size.y)
	var bottom_margin: float = float(window_size.y - safe_area.end.y) / float(window_size.y)
	safe_root.anchor_top = top_margin
	safe_root.anchor_bottom = 1.0 - bottom_margin

func _init_scores() -> void:
	for cart in CARTRIDGES:
		var id: String = cart["id"]
		high_scores[id] = SaveManager.get_high_score(id)

func _update_cartridge_display(trigger_static: bool = true) -> void:
	var cart: Dictionary = CARTRIDGES[current_index]
	var id: String = cart["id"]
	var score: int = high_scores.get(id, 0)
	var accent: Color = cart["accent_color"]

	cart_year_label.text = "%s · %s" % [cart["year"], cart["genre"]]
	cart_title_label.text = cart["title"]
	cart_title_label.add_theme_color_override("font_color", Color(0.9686, 0.9451, 0.8902, 1.0))
	cart_score_label.text = "HI-SCORE %06d" % score
	page_indicator_label.text = "CARTUCHO %d / %d" % [current_index + 1, CARTRIDGES.size()]
	game_icon_rect.texture = RetroIcons.create_icon(id, accent, Color(0.9686, 0.9451, 0.8902, 1.0))

	var pill_style: StyleBoxFlat = meta_pill.get_theme_stylebox("panel") as StyleBoxFlat
	if pill_style:
		pill_style.border_color = accent
	var bezel_style: StyleBoxFlat = screen_bezel.get_theme_stylebox("panel") as StyleBoxFlat
	if bezel_style:
		bezel_style.border_color = accent
	divider_top.color = accent * Color(1, 1, 1, 0.55)

	if trigger_static:
		_play_channel_switch_static(cart["channel"], id, cart["music_path"])
	else:
		cartridge_preview.set_game(id)
		RetroAudio.play_cartridge_music(cart["music_path"])

func _play_channel_switch_static(channel_name: String, target_game_id: String, music_path: String) -> void:
	_channel_switch_id += 1
	var my_switch_id: int = _channel_switch_id

	RetroAudio.stop_cartridge_music()
	RetroAudio.play_tv_static()
	tv_static_overlay.visible = true
	no_signal_label.visible = true
	no_signal_label.text = "%s\nNO SIGNAL" % channel_name

	await get_tree().create_timer(0.45).timeout
	if my_switch_id != _channel_switch_id:
		return

	tv_static_overlay.visible = false
	no_signal_label.visible = false
	if prev_button:
		prev_button.visible = false
	if next_button:
		next_button.visible = false
	if page_indicator_label:
		page_indicator_label.visible = false
	cartridge_preview.set_game(target_game_id)
	RetroAudio.play_cartridge_music(music_path, true)

func _on_prev_pressed() -> void:
	if is_transitioning:
		return
	Haptics.pulse_light()
	current_index = posmod(current_index - 1, CARTRIDGES.size())
	_update_cartridge_display(true)

func _on_next_pressed() -> void:
	if is_transitioning:
		return
	Haptics.pulse_light()
	current_index = posmod(current_index + 1, CARTRIDGES.size())
	_update_cartridge_display(true)

func _on_music_switch_pressed() -> void:
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	var muted: bool = RetroAudio.toggle_music_mute()
	SaveManager.set_music_muted(muted)
	_update_music_switch_visual()

func _update_music_switch_visual() -> void:
	var active: bool = not (RetroAudio.is_music_muted or RetroAudio.is_sound_muted)
	var bg: StyleBoxFlat = music_switch_btn.get_theme_stylebox("normal") as StyleBoxFlat
	if bg:
		bg.bg_color = Color(1.0, 0.3020, 0.4275, 1.0) if active else Color(0.3608, 0.8824, 0.9020, 0.5)
	music_switch_knob.position.x = 16.0 if active else 2.0
	var is_es: bool = TranslationServer.get_locale().begins_with("es")
	if is_es:
		music_status_label.text = "MUSICA: SI" if active else "MUSICA: NO"
	else:
		music_status_label.text = "MUSIC: ON" if active else "MUSIC: OFF"

func _on_exit_game_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	RetroAudio.stop_cartridge_music()
	get_tree().quit()

func _on_settings_pressed() -> void:
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	if lang_toggle_btn:
		lang_toggle_btn.visible = true
	if reset_score_btn:
		reset_score_btn.visible = true
	_update_settings_ui()
	settings_dimmer.visible = true

func open_in_game_settings() -> void:
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	if lang_toggle_btn:
		lang_toggle_btn.visible = false
	if reset_score_btn:
		reset_score_btn.visible = false
	_update_settings_ui()
	settings_dimmer.visible = true

func is_settings_open() -> bool:
	return settings_dimmer != null and settings_dimmer.visible

func _on_settings_close_pressed() -> void:
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	settings_dimmer.visible = false

func _on_settings_sound_toggled(toggled_on: bool) -> void:
	Haptics.pulse_light()
	var muted: bool = not toggled_on
	RetroAudio.set_sound_muted(muted)
	SaveManager.set_sound_muted(muted)
	if not muted:
		RetroAudio.play_ui_click()
	_update_music_switch_visual()
	_update_settings_ui()

func _on_settings_music_vol_changed(val: float) -> void:
	RetroAudio.set_music_volume(val)
	if music_vol_label:
		var is_es: bool = TranslationServer.get_locale().begins_with("es")
		music_vol_label.text = ("%s: %d%%" % ["VOL. MÚSICA" if is_es else "MUSIC VOL", int(round(val * 100.0))])

func _on_settings_music_vol_drag_ended(value_changed: bool) -> void:
	if value_changed and music_vol_slider:
		SaveManager.set_music_volume(music_vol_slider.value)
		Haptics.pulse_light()

func _on_settings_sfx_vol_changed(val: float) -> void:
	RetroAudio.set_sfx_volume(val)
	if sfx_vol_label:
		var is_es: bool = TranslationServer.get_locale().begins_with("es")
		sfx_vol_label.text = ("%s: %d%%" % ["VOL. SFX" if is_es else "SFX VOL", int(round(val * 100.0))])

func _on_settings_sfx_vol_drag_ended(value_changed: bool) -> void:
	if value_changed and sfx_vol_slider:
		SaveManager.set_sfx_volume(sfx_vol_slider.value)
		Haptics.pulse_light()
		RetroAudio.play_ui_click()

func _on_settings_haptics_toggled(toggled_on: bool) -> void:
	Haptics.set_enabled(toggled_on)
	SaveManager.set_haptics_enabled(toggled_on)
	if toggled_on:
		Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	_update_settings_ui()

func set_crt_enabled(enabled: bool) -> void:
	crt_enabled = enabled
	if crt_overlay:
		crt_overlay.visible = crt_enabled
	SaveManager.set_crt_enabled(crt_enabled)

func _on_settings_crt_toggled(toggled_on: bool) -> void:
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	set_crt_enabled(toggled_on)
	_update_settings_ui()

func _init_locale() -> void:
	var saved_lang: String = SaveManager.language
	if saved_lang == "es" or saved_lang == "en":
		TranslationServer.set_locale(saved_lang)
	else:
		var sys_lang: String = OS.get_locale_language().to_lower()
		TranslationServer.set_locale("es" if sys_lang == "es" else "en")
	_apply_launcher_locale()

func _on_settings_lang_pressed() -> void:
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	var is_es: bool = TranslationServer.get_locale().begins_with("es")
	var new_lang: String = "en" if is_es else "es"
	TranslationServer.set_locale(new_lang)
	SaveManager.set_language(new_lang)
	_apply_launcher_locale()
	_update_settings_ui()

func _apply_launcher_locale() -> void:
	var is_es: bool = TranslationServer.get_locale().begins_with("es")
	if play_button:
		play_button.text = "COMENZAR" if is_es else "START"
	if settings_button:
		settings_button.text = "CONFIGURACIÓN" if is_es else "SETTINGS"
	if exit_button:
		exit_button.text = "SALIR" if is_es else "EXIT"
	if settings_title_label:
		settings_title_label.text = "CONFIGURACIÓN" if is_es else "SETTINGS"
	if close_settings_btn:
		close_settings_btn.text = "CERRAR" if is_es else "CLOSE"
	_update_music_switch_visual()
	_update_home_high_score_label()

func _update_home_high_score_label() -> void:
	if home_high_score_label:
		var is_es: bool = TranslationServer.get_locale().begins_with("es")
		var best: int = int(high_scores.get("astro_burst", 0))
		home_high_score_label.text = ("RÉCORD: %06d" if is_es else "HIGH SCORE: %06d") % best

func _on_settings_reset_score_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	high_scores["astro_burst"] = 0
	if SaveManager.has_method("reset_high_scores"):
		SaveManager.reset_high_scores()
	elif SaveManager.has_method("set_high_score"):
		SaveManager.set_high_score("astro_burst", 0)
	_update_cartridge_display(false)
	_update_home_high_score_label()
	var is_es: bool = TranslationServer.get_locale().begins_with("es")
	reset_score_btn.text = "¡PUNTAJE REINICIADO!" if is_es else "HIGH SCORE RESET!"

func _update_settings_ui() -> void:
	var is_es: bool = TranslationServer.get_locale().begins_with("es")
	var active: bool = not RetroAudio.is_sound_muted
	var m_pct: int = int(round(RetroAudio.music_volume * 100.0))
	var s_pct: int = int(round(RetroAudio.sfx_volume * 100.0))
	if sound_check:
		sound_check.set_pressed_no_signal(active)
		sound_check.text = "SONIDO" if is_es else "SOUND"
	if music_vol_slider:
		music_vol_slider.set_value_no_signal(RetroAudio.music_volume)
	if music_vol_label:
		music_vol_label.text = ("%s: %d%%" % ["VOL. MÚSICA" if is_es else "MUSIC VOL", m_pct])
	if sfx_vol_slider:
		sfx_vol_slider.set_value_no_signal(RetroAudio.sfx_volume)
	if sfx_vol_label:
		sfx_vol_label.text = ("%s: %d%%" % ["VOL. SFX" if is_es else "SFX VOL", s_pct])
	if haptics_check:
		haptics_check.set_pressed_no_signal(Haptics.enabled)
		haptics_check.text = "VIBRACIÓN" if is_es else "VIBRATION"
	if crt_check:
		crt_check.set_pressed_no_signal(crt_enabled)
		crt_check.text = "MODO CRT" if is_es else "CRT MODE"
	if is_es:
		lang_toggle_btn.text = "IDIOMA: ESPAÑOL"
		reset_score_btn.text = "RESETEAR PUNTAJE"
	else:
		lang_toggle_btn.text = "LANGUAGE: ENGLISH"
		reset_score_btn.text = "RESET HIGH SCORE"

func _on_play_pressed() -> void:
	if is_transitioning or active_minigame != null:
		return
	is_transitioning = true
	play_button.disabled = true
	Haptics.pulse_heavy()
	RetroAudio.play_insert_jingle()

	var tween: Tween = create_tween()
	tween.tween_property(monitor_frame, "modulate:a", 0.15, 0.18)
	await tween.finished

	_launch_selected_minigame()

func _launch_selected_minigame() -> void:
	var cart: Dictionary = CARTRIDGES[current_index]
	var scene_res: PackedScene = load(cart["scene_path"]) as PackedScene
	if scene_res == null:
		push_error("No se pudo cargar el minijuego: " + cart["scene_path"])
		_restore_launcher()
		return

	active_minigame = scene_res.instantiate() as MinigameBase
	if active_minigame == null:
		push_error("La escena no hereda de MinigameBase: " + cart["scene_path"])
		_restore_launcher()
		return

	active_minigame.minigame_completed.connect(_on_minigame_completed)
	active_minigame.exit_requested.connect(_on_minigame_exit_requested)
	minigame_container.add_child(active_minigame)

	launcher_ui.visible = false
	is_transitioning = false
	RetroAudio.play_cartridge_music(cart["music_path"])
	active_minigame.start_minigame()

func _on_minigame_completed(_won: bool, final_score: int) -> void:
	_record_score(final_score)
	_exit_active_minigame()

func _on_minigame_exit_requested() -> void:
	if active_minigame:
		_record_score(active_minigame.current_score)
	_exit_active_minigame()

func _record_score(score: int) -> void:
	var cart_id: String = CARTRIDGES[current_index]["id"]
	SaveManager.update_high_score(cart_id, score)
	high_scores[cart_id] = SaveManager.get_high_score(cart_id)

func _exit_active_minigame() -> void:
	RetroAudio.stop_cartridge_music()
	if active_minigame:
		active_minigame.queue_free()
		active_minigame = null
	_restore_launcher()

func _restore_launcher() -> void:
	launcher_ui.visible = true
	play_button.disabled = false
	monitor_frame.modulate.a = 1.0
	_update_cartridge_display(false)
	_update_home_high_score_label()
	is_transitioning = false
