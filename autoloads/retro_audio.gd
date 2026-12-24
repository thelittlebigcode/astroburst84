extends Node

## Gestor de audio retro.
## Sin música genérica de fondo: cada cartucho reproduce su propia pista MP3
## desde res://assets/music/, además de SFX 8-bit procedurales en memoria.

const MIX_RATE: int = 22050
const SFX_POOL_SIZE: int = 12
const SFX_DIR: String = "res://assets/sfx/"

var music_player: AudioStreamPlayer
var hyper_player: AudioStreamPlayer
var sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_pool_idx: int = 0
var ui_player: AudioStreamPlayer

var sfx_static_wav: AudioStreamWAV
var sfx_click_wav: AudioStreamWAV
var sfx_insert_wav: AudioStreamWAV
var sfx_laser_wav: AudioStreamWAV
var sfx_graze_wav: AudioStreamWAV
var sfx_explosion_wav: AudioStreamWAV
var sfx_hit_wav: AudioStreamWAV
var sfx_hyper_wav: AudioStreamWAV
var sfx_gameover_wav: AudioStreamWAV
var sfx_powerup_wav: AudioStreamWAV
var sfx_warning_wav: AudioStreamWAV

var _sfx: Dictionary = {}
var _last_ms: Dictionary = {}
var _hyper_ready: bool = false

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

	_build_all_sfx()
	_load_sfx_files()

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

func _play_sfx(wav: AudioStreamWAV, volume_db: float = 0.0, vary_pitch: bool = true) -> void:
	if wav == null or sfx_pool.is_empty():
		return
	var p: AudioStreamPlayer = sfx_pool[_sfx_pool_idx]
	_sfx_pool_idx = (_sfx_pool_idx + 1) % sfx_pool.size()
	p.stream = wav
	p.volume_db = volume_db
	p.pitch_scale = randf_range(0.94, 1.07) if vary_pitch else 1.0
	p.play()

## Carga los WAV de assets/sfx; si falta alguno de interfaz, queda el sonido procedural.
func _load_sfx_files() -> void:
	for n in ["shot_ship1", "shot_ship2", "shot_ship3", "hyper_ship1", "hyper_ship2", "hyper_ship3", "hyper_ready",
			"enemy_shot", "enemy_beam", "boss_shot", "boss_charge", "boss_beam", "boss_warning",
			"explosion_small", "explosion_big", "explosion_boss", "explosion_player", "hit", "graze", "bomb",
			"powerup", "weapon_up", "heal", "shield", "freeze", "ui_click", "pause", "insert_coin", "victory",
			"gameover", "tv_static"]:
		var path: String = SFX_DIR + n + ".wav"
		if ResourceLoader.exists(path):
			_sfx[n] = load(path)
	sfx_click_wav = _sfx.get("ui_click", sfx_click_wav)
	sfx_insert_wav = _sfx.get("insert_coin", sfx_insert_wav)

## min_gap_ms evita que un mismo efecto se amontone.
func play(sfx_name: String, volume_db: float = 0.0, vary_pitch: bool = true, min_gap_ms: int = 0) -> void:
	if not _sfx.has(sfx_name):
		return
	var now: int = Time.get_ticks_msec()
	if min_gap_ms > 0 and now - int(_last_ms.get(sfx_name, -100000)) < min_gap_ms:
		return
	_last_ms[sfx_name] = now
	_play_sfx(_sfx[sfx_name], volume_db, vary_pitch)

func play_tv_static() -> void:
	play("tv_static", -8.0)

func play_ui_click() -> void:
	if sfx_click_wav:
		ui_player.stream = sfx_click_wav
		ui_player.play()

func play_insert_jingle() -> void:
	if sfx_insert_wav:
		ui_player.stream = sfx_insert_wav
		ui_player.play()

func play_shot(ship_id: int) -> void:
	play("shot_ship%d" % clampi(ship_id, 1, 3), -12.0, true, 70)

func play_enemy_shot() -> void:
	play("enemy_shot", -13.0, true, 120)

func play_boss_shot() -> void:
	play("boss_shot", -8.0, true, 120)

func play_laser() -> void:
	play("enemy_beam", -8.0, true, 150)

