extends Node

## Gestor de audio retro.
## Sin música genérica de fondo: cada cartucho reproduce su propia pista MP3
## desde res://assets/music/, además de SFX 8-bit procedurales en memoria.

const MIX_RATE: int = 22050
const SFX_POOL_SIZE: int = 8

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
var _sfx_clock_fire_wav: AudioStreamWAV
var _sfx_clock_bounce_wav: AudioStreamWAV

var is_music_muted: bool = false
var is_sound_muted: bool = false
var music_volume: float = 1.0
var sfx_volume: float = 1.0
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

	# Los SFX se cargarán desde res://assets/sfx/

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
	music_player.volume_db = linear_to_db(0.5)
	if not is_music_muted and not is_sound_muted:
		music_player.play()

func stop_cartridge_music() -> void:
	_current_music_path = ""
	_pending_music_path = ""
	if music_player.playing:
		music_player.stop()
	music_player.stream = null

func set_music_muted(muted: bool) -> void:
	is_music_muted = muted
	var effective_mute: bool = is_music_muted or is_sound_muted
	var bus_idx: int = AudioServer.get_bus_index(&"Music")
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, effective_mute)
	if effective_mute and music_player.playing:
		music_player.stop()
	elif not effective_mute and not _current_music_path.is_empty() and not music_player.playing:
		music_player.play()

func toggle_music_mute() -> bool:
	set_music_muted(not is_music_muted)
	return is_music_muted

func set_sound_muted(muted: bool) -> void:
	is_sound_muted = muted
	for bus_name in [&"SFX", &"UI"]:
		var bus_idx: int = AudioServer.get_bus_index(bus_name)
		if bus_idx >= 0:
			AudioServer.set_bus_mute(bus_idx, is_sound_muted)
	if is_sound_muted:
		if hyper_player and hyper_player.playing:
			hyper_player.stop()
		if ui_player and ui_player.playing:
			ui_player.stop()
		for p in sfx_pool:
			if p.playing:
				p.stop()
	set_music_muted(is_music_muted)

func toggle_sound_mute() -> bool:
	set_sound_muted(not is_sound_muted)
	return is_sound_muted

func set_music_ducking(ducked: bool) -> void:
	music_player.volume_db = linear_to_db(0.25) if ducked else linear_to_db(0.5)

func set_music_volume(vol: float) -> void:
	music_volume = clampf(vol, 0.0, 1.0)
	var bus_idx: int = AudioServer.get_bus_index(&"Music")
	if bus_idx >= 0:
		AudioServer.set_bus_volume_db(bus_idx, -80.0 if music_volume <= 0.01 else (-4.0 + linear_to_db(music_volume)))

func set_sfx_volume(vol: float) -> void:
	sfx_volume = clampf(vol, 0.0, 1.0)
	var db: float = -80.0 if sfx_volume <= 0.01 else (-2.0 + linear_to_db(sfx_volume))
	for bus_name in [&"SFX", &"UI"]:
		var bus_idx: int = AudioServer.get_bus_index(bus_name)
		if bus_idx >= 0:
			AudioServer.set_bus_volume_db(bus_idx, db)

var _sfx_streams: Dictionary = {}

func _get_sfx_stream(sfx_name: String) -> AudioStream:
	if _sfx_streams.has(sfx_name):
		return _sfx_streams[sfx_name] as AudioStream
	var path: String = "res://assets/sfx/%s.wav" % sfx_name
	if ResourceLoader.exists(path):
		var st: AudioStream = load(path) as AudioStream
		if st:
			_sfx_streams[sfx_name] = st
			return st
	return null

func play_sfx_by_name(sfx_name: String, volume_db: float = 0.0, vary_pitch: bool = true) -> void:
	if is_sound_muted:
		return
	var st: AudioStream = _get_sfx_stream(sfx_name)
	if st == null or sfx_pool.is_empty():
		return
	var p: AudioStreamPlayer = sfx_pool[_sfx_pool_idx]
	for _k in range(sfx_pool.size()):
		var cand: AudioStreamPlayer = sfx_pool[_sfx_pool_idx]
		_sfx_pool_idx = (_sfx_pool_idx + 1) % sfx_pool.size()
		if not cand.playing:
			p = cand
			break
	p.stream = st
	p.volume_db = volume_db
	p.pitch_scale = randf_range(0.95, 1.06) if vary_pitch else 1.0
	p.play()

func _play_sfx(wav: AudioStreamWAV, volume_db: float = 0.0, vary_pitch: bool = true) -> void:
	if is_sound_muted or wav == null or sfx_pool.is_empty():
		return
	var p: AudioStreamPlayer = sfx_pool[_sfx_pool_idx]
	for _k in range(sfx_pool.size()):
		var cand: AudioStreamPlayer = sfx_pool[_sfx_pool_idx]
		_sfx_pool_idx = (_sfx_pool_idx + 1) % sfx_pool.size()
		if not cand.playing:
			p = cand
			break
	p.stream = wav
	p.volume_db = volume_db
	p.pitch_scale = randf_range(0.94, 1.07) if vary_pitch else 1.0
	p.play()

func play_tv_static() -> void:
	if is_sound_muted:
		return
	if sfx_static_wav == null:
		_build_all_sfx()
	_play_sfx(sfx_static_wav, -8.0, false)

func play_ui_click() -> void:
	if is_sound_muted:
		return
	var st: AudioStream = _get_sfx_stream("ui_click")
	if st:
		ui_player.stream = st
		ui_player.volume_db = -4.0
		ui_player.play()

func play_pause() -> void:
	play_sfx_by_name("pause", -4.0, false)

func play_insert_jingle() -> void:
	if is_sound_muted:
		return
	var st: AudioStream = _get_sfx_stream("insert_coin")
	if st:
		ui_player.stream = st
		ui_player.volume_db = -3.0
		ui_player.play()

func play_continue_tick() -> void:
	play_sfx_by_name("continue_tick", -4.0, false)

func play_continue_accept() -> void:
	play_sfx_by_name("continue_accept", -3.0, false)

func play_shot(ship_id: int = 1) -> void:
	play_sfx_by_name("shot_ship%d" % clampi(ship_id, 1, 3), -6.0, true)

func play_hyper_ready() -> void:
	play_sfx_by_name("hyper_ready", -3.0, false)

func play_enemy_shot() -> void:
	play_sfx_by_name("enemy_shot", -16.0, true)

func play_laser() -> void:
	play_sfx_by_name("enemy_beam", -1.0, true)

func play_fortress_laser() -> void:
	play_sfx_by_name("fortress-laser", -7.0, false)

func play_meteor_hit() -> void:
	play_sfx_by_name("meteor_hit", -5.0, true)

func play_boss_charge() -> void:
	play_sfx_by_name("boss_charge", -4.0, false)

func play_boss_shot() -> void:
	play_sfx_by_name("boss_shot", -5.0, true)

func play_boss_beam() -> void:
	if is_sound_muted:
		return
	var p: String = "res://assets/sfx/laser.mp3"
	if ResourceLoader.exists(p):
		var st: AudioStream = load(p) as AudioStream
		if st:
			if st is AudioStreamMP3:
				(st as AudioStreamMP3).loop = false
			hyper_player.stream = st
			hyper_player.volume_db = 0.0
			hyper_player.play()
			return
	play_sfx_by_name("boss_beam", -1.0, false)

func play_graze() -> void:
	play_sfx_by_name("graze", -6.0, true)

func play_explosion() -> void:
	play_sfx_by_name("explosion_small", -3.0, true)

func play_explosion_big() -> void:
	play_sfx_by_name("explosion_big", -2.0, true)

func play_explosion_boss() -> void:
	play_sfx_by_name("explosion_boss", -1.0, false)

func play_explosion_player() -> void:
	play_sfx_by_name("explosion_player", -2.0, false)

func play_hit() -> void:
	play_sfx_by_name("hit", -4.0, true)

func play_hyper_beam(ship_id: int = 1) -> void:
	if is_sound_muted:
		return
	var id: int = clampi(ship_id, 1, 3)
	for base_dir in ["res://assets/sfx/", "res://assets/music/"]:
		var p: String = "%shyper_ship_%d.mp3" % [base_dir, id]
		if ResourceLoader.exists(p):
			var st: AudioStream = load(p) as AudioStream
			if st:
				if st is AudioStreamMP3:
					(st as AudioStreamMP3).loop = false
				hyper_player.stream = st
				hyper_player.volume_db = -2.0
				hyper_player.play()
				return
	var ship_path: String = "res://assets/music/hyper_ship_%d.mp3" % clampi(ship_id, 1, 3)
	if ResourceLoader.exists(ship_path):
		var ship_stream: AudioStream = load(ship_path) as AudioStream
		if ship_stream:
			if ship_stream is AudioStreamMP3:
				(ship_stream as AudioStreamMP3).loop = false
			hyper_player.stream = ship_stream
			hyper_player.volume_db = 0.0
			hyper_player.play()
			return
	for p_path in ["res://assets/music/laser.mp3", "res://assets/music/laser.ogg", "res://assets/music/laser.wav"]:
		if ResourceLoader.exists(p_path):
			var stream: AudioStream = load(p_path) as AudioStream
			if stream:
				if stream is AudioStreamMP3:
					(stream as AudioStreamMP3).loop = false
				hyper_player.stream = stream
				hyper_player.volume_db = 0.0
				hyper_player.play()
				return
	_play_sfx(sfx_hyper_wav, -2.0)

func play_gameover() -> void:
	play_sfx_by_name("gameover", -2.0, false)

func play_powerup() -> void:
	play_sfx_by_name("powerup", -2.0, false)

func play_weapon_up() -> void:
	play_sfx_by_name("weapon_up", -2.0, false)

func play_heal() -> void:
	play_sfx_by_name("heal", -2.0, false)

func play_shield() -> void:
	play_sfx_by_name("shield", -2.0, false)

func play_freeze() -> void:
	play_sfx_by_name("freeze", -2.0, false)

func play_bomb() -> void:
	play_sfx_by_name("bomb", -2.0, false)

func play_victory() -> void:
	play_sfx_by_name("victory", -2.0, false)

func play_boss_warning() -> void:
	play_sfx_by_name("boss_warning", -4.0, false)

func _play_pool_stream(st: AudioStream, volume_db: float, min_pitch: float, max_pitch: float) -> void:
	if is_sound_muted or st == null or sfx_pool.is_empty():
		return
	var p: AudioStreamPlayer = sfx_pool[_sfx_pool_idx]
	for _k in range(sfx_pool.size()):
		var cand: AudioStreamPlayer = sfx_pool[_sfx_pool_idx]
		_sfx_pool_idx = (_sfx_pool_idx + 1) % sfx_pool.size()
		if not cand.playing:
			p = cand
			break
	p.stream = st
	p.volume_db = volume_db
	p.pitch_scale = randf_range(min_pitch, max_pitch) if max_pitch > min_pitch else min_pitch
	p.play()

func play_clock_laser_fire() -> void:
	var st: AudioStream = _get_sfx_stream("clock_laser_fire")
	if st == null:
		if _sfx_clock_fire_wav == null:
			_sfx_clock_fire_wav = _build_clock_laser_fire_wav()
		st = _sfx_clock_fire_wav
	_play_pool_stream(st, -2.5, 0.98, 1.03)

func play_clock_laser_bounce() -> void:
	var st: AudioStream = _get_sfx_stream("clock_laser_bounce")
	if st == null:
		if _sfx_clock_bounce_wav == null:
			_sfx_clock_bounce_wav = _build_clock_laser_bounce_wav()
		st = _sfx_clock_bounce_wav
	_play_pool_stream(st, -6.5, 0.92, 1.14)

func _build_clock_laser_fire_wav() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1984
	var dur: float = 0.32
	var count: int = int(MIX_RATE * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var ph1: float = 0.0
	var ph2: float = 0.0
	var ph_sub: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var u: float = t / dur
		var f1: float = 1480.0 * pow(210.0 / 1480.0, pow(u, 0.72)) + sin(TAU * 34.0 * t) * 45.0 * (1.0 - u)
		var f2: float = 740.0 * pow(150.0 / 740.0, pow(u, 0.8))
		var f_sub: float = 155.0 * pow(48.0 / 155.0, pow(u, 0.6))
		ph1 += f1 / float(MIX_RATE)
		ph2 += f2 / float(MIX_RATE)
		ph_sub += f_sub / float(MIX_RATE)
		var pulse: float = 1.0 if fposmod(ph1, 1.0) < 0.25 else -1.0
		var fm: float = sin(TAU * ph2 + sin(TAU * ph1 * 0.5) * 1.4)
		var sub: float = sin(TAU * ph_sub)
		var noise: float = rng.randf_range(-1.0, 1.0) * exp(-t * 42.0) * 0.40
		var attack: float = minf(1.0, t / 0.004)
		var env: float = attack * pow(1.0 - u, 1.35)
		var v: float = (pulse * 0.34 + fm * 0.28 + sub * 0.26 + noise) * env
		data.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	return _make_wav(data)

func _build_clock_laser_bounce_wav() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var dur: float = 0.075
	var count: int = int(MIX_RATE * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var ph: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var u: float = t / dur
		var freq: float = 1650.0 * pow(340.0 / 1650.0, pow(u, 0.58))
		ph += freq / float(MIX_RATE)
		var frac: float = fposmod(ph, 1.0)
		var saw: float = 2.0 * frac - 1.0
		var pulse: float = 1.0 if frac < 0.22 else -1.0
		var noise: float = rng.randf_range(-1.0, 1.0) * exp(-t * 110.0) * 0.45
		var attack: float = minf(1.0, t / 0.0015)
		var env: float = attack * pow(1.0 - u, 1.6)
		var v: float = (saw * 0.32 + pulse * 0.28 + noise) * env
		data.encode_s16(i * 2, clampi(int(v * 32767.0), -32768, 32767))
	return _make_wav(data)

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
