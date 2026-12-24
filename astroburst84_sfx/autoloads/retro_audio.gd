extends Node

## Gestor de audio retro.
## Sin música genérica de fondo: cada cartucho reproduce su propia pista MP3
## desde res://assets/music/, y los SFX son WAV en res://assets/sfx/
## (se regeneran con tools/generate_sfx.py). La mezcla ya va en cada archivo.

const MIX_RATE: int = 22050
const SFX_DIR: String = "res://assets/sfx/"
const SFX_POOL_SIZE: int = 8
const SFX_NAMES: Array[String] = [
	"bomb",
	"boss_beam",
	"boss_charge",
	"boss_shot",
	"boss_warning",
	"continue_accept",
	"continue_tick",
	"continue_tick_urgent",
	"enemy_beam",
	"enemy_shot",
	"explosion_big",
	"explosion_boss",
	"explosion_player",
	"explosion_small",
	"freeze",
	"gameover",
	"graze",
	"heal",
	"hit",
	"hyper_ready",
	"hyper_ship1",
	"hyper_ship2",
	"hyper_ship2_loop",
	"hyper_ship3",
	"insert_coin",
	"meteor_hit",
	"pause",
	"player_damage",
	"powerup",
	"shield",
	"shot_ship1",
	"shot_ship2",
	"shot_ship3",
	"ui_click",
	"victory",
	"weapon_up",
]
## Separación mínima (ms) para sonidos que pueden dispararse en ráfaga.
const MIN_GAP_MS: Dictionary = {
	"hit": 45, "explosion_small": 55, "explosion_big": 80, "enemy_shot": 90,
	"enemy_beam": 120, "graze": 50, "boss_charge": 200,
}

var music_player: AudioStreamPlayer
var hyper_player: AudioStreamPlayer
var sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_pool_idx: int = 0
var ui_player: AudioStreamPlayer

var shot_player: AudioStreamPlayer
var boss_player: AudioStreamPlayer

var sfx_static_wav: AudioStreamWAV
var _sfx: Dictionary = {}
var _last_played_ms: Dictionary = {}

var is_music_muted: bool = false
var _current_music_path: String = ""
var _pending_music_path: String = ""
var _web_audio_unlocked: bool = false

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = &"Music" if AudioServer.get_bus_index(&"Music") >= 0 else &"Master"
	add_child(music_player)

	var sfx_bus: StringName = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
	for i in range(SFX_POOL_SIZE):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = sfx_bus
		add_child(p)
		sfx_pool.append(p)

	ui_player = AudioStreamPlayer.new()
	ui_player.bus = &"UI" if AudioServer.get_bus_index(&"UI") >= 0 else &"Master"
	add_child(ui_player)

	hyper_player = AudioStreamPlayer.new()
	hyper_player.bus = sfx_bus
	add_child(hyper_player)

	# Canales propios: los disparos continuos no cortan explosiones ni avisos.
	shot_player = AudioStreamPlayer.new()
	shot_player.bus = sfx_bus
	shot_player.max_polyphony = 3
	add_child(shot_player)

	boss_player = AudioStreamPlayer.new()
	boss_player.bus = sfx_bus
	add_child(boss_player)

	_load_sfx()
	_build_static_sfx()

func _input(event: InputEvent) -> void:
	if not _web_audio_unlocked and (event is InputEventMouseButton or event is InputEventKey or event is InputEventScreenTouch):
		_web_audio_unlocked = true
		if not _pending_music_path.is_empty() and not is_music_muted:
			var path: String = _pending_music_path
			_pending_music_path = ""
			play_cartridge_music(path, true)

func play_cartridge_music(music_path: String, force_restart: bool = false) -> void:
	if music_path.is_empty():
		stop_cartridge_music()
		return
	if not force_restart and _current_music_path == music_path and music_player.playing:
		return

	var stream: AudioStream = load(music_path) as AudioStream
	if stream == null:
		push_warning("No se pudo cargar la música del cartucho: " + music_path)
		return

	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true

	_current_music_path = music_path
	_pending_music_path = music_path
	music_player.stream = stream
	if not is_music_muted:
		music_player.play()

func stop_cartridge_music() -> void:
	stop_hyper()
	stop_boss_beam()
	_current_music_path = ""
	_pending_music_path = ""
	if music_player.playing:
		music_player.stop()
	music_player.stream = null