func play_boss_charge() -> void:
	play("boss_charge", -6.0, false, 300)

func play_boss_beam() -> void:
	play("boss_beam", -3.0, false, 300)

func play_graze() -> void:
	play("graze", -9.0, true, 40)

func play_explosion(kind: String = "small") -> void:
	play("explosion_" + kind, -5.0 if kind == "small" else -1.0, true, 45)

func play_hit() -> void:
	play("hit", -2.0)

func play_hyper_beam(ship_id: int = 1) -> void:
	var key: String = "hyper_ship%d" % clampi(ship_id, 1, 3)
	if _sfx.has(key):
		hyper_player.stream = _sfx[key]
		hyper_player.volume_db = -4.0
		hyper_player.play()

## Suena una sola vez al llenarse la energía.
func set_hyper_ready(ready_now: bool) -> void:
	if ready_now and not _hyper_ready:
		play("hyper_ready", -4.0, false)
	_hyper_ready = ready_now

func play_gameover() -> void:
	play("gameover", -2.0, false)

func play_powerup(kind: String = "powerup") -> void:
	play(kind, -3.0, false)

func play_boss_warning() -> void:
	play("boss_warning", -5.0, false, 500)

func _build_all_sfx() -> void:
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

	# 2. Clic retro 8-bit (0.06s)
	var c2: int = int(MIX_RATE * 0.06)
	var d2: PackedByteArray = PackedByteArray()
	d2.resize(c2 * 2)
	for i in range(c2):
		var t: float = float(i) / float(MIX_RATE)
		var freq: float = lerpf(880.0, 440.0, t / 0.06)
		var sq: float = 1.0 if fmod(t * freq, 1.0) < 0.5 else -1.0
		var v: float = sq * (1.0 - t / 0.06) * 0.35
		d2.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_click_wav = _make_wav(d2)

	# 3. Fanfarria de inserción de cartucho
	var notes: Array[float] = [523.25, 659.25, 783.99, 1046.50]
	var note_dur: float = 0.075
	var c3: int = int(MIX_RATE * note_dur * float(notes.size()))
	var d3: PackedByteArray = PackedByteArray()
	d3.resize(c3 * 2)
	for i in range(c3):
		var t: float = float(i) / float(MIX_RATE)
		var idx: int = mini(int(t / note_dur), notes.size() - 1)
		var local_t: float = t - float(idx) * note_dur
		var sq: float = 1.0 if fmod(t * notes[idx], 1.0) < 0.25 else -1.0
		var v: float = sq * (1.0 - (local_t / note_dur) * 0.4) * 0.4
		d3.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_insert_wav = _make_wav(d3)

	# 4. Láser arcade (0.08s)
	var c4: int = int(MIX_RATE * 0.08)
	var d4: PackedByteArray = PackedByteArray()
	d4.resize(c4 * 2)
	for i in range(c4):
		var t: float = float(i) / float(MIX_RATE)
		var freq: float = lerpf(1100.0, 240.0, t / 0.08)
		var sq: float = 1.0 if fmod(t * freq, 1.0) < 0.3 else -1.0
		var v: float = sq * (1.0 - t / 0.08) * 0.28
		d4.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_laser_wav = _make_wav(d4)

	# 5. Bullet Graze (0.05s)
	var c5: int = int(MIX_RATE * 0.05)
	var d5: PackedByteArray = PackedByteArray()
	d5.resize(c5 * 2)
	for i in range(c5):
		var t: float = float(i) / float(MIX_RATE)
		var freq: float = lerpf(1400.0, 2200.0, t / 0.05)
		var sq: float = 1.0 if fmod(t * freq, 1.0) < 0.5 else -1.0
		var v: float = sq * (1.0 - t / 0.05) * 0.25
		d5.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_graze_wav = _make_wav(d5)

	# 6. Explosión 8-bit (0.28s)
	var c6: int = int(MIX_RATE * 0.28)
	var d6: PackedByteArray = PackedByteArray()
	d6.resize(c6 * 2)
	for i in range(c6):
		var t: float = float(i) / float(MIX_RATE)
		var env: float = pow(1.0 - t / 0.28, 2.2)
		var noise: float = rng.randf_range(-1.0, 1.0) * 0.55
		var sub: float = sin(TAU * lerpf(140.0, 40.0, t / 0.28) * t) * 0.45
		var v: float = (noise + sub) * env
		d6.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_explosion_wav = _make_wav(d6)

	# 7. Daño al jugador (0.22s)
	var c7: int = int(MIX_RATE * 0.22)
	var d7: PackedByteArray = PackedByteArray()
	d7.resize(c7 * 2)
	for i in range(c7):
		var t: float = float(i) / float(MIX_RATE)
		var freq: float = lerpf(280.0, 75.0, t / 0.22)
		var sq: float = 1.0 if fmod(t * freq, 1.0) < 0.5 else -1.0
		var v: float = (sq * 0.5 + rng.randf_range(-0.3, 0.3)) * (1.0 - t / 0.22)
		d7.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_hit_wav = _make_wav(d7)

	# 8. Hyper Beam sostenido (4.0s de rayo de plasma)
	var c8: int = int(MIX_RATE * 4.0)
	var d8: PackedByteArray = PackedByteArray()
	d8.resize(c8 * 2)
	for i in range(c8):
		var t: float = float(i) / float(MIX_RATE)
		var sweep: float = lerpf(280.0, 960.0, minf(1.0, t / 0.25)) + sin(TAU * 14.0 * t) * 85.0
		var sq: float = 1.0 if fmod(t * sweep, 1.0) < 0.3 else -1.0
		var sub: float = sin(TAU * 110.0 * t) * 0.35
		var env: float = 1.0 if t < 3.6 else clampf((4.0 - t) / 0.4, 0.0, 1.0)
		var v: float = (sq * 0.38 + sub + rng.randf_range(-0.12, 0.12)) * env
		d8.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_hyper_wav = _make_wav(d8)

	# 9. Game Over
	var go_notes: Array[float] = [392.0, 349.23, 311.13, 261.63]
	var go_dur: float = 0.14
	var c9: int = int(MIX_RATE * go_dur * float(go_notes.size()))
	var d9: PackedByteArray = PackedByteArray()
	d9.resize(c9 * 2)
	for i in range(c9):
		var t: float = float(i) / float(MIX_RATE)
		var idx: int = mini(int(t / go_dur), go_notes.size() - 1)
		var local_t: float = t - float(idx) * go_dur
		var sq: float = 1.0 if fmod(t * go_notes[idx], 1.0) < 0.5 else -1.0
		var v: float = sq * (1.0 - (local_t / go_dur) * 0.35) * 0.38
		d9.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_gameover_wav = _make_wav(d9)

	# 10. Power-Up (arpegio ascendente brillante)
	var pu_notes: Array[float] = [523.25, 659.25, 783.99, 1046.50, 1318.51]
	var pu_dur: float = 0.045
	var c10: int = int(MIX_RATE * pu_dur * float(pu_notes.size()))
	var d10: PackedByteArray = PackedByteArray()
	d10.resize(c10 * 2)
	for i in range(c10):
		var t: float = float(i) / float(MIX_RATE)
		var idx: int = mini(int(t / pu_dur), pu_notes.size() - 1)
		var sq: float = 1.0 if fmod(t * pu_notes[idx], 1.0) < 0.25 else -1.0
		var v: float = sq * 0.35
		d10.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_powerup_wav = _make_wav(d10)

	# 11. Alerta de Jefe (sirena de peligro de 1.8s)
	var c11: int = int(MIX_RATE * 1.8)
	var d11: PackedByteArray = PackedByteArray()
	d11.resize(c11 * 2)
	for i in range(c11):
		var t: float = float(i) / float(MIX_RATE)
		var cycle: float = fmod(t, 0.45) / 0.45
		var freq: float = lerpf(340.0, 780.0, cycle) if cycle < 0.5 else lerpf(780.0, 340.0, (cycle - 0.5) * 2.0)
		var sq: float = 1.0 if fmod(t * freq, 1.0) < 0.5 else -1.0
		var v: float = sq * 0.34 * (1.0 - (t / 1.8) * 0.15)
		d11.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	sfx_warning_wav = _make_wav(d11)

func _make_wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav
