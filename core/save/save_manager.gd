extends Node

## Gestor de guardado persistente usando ConfigFile en user://save_data.cfg.
## Compatible con Desktop, Móvil y Web (IndexedDB).

const SAVE_PATH: String = "user://save_data.cfg"

var high_scores: Dictionary = {
	"astro_burst": 0,
	"neon_rebound": 0,
	"gravi_runner": 0
}
var crt_enabled: bool = true
var music_muted: bool = false
var sound_muted: bool = false
var language: String = ""

func _ready() -> void:
	load_data()

func load_data() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	var err: Error = cfg.load(SAVE_PATH)
	if err != OK:
		return

	for key in high_scores.keys():
		high_scores[key] = int(cfg.get_value("high_scores", key, 0))

	crt_enabled = bool(cfg.get_value("settings", "crt_enabled", true))
	music_muted = bool(cfg.get_value("settings", "music_muted", false))
	sound_muted = bool(cfg.get_value("settings", "sound_muted", false))
	language = String(cfg.get_value("settings", "language", ""))

func save_data() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	for key in high_scores.keys():
		cfg.set_value("high_scores", key, int(high_scores[key]))

	cfg.set_value("settings", "crt_enabled", crt_enabled)
	cfg.set_value("settings", "music_muted", music_muted)
	cfg.set_value("settings", "sound_muted", sound_muted)
	cfg.set_value("settings", "language", language)
	cfg.save(SAVE_PATH)

func get_high_score(cart_id: String) -> int:
	return int(high_scores.get(cart_id, 0))

func update_high_score(cart_id: String, score: int) -> bool:
	var current: int = get_high_score(cart_id)
	if score > current:
		high_scores[cart_id] = score
		save_data()
		return true
	return false

func reset_high_scores() -> void:
	for key in high_scores.keys():
		high_scores[key] = 0
	save_data()

func set_crt_enabled(enabled: bool) -> void:
	crt_enabled = enabled
	save_data()

func set_music_muted(muted: bool) -> void:
	music_muted = muted
	save_data()

func set_sound_muted(muted: bool) -> void:
	sound_muted = muted
	save_data()

func set_language(lang: String) -> void:
	language = lang
	save_data()