func set_music_muted(muted: bool) -> void:
	is_music_muted = muted
	var bus_idx: int = AudioServer.get_bus_index(&"Music")
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, is_music_muted)
	if is_music_muted and music_player.playing:
		music_player.stop()
	elif not is_music_muted and not _current_music_path.is_empty() and not music_player.playing:
		music_player.play()

func toggle_music_mute() -> bool:
	set_music_muted(not is_music_muted)
	return is_music_muted

func set_music_ducking(ducked: bool) -> void:
	music_player.volume_db = linear_to_db(0.5) if ducked else 0.0
	hyper_player.stream_paused = ducked
	boss_player.stream_paused = ducked

func _load_sfx() -> void:
	for sfx_name in SFX_NAMES:
		var path: String = SFX_DIR + sfx_name + ".wav"
		if not ResourceLoader.exists(path):
			push_warning("Falta el efecto de sonido: " + path)
			continue
		var wav: AudioStreamWAV = load(path) as AudioStreamWAV
		if sfx_name == "hyper_ship2_loop":
			wav = wav.duplicate() as AudioStreamWAV
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin = 0
			wav.loop_end = int(round(wav.get_length() * wav.mix_rate))
		_sfx[sfx_name] = wav

func _play_sfx(wav: AudioStreamWAV, volume_db: float = 0.0, vary_pitch: bool = true) -> void:
	if wav == null or sfx_pool.is_empty():
		return
	var p: AudioStreamPlayer = sfx_pool[_sfx_pool_idx]
	_sfx_pool_idx = (_sfx_pool_idx + 1) % sfx_pool.size()
	p.stream = wav
	p.volume_db = volume_db
	p.pitch_scale = randf_range(0.94, 1.07) if vary_pitch else 1.0
	p.play()

## Reproduce un efecto por nombre de archivo (sin ".wav").
func play(sfx_name: String, vary_pitch: bool = false) -> void:
	var gap: int = MIN_GAP_MS.get(sfx_name, 0)
	if gap > 0:
		var now: int = Time.get_ticks_msec()
		if now - int(_last_played_ms.get(sfx_name, -100000)) < gap:
			return
		_last_played_ms[sfx_name] = now
	_play_sfx(_sfx.get(sfx_name) as AudioStreamWAV, 0.0, vary_pitch)

func _play_on(player: AudioStreamPlayer, sfx_name: String, pitch: float = 1.0) -> void:
	var wav: AudioStreamWAV = _sfx.get(sfx_name) as AudioStreamWAV
	if wav == null:
		return
	player.stream = wav
	player.pitch_scale = pitch
	player.play()

func play_tv_static() -> void:
	_play_sfx(sfx_static_wav)

func play_ui_click() -> void:
	_play_on(ui_player, "ui_click")

func play_insert_jingle() -> void:
	_play_on(ui_player, "insert_coin")

func play_shot(ship_id: int) -> void:
	_play_on(shot_player, "shot_ship%d" % clampi(ship_id, 1, 3), randf_range(0.97, 1.03))

func play_graze() -> void:
	play("graze", true)

func play_explosion() -> void:
	play("explosion_small", true)

func play_hit() -> void:
	play("hit", true)

## La nave 2 usa un bucle que se corta con stop_hyper() al acabar el ataque.
func play_hyper_beam(ship_id: int = 1) -> void:
	var id: int = clampi(ship_id, 1, 3)
	_play_on(hyper_player, "hyper_ship2_loop" if id == 2 else "hyper_ship%d" % id)

func stop_hyper() -> void:
	if hyper_player:
		hyper_player.stop()

func play_boss_beam() -> void:
	_play_on(boss_player, "boss_beam")

func stop_boss_beam() -> void:
	if boss_player:
		boss_player.stop()

func play_gameover() -> void:
	play("gameover")

func play_powerup() -> void:
	play("powerup")

func play_boss_warning() -> void:
	play("boss_warning")

func _build_static_sfx() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1984

	# 1. Estática de TV (0.42s)
	var c1: int = int(MIX_RATE * 0.42)
	var d1: PackedByteArray = PackedByteArray()
	d1.resize(c1 * 2)
	for i in range(c1):
		var t: float = float(i) / float(MIX_RATE)
		var env: float = 1.0 - (t / 0.42) * 0.25
		var v: float = (rng.randf_range(-1.0, 1.0) * 0.35 + sin(TAU * 60.0 * t) * 0.12) * env
		d1.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_static_wav = _make_wav(d1)

func _make_wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav
