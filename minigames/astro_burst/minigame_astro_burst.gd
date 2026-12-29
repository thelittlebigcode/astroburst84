extends MinigameBase

## ASTRO BURST '84 — Shmup vertical retro adaptable a pantalla completa móvil.
## Cámara cercana (1.22x), movimiento uniforme independiente de la velocidad del dedo,
## doble-tap para Hyper Beam (4s), pausa en cualquier momento y jefes impredecibles.

const PLAYER_HIT_RADIUS: float = 4.5
const PLAYER_GRAZE_RADIUS: float = 22.0
const PLAYER_MOVE_SPEED: float = 320.0
const HYPER_DURATION: float = 4.0

# Paleta estricta de 6 colores (Regla 60-30-10)
const COL_APRICOT := Color(1.0, 0.7216, 0.2980, 1.0)       # #FFB84C (Ámbar Dorado)
const COL_PISTACHIO := Color(0.4941, 0.8510, 0.3412, 1.0)  # #7ED957 (Verde Menta)
const COL_SKY := Color(0.3608, 0.8824, 0.9020, 1.0)        # #5CE1E6 (Cian Neón)
const COL_OCEAN := Color(0.1686, 0.0980, 0.2392, 1.0)      # #2B193D (Púrpura Profundo)
const COL_VANILLA := Color(1.0, 0.9608, 0.8392, 1.0)       # #FFF5D6 (Crema Marfil)
const COL_STRAWBERRY := Color(1.0, 0.3020, 0.4275, 1.0)    # #FF4D6D (Magenta Coral)

const MAX_HP: int = 100
const HEAL_AMOUNT: int = 35
const MAX_LEVELS: int = 11
const MAX_CONTINUES: int = 3

const MEDIO_REQ: int = 3

const GAME_MUSIC_PATH: String = "res://assets/music/game1_level1.mp3"

enum EnemyType { PAWN, KAMIKAZE, FORTRESS, SQUAD, DASHER, SNIPER }
enum PowerUpType { WEAPON, HEAL, ENERGY }
enum SpecialType { FREEZE, BOMB, SHIELD }

const LEVEL_NAMES: Array[String] = [
	"GALAXIA CENTRY",
	"NEBULOSA VORTEX",
	"ABISMO ESTELAR",
	"CINTURÓN KRONOS",
	"ESTRELLA CARMESÍ",
	"BASTIÓN DRAKOR",
	"CENIZAS DE TARON",
	"NIDO ENJAMBRE",
	"CÚMULO KRYSTHAL",
	"PORTAL ANDRÓMEDA",
	"ECLIPSE OMEGA"
]

const LEVEL_NAMES_EN: Array[String] = [
	"CENTRY GALAXY",
	"VORTEX NEBULA",
	"STAR ABYSS",
	"KRONOS BELT",
	"CRIMSON STAR",
	"DRAKOR BASTION",
	"TARON ASHES",
	"SWARM NEST",
	"KRYSTHAL CLUSTER",
	"ANDROMEDA GATE",
	"OMEGA ECLIPSE"
]

func _get_level_name(lvl: int) -> String:
	var idx: int = clampi(lvl - 1, 0, LEVEL_NAMES.size() - 1)
	return LEVEL_NAMES[idx] if _is_es() else LEVEL_NAMES_EN[idx]

const LEVEL_COLORS: Array[Color] = [
	Color("#7CFF00"), # 1 Zyrax
	Color("#FF4500"), # 2 Kragor
	Color("#00E5FF"), # 3 Crion
	Color("#FF8C00"), # 4 Vulkan
	Color("#0099FF"), # 5 Unit-09
	Color("#FF4D1A"), # 6 Drakor
	Color("#FF731A"), # 7 Taron
	Color("#8CFF1A"), # 8 Vylan
	Color("#FFD426"), # 9 Krysthal
	Color("#FF00CC"), # 10 Zoltar
	Color("#FF1744")  # 11 Omega-Core
]

const LEVEL_BG_TOP_COLORS: Array[Color] = [
	Color(0.035, 0.020, 0.105), # Violeta profundo
	Color(0.060, 0.015, 0.090), # Magenta noche
	Color(0.015, 0.045, 0.080), # Azul abismo
	Color(0.060, 0.035, 0.015), # Bronce espacial
	Color(0.085, 0.012, 0.035), # Carmesí oscuro
	Color(0.065, 0.010, 0.025), # Rojo bastión (Drakor)
	Color(0.075, 0.025, 0.010), # Ceniza solar (Taron)
	Color(0.015, 0.055, 0.020), # Verde enjambre (Vylan)
	Color(0.020, 0.030, 0.090), # Índigo cristal
	Color(0.010, 0.055, 0.060), # Teal profundo (Zoltar)
	Color(0.030, 0.012, 0.085)  # Eclipse índigo
]

const LEVEL_BG_BOTTOM_COLORS: Array[Color] = [
	Color(0.20, 0.045, 0.25),
	Color(0.28, 0.035, 0.19),
	Color(0.025, 0.115, 0.16),
	Color(0.22, 0.105, 0.035),
	Color(0.29, 0.035, 0.11),
	Color(0.22, 0.03, 0.08),
	Color(0.24, 0.08, 0.02),
	Color(0.04, 0.18, 0.05),
	Color(0.06, 0.10, 0.24),
	Color(0.025, 0.16, 0.14),
	Color(0.12, 0.025, 0.23)
]

const BOSS_NAMES: Array[String] = [
	"ZYRAX",
	"KRAGOR",
	"CRION",
	"VULKAN",
	"UNIT-09",
	"DRAKOR",
	"TARON",
	"VYLAN",
	"KRYSTHAL",
	"ZOLTAR",
	"OMEGA-CORE"
]

const BOSS_PALETTES: Array[Dictionary] = [
	{"primary": Color("#7CFF00"), "secondary": Color("#9D00FF"), "complement": Color("#E6FF99")}, # 1 Zyrax
	{"primary": Color("#FF4500"), "secondary": Color("#D50000"), "complement": Color("#FFD600")}, # 2 Kragor
	{"primary": Color("#00E5FF"), "secondary": Color("#0066FF"), "complement": Color("#E0FFFF")}, # 3 Crion
	{"primary": Color("#FF8C00"), "secondary": Color("#FF2A00"), "complement": Color("#FFEE00")}, # 4 Vulkan
	{"primary": Color("#0099FF"), "secondary": Color("#B0C4DE"), "complement": Color("#00FFFF")}, # 5 Unit-09
	{"primary": Color("#FF4D1A"), "secondary": Color("#8A0038"), "complement": Color("#FFE066")}, # 6 Drakor
	{"primary": Color("#FF731A"), "secondary": Color("#CC2200"), "complement": Color("#FFD24C")}, # 7 Taron
	{"primary": Color("#8CFF1A"), "secondary": Color("#2E8B57"), "complement": Color("#E0FF80")}, # 8 Vylan
	{"primary": Color("#FFD426"), "secondary": Color("#00C8FF"), "complement": Color("#FFF8B8")}, # 9 Krysthal
	{"primary": Color("#FF00CC"), "secondary": Color("#FF4500"), "complement": Color("#7A00CC")}, # 10 Zoltar
	{"primary": Color("#FF1744"), "secondary": Color("#AA00FF"), "complement": Color("#FFC400")}  # 11 Omega-Core
]

func _get_boss_palette(lvl: int) -> Dictionary:
	return BOSS_PALETTES[clampi(lvl - 1, 0, BOSS_PALETTES.size() - 1)]

const BOSS4_WARN_DURATION: float = 0.85
const BOSS4_BEAM_DURATION: float = 2.4
const BOSS4_REFUGE_MARGIN: float = 62.0
const BOSS4_BEAM_HALF_WIDTH: float = 12.0
const BOSS7_BEAM_MOVE_SPEED: float = 42.0
const BOSS7_BEAM_OUTER_REACH: float = 43.0 # offset lateral (30) + medio ancho del láser (13)
const BOSS7_BEAM_SAFE_MARGIN: float = 36.0 # espacio libre por extremo (> ancho de la nave ~28 px)
const BOSS7_BURST_COUNT: int = 10
const BOSS7_BURST_INTERVAL: float = 0.09
const BOSS7_CLOCK_COUNT: int = 6
const BOSS7_CLOCK_WARN_DURATION: float = 1.0
const BOSS7_CLOCK_LIFE: float = 5.0
const BOSS7_CLOCK_SPEED: float = 250.0
const BOSS7_CLOCK_LENGTH: float = 42.0
const BOSS7_CLOCK_HALF_WIDTH: float = 3.5

func _is_es() -> bool:
	return TranslationServer.get_locale().begins_with("es")

func _t(es_txt: String, en_txt: String) -> String:
	return es_txt if _is_es() else en_txt

const STORY_DATA_EN: Array[Dictionary] = [
	{
		"villain": "COMMANDER ZYRAX",
		"intro": "Commander Zyrax leads the insectoid swarm in his biomechanical wasp ship. Dodge his acid stingers!",
		"defeat": "Zyrax's translucent wings shatter in the void. The Hive Sector is clear."
	},
	{
		"villain": "WARLORD KRAGOR",
		"intro": "Warlord Kragor commands armored bronze-scale fighters with twin plasma cannons. Endure his firepower!",
		"defeat": "Kragor's cybernetic visor explodes in sparks. The reptilian fleet retreats."
	},
	{
		"villain": "CRION",
		"intro": "The crystalline entity Crion pilots a glacial prism that freezes space with crystal beams. Watch the closing angles!",
		"defeat": "Crion's crystal spires shatter into stardust. The Glacial Nebula is free."
	},
	{
		"villain": "VULKAN",
		"intro": "The obsidian colossus Vulkan erupts from the core, hurling exploding magma bombs. Cool down his molten fury!",
		"defeat": "Vulkan's molten rock cools into dark stone. The Volcanic Core is safe."
	},
	{
		"villain": "UNIT-09",
		"intro": "The tactical android Unit-09 calculates every shot with dual orbital laser pods. Outmaneuver its precision!",
		"defeat": "Unit-09's optical matrix and shield drones collapse. The Central Grid loses the sector."
	},
	{
		"villain": "DRAKOR",
		"intro": "Drakor, Admiral of Chaos, commands a pirate dreadnought with heavy cannons and crossfire bursts. Break his blockade!",
		"defeat": "Drakor's banner burns among the wreckage. The outer sectors lie ahead."
	},
	{
		"villain": "TARON",
		"intro": "Taron, the Mechanical Phoenix, unleashes solar blades and blazing plasma storms. Dodge his fiery dive!",
		"defeat": "Taron's fiery wings fade into stellar ash. The Swarm Nest lies ahead."
	},
	{
		"villain": "VYLAN",
		"intro": "Vylan, Swarm Overlord, unleashes drones and acid bursts from his biomechanical dome. Don't get surrounded!",
		"defeat": "Vylan's swarm dome shatters into the void. The Swarm Nest has fallen."
	},
	{
		"villain": "KRYSTHAL",
		"intro": "Krysthal, the Crystal Core, focuses floating gems into high-precision golden beams. Move before they fire!",
		"defeat": "Krysthal's floating gems dim and drift into the void. Only two sectors remain ahead."
	},
	{
		"villain": "ZOLTAR",
		"intro": "The abyssal being Zoltar manipulates psychic energy with aimed mental rays and bouncing orbs. Don't fall into his trance!",
		"defeat": "Zoltar's magenta orb implodes in silence. The path to Emperor Omega-Core is wide open."
	},
	{
		"villain": "EMPEROR OMEGA-CORE",
		"intro": "The Emperor of the Void deploys six mechanical wings and twin hyper-lasers. This is the final battle for the galaxy!",
		"defeat": "Omega-Core's crimson reactor fades forever. Peace returns—you have saved the galaxy!"
	}
]

const STORY_DATA: Array[Dictionary] = [
	{
		"villain": "COMANDANTE ZYRAX",
		"intro": "El Comandante Zyrax lidera el enjambre insectoide con su nave avispa biomecánica. ¡Esquiva sus aguijones de ácido!",
		"defeat": "Las alas translúcidas de Zyrax se quiebran en el vacío. El Sector Colmena queda despejado."
	},
	{
		"villain": "SEÑOR KRAGOR",
		"intro": "El Señor de la Guerra Kragor comanda cazas acorazados de bronce y escamas con cañones de plasma. ¡Resiste su fuego!",
		"defeat": "El visor cibernético de Kragor estalla entre chispas. La flota reptiliana se retira."
	},
	{
		"villain": "CRION",
		"intro": "La entidad cristalina Crion pilota un prisma glacial que congela el espacio con rayos de cristal. ¡Vigila los ángulos!",
		"defeat": "Los cristales de Crion se fragmentan en polvo estelar. La Nebulosa Glacial queda libre."
	},
	{
		"villain": "VULKAN",
		"intro": "El coloso de obsidiana Vulkan emerge del núcleo lanzando bombas de magma explosivas. ¡Enfría su furia fundida!",
		"defeat": "La roca incandescente de Vulkan se solidifica y se apaga. El Núcleo Volcánico está a salvo."
	},
	{
		"villain": "UNIT-09",
		"intro": "El androide táctico Unit-09 calcula cada disparo con sus cápsulas láser orbitales. ¡Supera su precisión!",
		"defeat": "La matriz óptica y drones escudo de Unit-09 colapsan. La Red Central pierde el sector."
	},
	{
		"villain": "DRAKOR",
		"intro": "Drakor, el Almirante del Caos, comanda un acorazado pirata con cañones pesados y ráfagas cruzadas. ¡Rompe su bloqueo!",
		"defeat": "El estandarte de Drakor arde entre escombros. Los sectores exteriores se abren ante ti."
	},
	{
		"villain": "TARON",
		"intro": "Taron, el Fénix Mecánico, despliega cuchillas solares y lluvias de plasma ardiente. ¡Esquiva su vuelo incandescente!",
		"defeat": "Las alas de fuego de Taron se apagan en cenizas estelares. El Nido Enjambre espera delante."
	},
	{
		"villain": "VYLAN",
		"intro": "Vylan, el Señor del Enjambre, libera drones y ráfagas ácidas desde su cúpula biomecánica. ¡No dejes que te rodeen!",
		"defeat": "La cúpula de Vylan se fragmenta en el espacio. El Nido Enjambre ha caído."
	},
	{
		"villain": "KRYSTHAL",
		"intro": "Krysthal, el Núcleo Cristalino, enfoca gemas flotantes en rayos dorados de alta precisión. ¡Muévete antes de que disparen!",
		"defeat": "Las gemas de Krysthal pierden su brillo y caen al vacío. Solo dos sectores quedan delante."
	},
	{
		"villain": "ZOLTAR",
		"intro": "El ser abisal Zoltar manipula energía psíquica con rayos mentales dirigidos y orbes rebotantes. ¡No caigas en su trance!",
		"defeat": "El orbe magenta de Zoltar implosiona en silencio. El camino hacia el Emperador Omega-Core está abierto."
	},
	{
		"villain": "EMPERADOR OMEGA-CORE",
		"intro": "El Emperador del Vacío despliega sus seis alas mecánicas y sus dos hiper-láseres. ¡Es la batalla final por la galaxia!",
		"defeat": "El reactor carmesí de Omega-Core se extingue para siempre. ¡Vuelve la paz: has salvado la galaxia!"
	}
]

class StarData extends RefCounted:
	var pos: Vector2
	var speed: float
	var size: float
	var alpha: float
	func _init(p_pos: Vector2, p_speed: float, p_size: float, p_alpha: float) -> void:
		pos = p_pos
		speed = p_speed
		size = p_size
		alpha = p_alpha

class PlayerBulletData extends RefCounted:
	var pos: Vector2
	var vel: Vector2
	var color: Color
	var width: float
	var kind: int = 0 # 0=bolita, 1=laser, 2=onda semicircular
	var hit_radius: float = 0.0
	var age: float = 0.0
	func _init(p_pos: Vector2, p_vel: Vector2, p_color: Color, p_width: float = 3.0, p_kind: int = 0, p_hit_radius: float = 0.0) -> void:
		pos = p_pos
		vel = p_vel
		color = p_color
		width = p_width
		kind = p_kind
		hit_radius = p_hit_radius

class EnemyData extends RefCounted:
	var type: EnemyType
	var pos: Vector2
	var vel: Vector2 = Vector2.ZERO
	var hp: int
	var speed: float
	var phase: float
	var fire_timer: float
	var fire_cd: float
	var state: int = 0
	var state_timer: float = 0.0
	var from_side: int = 0 # 0=arriba, -1=izquierda, 1=derecha
	var flash: float = 0.0
	var hyper_warn_timer: float = 0.0
	var hyper_beam_timer: float = 0.0
	var hyper_cd: float = 4.5
	var ai_flags: int = 0
	var formation_id: int = 0
	var feint_done: bool = false
	var dash_passes: int = 0
	var target_x: float = -1.0
	var enraged_timer: float = 0.0

class BulletData extends RefCounted:
	var pos: Vector2
	var vel: Vector2
	var grazed: bool = false
	var radius: float = 4.2
	var bounces_left: int = 0
	var split_timer: float = 0.0
	var wave_amp: float = 0.0
	var age: float = 0.0
	var freeze_timer: float = 0.0
	var homing_timer: float = 0.0
	var style: int = 0 # 0=normal, 1=dardo láser del Sniper (solo aspecto)
	func _init(p_pos: Vector2, p_vel: Vector2, p_radius: float = 4.2, p_bounces: int = 0, p_split: float = 0.0, p_wave: float = 0.0, p_freeze: float = 0.0, p_homing: float = 0.0) -> void:
		pos = p_pos
		vel = p_vel
		radius = p_radius
		bounces_left = p_bounces
		split_timer = p_split
		wave_amp = p_wave
		freeze_timer = p_freeze
		homing_timer = p_homing

class PowerUpData extends RefCounted:
	var type: PowerUpType
	var pos: Vector2
	var speed: float = 65.0
	var age: float = 0.0
	func _init(p_type: PowerUpType, p_pos: Vector2) -> void:
		type = p_type
		pos = p_pos

class SpecialPrizeData extends RefCounted:
	var pos: Vector2
	var base_x: float
	var speed: float = 40.0
	var age: float = 0.0
	var wave_amp: float = 34.0
	var wave_freq: float = 2.6
	func _init(p_pos: Vector2) -> void:
		pos = p_pos
		base_x = p_pos.x
	func get_current_type() -> SpecialType:
		var idx: int = int(floorf(age)) % 3
		return idx as SpecialType

class BossData extends RefCounted:
	var level: int = 1
	var pos: Vector2
	var target_pos: Vector2
	var next_special_idx: int = 0
	var special_lock_timer: float = 0.0
	var hp: int
	var max_hp: int
	var move_speed: float = 85.0
	var move_timer: float = 0.8
	var fire_timer: float = 1.1
	var pattern_step: int = 0
	var flash: float = 0.0
	var entered: bool = false
	var special_beams_left: int = 2
	var special_cooldown: float = 30.0
	var hyper_warn_timer: float = 0.0
	var hyper_beam_timer: float = 0.0
	var sweep_dir: float = -1.0
	var hyper_variant: int = 0
	var next_hyper_variant: int = 0
	var burst_shots_left: int = 0
	var burst_timer: float = 0.0
	var phase2_triggered: bool = false
	var hyper_total_warn: float = 0.85
	var hyper_total_beam: float = 1.8
	var hyper_retarget_left: int = 0
	var hyper_mid_triggered: bool = false
	var move_step: int = 0

class BouncingLaserData extends RefCounted:
	var pos: Vector2
	var vel: Vector2
	var length: float
	var half_width: float
	var life: float
	var age: float = 0.0
	var seed_id: int
	func _init(p_pos: Vector2, p_vel: Vector2, p_length: float, p_hw: float, p_life: float, p_seed: int) -> void:
		pos = p_pos
		vel = p_vel
		length = p_length
		half_width = p_hw
		life = p_life
		seed_id = p_seed

class ParticleData extends RefCounted:
	var pos: Vector2
	var vel: Vector2
	var life: float
	var max_life: float
	var size: float
	var color: Color
	func _init(p_pos: Vector2, p_vel: Vector2, p_life: float, p_color: Color, p_size: float = 3.0) -> void:
		pos = p_pos
		vel = p_vel
		life = p_life
		max_life = p_life
		color = p_color
		size = p_size

class BossRig extends Node2D:
	var level: int = 1
	var accent_col: Color = COL_STRAWBERRY
	var time_acc: float = 0.0
	var hp_ratio: float = 1.0
	var charge_ratio: float = 0.0
	var flash_amt: float = 0.0
	var recoil_amt: float = 0.0
	var boss6_warn: float = 0.0
	var boss6_beam: float = 0.0
	var target_world_pos: Vector2 = Vector2.ZERO

	var parts: Node2D = null # jefes hechos con piezas de pixel art

	func setup(p_level: int, p_accent: Color) -> void:
		level = clampi(p_level, 1, MAX_LEVELS)
		accent_col = p_accent
		time_acc = 0.0
		hp_ratio = 1.0
		charge_ratio = 0.0
		flash_amt = 0.0
		recoil_amt = 0.0
		modulate = Color.WHITE
		parts = [Boss1Rig, Boss2Rig, Boss3Rig, Boss4Rig, Boss5Rig, BossDrakorRig, BossTaronRig, BossVylanRig, BossKrysthalRig, Boss6Rig, Boss7Rig][level - 1].new()
		if (level >= 2 and level <= 5) or level == 10: # vuelo y efectos especiales
			var fx_rig: Node2D = BossFx.new()
			add_child(fx_rig)
			fx_rig.setup(parts, 6 if level == 10 else level)
			parts = fx_rig
		else:
			add_child(parts)

	func update_rig(delta: float, p_target_pos: Vector2, p_hp_ratio: float, p_charge: float, p_flash: float) -> void:
		var rage_mult: float = 1.7 if p_hp_ratio < 0.5 else 1.0
		time_acc += delta * rage_mult
		target_world_pos = p_target_pos
		hp_ratio = clampf(p_hp_ratio, 0.0, 1.0)
		charge_ratio = clampf(p_charge, 0.0, 1.0)
		flash_amt = p_flash
		recoil_amt = maxf(0.0, recoil_amt - delta * 4.5)

		if flash_amt > 0.05:
			modulate = Color.WHITE.lerp(Color(4.5, 4.5, 4.5, 0.55), clampf(flash_amt * 1.4, 0.0, 1.0))
		elif hp_ratio < 0.70:
			var dmg_ratio: float = clampf((0.70 - hp_ratio) / 0.70, 0.0, 1.0)
			var blink_spd: float = 7.0 + dmg_ratio * 22.0
			var blink_mix: float = (0.28 + dmg_ratio * 0.58) * (0.5 + 0.5 * sin(time_acc * blink_spd))
			modulate = Color.WHITE.lerp(COL_STRAWBERRY, blink_mix)
		else:
			modulate = Color.WHITE
		if parts != null:
			if level >= 6:
				parts.warn = boss6_warn
				parts.beam = boss6_beam
			parts.animate(delta * rage_mult, charge_ratio, recoil_amt)

	func trigger_recoil() -> void:
		recoil_amt = 1.0

@onready var camera: Camera2D = $Camera2D
@onready var playfield: Node2D = $Playfield
@onready var hud_root: Control = $HUDLayer/HUD
@onready var alarm_flash: ColorRect = $HUDLayer/HUD/AlarmFlash
@onready var score_label: Label = $HUDLayer/HUD/ScoreLabel
@onready var health_label: Label = $HUDLayer/HUD/HealthLabel
@onready var mission_timer_label: Label = $HUDLayer/HUD/MissionTimerLabel
@onready var pause_glyph: Control = $HUDLayer/HUD/PauseBtn/PauseGlyph
@onready var weapon_label: Label = $HUDLayer/HUD/WeaponLabel
@onready var hyper_hint_label: Label = $HUDLayer/HUD/HyperHintLabel
@onready var boss_box: VBoxContainer = $HUDLayer/HUD/BossBox
@onready var boss_name_label: Label = $HUDLayer/HUD/BossBox/BossNameLabel
@onready var boss_bar: ProgressBar = $HUDLayer/HUD/BossBox/BossBar
@onready var banner_label: Label = $HUDLayer/HUD/BannerLabel

@onready var galaxy_map_dimmer: ColorRect = $HUDLayer/HUD/GalaxyMapDimmer
@onready var map_canvas: Control = $HUDLayer/HUD/GalaxyMapDimmer/Center/MapPanel/VBox/MapCanvas
@onready var map_status_label: Label = $HUDLayer/HUD/GalaxyMapDimmer/Center/MapPanel/VBox/MapStatusLabel

@onready var pause_dimmer: ColorRect = $HUDLayer/HUD/PauseDimmer
@onready var pause_title_label: Label = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseTitle
@onready var pause_actions_box: VBoxContainer = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseActionsBox
@onready var pause_settings_box: VBoxContainer = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseSettingsBox
@onready var pause_sound_check: CheckBox = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseSettingsBox/SoundCheck
@onready var pause_music_vol_label: Label = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseSettingsBox/MusicVolBox/MusicVolLabel
@onready var pause_music_vol_slider: HSlider = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseSettingsBox/MusicVolBox/MusicVolSlider
@onready var pause_sfx_vol_label: Label = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseSettingsBox/SfxVolBox/SfxVolLabel
@onready var pause_sfx_vol_slider: HSlider = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseSettingsBox/SfxVolBox/SfxVolSlider
@onready var pause_haptics_check: CheckBox = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseSettingsBox/HapticsCheck
@onready var pause_crt_check: CheckBox = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseSettingsBox/CrtCheck
@onready var pause_back_btn: Button = $HUDLayer/HUD/PauseDimmer/Center/PausePanel/VBox/PauseSettingsBox/BackToPauseBtn
@onready var ship_select_dimmer: ColorRect = $HUDLayer/HUD/ShipSelectDimmer
@onready var continue_dimmer: ColorRect = $HUDLayer/HUD/ContinueDimmer
@onready var countdown_label: Label = $HUDLayer/HUD/ContinueDimmer/Center/ContinuePanel/VBox/CountdownLabel
@onready var continues_left_label: Label = $HUDLayer/HUD/ContinueDimmer/Center/ContinuePanel/VBox/ContinuesLeftLabel
@onready var continue_score_label: Label = $HUDLayer/HUD/ContinueDimmer/Center/ContinuePanel/VBox/ContinueScoreLabel

@onready var gameover_dimmer: ColorRect = $HUDLayer/HUD/GameOverDimmer
@onready var gameover_title: Label = $HUDLayer/HUD/GameOverDimmer/Center/GameOverPanel/VBox/GameOverTitle
@onready var level_reached_label: Label = $HUDLayer/HUD/GameOverDimmer/Center/GameOverPanel/VBox/LevelReachedLabel
@onready var final_score_label: Label = $HUDLayer/HUD/GameOverDimmer/Center/GameOverPanel/VBox/FinalScoreLabel
@onready var new_record_label: Label = $HUDLayer/HUD/GameOverDimmer/Center/GameOverPanel/VBox/NewRecordLabel

# Límites dinámicos del área visible en mundo (adaptado a pantalla móvil full screen + zoom)
var play_min: Vector2 = Vector2(32.0, 58.0)
var play_max: Vector2 = Vector2(328.0, 582.0)

var player_pos: Vector2 = Vector2(180.0, 500.0)
var player_tilt: float = 0.0
var difficulty_level: int = 1 # 0=Escudero (Bajo), 1=Caballero (Medio), 2=Guerrero (Alto)
var player_hp: int = MAX_HP
var life_bar_timer: float = 0.0
var invuln_timer: float = 0.0
var fire_timer: float = 0.0
var spawn_timer: float = 0.8
var elapsed_time: float = 0.0

var beam_tier: int = 0
var beam_timer: float = 0.0
var weapon_items: int = 0

var graze_charge: float = 0.0
const FxLayer := preload("res://minigames/astro_burst/fx_layer.gd")
const Boss1Rig := preload("res://minigames/astro_burst/boss1_rig.gd")
const Boss2Rig := preload("res://minigames/astro_burst/boss2_rig.gd")
const Boss3Rig := preload("res://minigames/astro_burst/boss3_rig.gd")
const Boss4Rig := preload("res://minigames/astro_burst/boss4_rig.gd")
const Boss5Rig := preload("res://minigames/astro_burst/boss5_rig.gd")
const Boss6Rig := preload("res://minigames/astro_burst/boss6_rig.gd")
const BossVylanRig := preload("res://minigames/astro_burst/boss_vylan_rig.gd")
const BossTaronRig := preload("res://minigames/astro_burst/boss_taron_rig.gd")
const BossKrysthalRig := preload("res://minigames/astro_burst/boss_krysthal_rig.gd")
const BossDrakorRig := preload("res://minigames/astro_burst/boss_drakor_rig.gd")
const Boss7Rig := preload("res://minigames/astro_burst/boss7_rig.gd")
const BossFx := preload("res://minigames/astro_burst/boss_fx.gd")
const BossExplosion := preload("res://minigames/astro_burst/boss_explosion.gd")
const EnemySprites := preload("res://minigames/astro_burst/enemy_sprites.gd")
const LaserFx := preload("res://minigames/astro_burst/laser_fx.gd")
const LevelTactics := preload("res://minigames/astro_burst/level_tactics.gd")
const BossProfiles := preload("res://minigames/astro_burst/boss_profiles.gd")
var player_vel: Vector2 = Vector2.ZERO
var fx: Node2D
var hyper_active_timer: float = 0.0
var _hyper_burst_cd: float = 0.0

var selected_ship: int = 1 # 1=Nova Spread, 2=Rayo Láser, 3=Onda Sónica
var is_ship_select: bool = false
var _ship_select_for_continue: bool = false

var current_level: int = 1
var level_time_left: float = 90.0
var level_intro_timer: float = 0.0
var boss_warning_timer: float = 0.0
var banner_timer: float = 0.0
var boss: BossData = null
var boss_rig: BossRig = null
var boss_explosion: Node2D = null

var heals_spawned_in_level: int = 0
var max_heals_per_level: int = 3
var heal_cooldown: float = 15.0

# Premios Especiales (2-3 por nivel) y Drops de Jefe
var specials_spawned_in_level: int = 0
var max_specials_per_level: int = 3
var special_spawn_timer: float = 20.0
var boss_drop_timer: float = 7.5
var freeze_timer: float = 0.0
var shield_timer: float = 0.0
var bomb_flash_timer: float = 0.0

var continues_left: int = MAX_CONTINUES
var is_paused: bool = false
var is_dying: bool = false
var death_slowmo_timer: float = 0.0
var is_boss_dying: bool = false
var is_story_card: bool = false
var _story_is_intro: bool = true
var _story_dimmer: ColorRect = null
var _story_portrait: TextureRect = null
var _story_title_label: Label = null
var _story_text_label: Label = null
var _story_continue_btn: Button = null
var boss_death_timer: float = 0.0
var _end_screen_won: bool = false
var is_victory_flyout: bool = false
var flyout_timer: float = 0.0
var flyout_speed: float = 60.0
var is_galaxy_map: bool = false
var galaxy_map_timer: float = 0.0
var is_continue_prompt: bool = false
var continue_countdown: float = 10.0
var _last_countdown_sec: int = 10

var _has_touch_target: bool = false
var _active_touch_idx: int = -1
var _target_touch_pos: Vector2 = Vector2.ZERO
var _touch_anchor_world: Vector2 = Vector2.ZERO
var _ship_anchor_pos: Vector2 = Vector2.ZERO
var _last_tap_msec: int = 0

var stars: Array[StarData] = []
var player_bullets: Array[PlayerBulletData] = []
var enemy_bullets: Array[BulletData] = []
var enemies: Array[EnemyData] = []
var meteors: Array[Dictionary] = []
var meteor_spawn_timer: float = 3.5
const MeteorFx := preload("res://minigames/astro_burst/meteor_fx.gd")
var meteor_fx := MeteorFx.new()
var powerups: Array[PowerUpData] = []
var special_prizes: Array[SpecialPrizeData] = []
var particles: Array[ParticleData] = []
var magma_blasts: Array[Dictionary] = []
var bouncing_lasers: Array[BouncingLaserData] = []
var nova_waves: Array[Dictionary] = []
var _player_ship_texs: Dictionary = {}
var _item_texs: Dictionary = {}

func _ready() -> void:
	add_child(preload("res://core/framework/ui_kit.gd").new())
	preload("res://core/framework/ui_kit.gd").style_settings_controls(
		[pause_sound_check, pause_haptics_check, pause_crt_check],
		[pause_music_vol_slider, pause_sfx_vol_slider]
	)
	fx = FxLayer.new(self)
	$Playfield.add_child(fx)
	super._ready()
	_apply_locale_texts()
	_init_pixel_sprites()
	_update_playfield_bounds()
	get_viewport().size_changed.connect(_update_playfield_bounds)
	_init_starfield()
	gameover_dimmer.visible = false
	if _victory_dimmer != null:
		_victory_dimmer.visible = false
	continue_dimmer.visible = false
	pause_dimmer.visible = false
	ship_select_dimmer.visible = false
	galaxy_map_dimmer.visible = false
	alarm_flash.visible = false
	boss_box.visible = false
	banner_label.visible = false
	if playfield:
		playfield.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		playfield.draw.connect(_on_playfield_draw)
	if map_canvas:
		map_canvas.draw.connect(_on_map_canvas_draw)
	if pause_glyph:
		pause_glyph.draw.connect(_on_pause_glyph_draw)
	_init_story_overlay()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_paused and pause_settings_box != null and pause_settings_box.visible:
			_set_pause_settings_view(false)
			return
		if is_active and not is_dying and not is_continue_prompt and not is_story_card and not is_galaxy_map and not is_ship_select and not _is_end_screen_visible():
			_toggle_pause(not is_paused)
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_active and not is_paused and not is_dying and not is_continue_prompt and not is_story_card and not is_galaxy_map and not is_ship_select and not _is_end_screen_visible():
			_toggle_pause(true)

func _update_playfield_bounds() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	_update_hud_safe_area()
	var z: Vector2 = camera.zoom if camera else Vector2.ONE
	camera.position = vp_size * 0.5
	var half_world: Vector2 = (vp_size * 0.5) / z
	play_min = camera.position - half_world
	play_max = camera.position + half_world
	_clamp_player()

func _update_hud_safe_area() -> void:
	if not hud_root:
		return
	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	var window_size: Vector2i = DisplayServer.window_get_size()
	if window_size.x <= 0 or window_size.y <= 0:
		return
	var left_inset: float = 0.0
	var right_inset: float = 0.0
	var top_inset: float = 0.0
	var bottom_inset: float = 0.0
	if safe_area.size.x < window_size.x:
		left_inset = clampf(float(safe_area.position.x) / float(window_size.x), 0.0, 0.12)
		right_inset = clampf(float(window_size.x - safe_area.end.x) / float(window_size.x), 0.0, 0.12)
	if safe_area.size.y < window_size.y:
		top_inset = clampf(float(safe_area.position.y) / float(window_size.y), 0.0, 0.12)
		bottom_inset = clampf(float(window_size.y - safe_area.end.y) / float(window_size.y), 0.0, 0.12)
	hud_root.anchor_left = left_inset
	hud_root.anchor_top = top_inset
	hud_root.anchor_right = 1.0 - right_inset
	hud_root.anchor_bottom = 1.0 - bottom_inset
	hud_root.offset_left = 0.0
	hud_root.offset_top = 0.0
	hud_root.offset_right = 0.0
	hud_root.offset_bottom = 0.0

func _init_starfield() -> void:
	stars.clear()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 84
	for i in range(65):
		var sz: float = 2.0 if rng.randf() > 0.7 else 1.0
		stars.append(StarData.new(
			Vector2(rng.randf_range(play_min.x, play_max.x), rng.randf_range(play_min.y, play_max.y)),
			rng.randf_range(35.0, 140.0),
			sz,
			rng.randf_range(0.35, 0.95)
		))

func on_game_start() -> void:
	_update_playfield_bounds()
	_reset_state()
	_open_ship_select(false)

func _apply_locale_texts() -> void:
	var es: bool = _is_es()
	if pause_actions_box != null:
		var rb := pause_actions_box.get_node_or_null("ResumeBtn") as Button
		if rb: rb.text = "CONTINUAR" if es else "RESUME"
		var psb := pause_actions_box.get_node_or_null("PauseSettingsBtn") as Button
		if psb: psb.text = "CONFIGURACIÓN" if es else "SETTINGS"
		var rsb := pause_actions_box.get_node_or_null("RestartBtn") as Button
		if rsb: rsb.text = "REINICIAR" if es else "RESTART"
		var peb := pause_actions_box.get_node_or_null("PauseExitBtn") as Button
		if peb: peb.text = "SALIR" if es else "EXIT"
	if pause_title_label != null:
		var in_cfg: bool = pause_settings_box != null and pause_settings_box.visible
		pause_title_label.text = ("CONFIGURACIÓN" if es else "SETTINGS") if in_cfg else ("PAUSA" if es else "PAUSED")
	if continue_dimmer != null:
		var ct := continue_dimmer.get_node_or_null("Center/ContinuePanel/VBox/ContinueTitle") as Label
		if ct: ct.text = "¿CONTINUAR?" if es else "CONTINUE?"
		var cbtn := continue_dimmer.get_node_or_null("Center/ContinuePanel/VBox/ContinueBtn") as Button
		if cbtn: cbtn.text = "CONTINUAR" if es else "CONTINUE"
		var qbtn := continue_dimmer.get_node_or_null("Center/ContinuePanel/VBox/QuitBtn") as Button
		if qbtn: qbtn.text = "RENDIRSE" if es else "GIVE UP"
	if galaxy_map_dimmer != null:
		var mt := galaxy_map_dimmer.get_node_or_null("Center/MapPanel/VBox/MapTitle") as Label
		if mt: mt.text = "MAPA GALÁCTICO" if es else "GALAXY MAP"
		var nmb := galaxy_map_dimmer.get_node_or_null("Center/MapPanel/VBox/NextMissionBtn") as Button
		if nmb: nmb.text = "SIGUIENTE MISIÓN" if es else "NEXT MISSION"
	if hyper_hint_label:
		hyper_hint_label.text = "¡DOBLE TAP: HYPER!" if es else "DOUBLE TAP: HYPER!"

func _open_ship_select(for_continue: bool) -> void:
	_apply_locale_texts()
	is_active = false
	is_ship_select = true
	_ship_select_for_continue = for_continue
	ship_select_dimmer.visible = true
	if not for_continue:
		RetroAudio.play_cartridge_music("res://assets/music/map.mp3", true)
	if playfield:
		playfield.queue_redraw()

func _on_ship_select_cancel_pressed() -> void:
	if not is_ship_select:
		return
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	is_ship_select = false
	ship_select_dimmer.visible = false
	if _ship_select_for_continue:
		_ship_select_for_continue = false
		_show_continue_prompt(false)
	else:
		request_exit()

func _get_diff_hp_mult() -> float:
	return 0.43 if difficulty_level == 0 else (1.08 if difficulty_level == 2 else 0.70)

func _get_diff_fire_cd_mult() -> float:
	return 2.50 if difficulty_level == 0 else (0.89 if difficulty_level == 2 else 1.43)

func _get_diff_bullet_spd_mult() -> float:
	return 0.48 if difficulty_level == 0 else (0.97 if difficulty_level == 2 else 0.70)

func _get_diff_spawn_mult() -> float:
	return 2.36 if difficulty_level == 0 else (0.89 if difficulty_level == 2 else 1.43)

func _get_diff_damage() -> int:
	return 8 if difficulty_level == 0 else (31 if difficulty_level == 2 else 18)

func _get_late_fire_cd_mult() -> float:
	# Reduce ~31% la frecuencia de disparo de enemigos normales a partir del nivel 4
	return 1.45 if current_level >= 4 else 1.0

## Única entrada del selector: arranca (o continúa) con la nave elegida.
func confirm_ship_selection(ship_id: int) -> void:
	if not is_ship_select:
		return
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	selected_ship = clampi(ship_id, 1, 3)
	_start_selected_ship()

func _start_selected_ship() -> void:
	is_ship_select = false
	ship_select_dimmer.visible = false

	if _ship_select_for_continue:
		_ship_select_for_continue = false
		continues_left -= 1
		player_hp = MAX_HP
		life_bar_timer = 3.0
		shield_timer = 3.0
		invuln_timer = 0.0
		beam_tier = 0
		beam_timer = 0.0
		weapon_items = 0
		graze_charge = 100.0
		hyper_active_timer = 0.0
		_hyper_burst_cd = 0.0
		player_pos = Vector2((play_min.x + play_max.x) * 0.5, play_max.y - 52.0)
		_has_touch_target = false
		_active_touch_idx = -1
		player_bullets.clear()
		enemy_bullets.clear()
		bouncing_lasers.clear()
		is_active = true
		_play_level_music(current_level)
		_update_hud()
		_show_banner(_t("¡CONTINUANDO!\n(%d RESTANTES)", "CONTINUING!\n(%d LEFT)") % continues_left, COL_PISTACHIO, 1.3, 13)
	else:
		is_active = true
		_start_level(1)

func on_game_reset() -> void:
	_reset_state()
	_update_hud()

func _reset_state() -> void:
	current_score = 0
	player_hp = MAX_HP
	life_bar_timer = 0.0
	continues_left = MAX_CONTINUES
	player_pos = Vector2((play_min.x + play_max.x) * 0.5, play_max.y - 55.0)
	player_tilt = 0.0
	_has_touch_target = false
	_active_touch_idx = -1
	invuln_timer = 1.0
	fire_timer = 0.0
	spawn_timer = 0.8
	elapsed_time = 0.0
	beam_tier = 0
	beam_timer = 0.0
	weapon_items = 0
	graze_charge = 0.0
	hyper_active_timer = 0.0
	_hyper_burst_cd = 0.0
	is_ship_select = false
	_ship_select_for_continue = false
	is_story_card = false
	if _story_dimmer != null:
		_story_dimmer.visible = false
	current_level = 1
	level_time_left = 90.0
	level_intro_timer = 0.0
	boss_warning_timer = 0.0
	banner_timer = 0.0
	boss = null
	_clear_boss_rig()
	is_paused = false
	is_dying = false
	death_slowmo_timer = 0.0
	is_boss_dying = false
	boss_death_timer = 0.0
	_end_screen_won = false
	is_victory_flyout = false
	flyout_timer = 0.0
	is_galaxy_map = false
	galaxy_map_timer = 0.0
	is_continue_prompt = false
	player_bullets.clear()
	enemy_bullets.clear()
	bouncing_lasers.clear()
	enemies.clear()
	meteors.clear()
	meteor_fx.clear()
	meteor_spawn_timer = 3.5
	powerups.clear()
	special_prizes.clear()
	particles.clear()
	magma_blasts.clear()
	nova_waves.clear()
	fx.reset()
	freeze_timer = 0.0
	shield_timer = 0.0
	bomb_flash_timer = 0.0
	gameover_dimmer.visible = false
	if _victory_dimmer != null:
		_victory_dimmer.visible = false
	continue_dimmer.visible = false
	pause_dimmer.visible = false
	ship_select_dimmer.visible = false
	galaxy_map_dimmer.visible = false
	alarm_flash.visible = false
	boss_box.visible = false
	banner_label.visible = false

func _start_level(lvl: int) -> void:
	_update_playfield_bounds()
	is_active = false
	current_level = lvl
	level_time_left = 90.0
	level_intro_timer = 0.0
	boss_warning_timer = 0.0
	boss = null
	_clear_boss_rig()
	enemies.clear()
	meteors.clear()
	meteor_fx.clear()
	player_bullets.clear()
	enemy_bullets.clear()
	bouncing_lasers.clear()
	powerups.clear()
	special_prizes.clear()
	particles.clear()
	magma_blasts.clear()
	nova_waves.clear()
	boss_box.visible = false
	alarm_flash.visible = false
	galaxy_map_dimmer.visible = false
	spawn_timer = 0.6

	# Posicionar la nave en la base de entrada del nuevo nivel
	player_pos = Vector2((play_min.x + play_max.x) * 0.5, play_max.y - 52.0)
	_has_touch_target = false

	heals_spawned_in_level = 0
	max_heals_per_level = randi_range(2, 3)
	heal_cooldown = 16.0

	specials_spawned_in_level = 0
	max_specials_per_level = randi_range(2, 3)
	special_spawn_timer = 18.0
	boss_drop_timer = 7.5
	freeze_timer = 0.0
	shield_timer = 0.0
	bomb_flash_timer = 0.0

	_update_hud()
	_show_story_card(lvl, true)

func _play_level_music(lvl: int) -> void:
	var base: String = "res://assets/music/game1_level%d" % lvl
	for ext in [".mp3", ".ogg", ".wav"]:
		var path: String = base + ext
		if ResourceLoader.exists(path):
			RetroAudio.play_cartridge_music(path, true)
			return
	RetroAudio.play_cartridge_music(GAME_MUSIC_PATH, false)

func _show_banner(txt: String, col: Color, duration: float, font_sz: int = 14) -> void:
	banner_label.text = txt
	banner_label.add_theme_color_override("font_color", col)
	banner_label.add_theme_font_size_override("font_size", font_sz)
	banner_label.visible = true
	banner_timer = duration

func _screen_to_world(screen_pos: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_pos

func _check_double_tap() -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_tap_msec <= 320:
		_last_tap_msec = 0
		if graze_charge >= 100.0 and hyper_active_timer <= 0.0:
			_activate_hyper_beam()
	else:
		_last_tap_msec = now

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		if jb.button_index == JOY_BUTTON_START and not is_dying and not is_continue_prompt and not is_ship_select and not is_story_card and not is_galaxy_map and not _is_end_screen_visible():
			_toggle_pause(not is_paused)
			return
		if (jb.button_index == JOY_BUTTON_A or jb.button_index == JOY_BUTTON_X) and is_active and not is_paused and not is_dying and not is_continue_prompt and not is_ship_select and not is_story_card and not is_galaxy_map:
			if graze_charge >= 100.0 and hyper_active_timer <= 0.0:
				_activate_hyper_beam()
				return

	if event.is_action_pressed("ui_cancel") and not is_dying and not is_continue_prompt and not is_ship_select and not is_story_card and not is_galaxy_map and not _is_end_screen_visible():
		if is_paused and pause_settings_box != null and pause_settings_box.visible:
			_set_pause_settings_view(false)
			return
		_toggle_pause(not is_paused)
		return

	if not is_active or is_paused or is_dying or is_continue_prompt or is_ship_select or is_story_card or is_galaxy_map:
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and mb.position.y > 46.0:
				_has_touch_target = true
				_touch_anchor_world = _screen_to_world(mb.position)
				_ship_anchor_pos = player_pos
				_target_touch_pos = player_pos
				if mb.double_click:
					if graze_charge >= 100.0 and hyper_active_timer <= 0.0:
						_activate_hyper_beam()
				else:
					_check_double_tap()
			else:
				_has_touch_target = false
	elif event is InputEventMouseMotion and _has_touch_target:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if mm.device == InputEvent.DEVICE_ID_EMULATION:
			return
		_update_relative_touch_target(mm.position)
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed and st.position.y > 46.0:
			if _active_touch_idx == -1:
				_active_touch_idx = st.index
				_has_touch_target = true
				_touch_anchor_world = _screen_to_world(st.position)
				_ship_anchor_pos = player_pos
				_target_touch_pos = player_pos
			if st.double_tap:
				if graze_charge >= 100.0 and hyper_active_timer <= 0.0:
					_activate_hyper_beam()
			else:
				_check_double_tap()
		elif not st.pressed and st.index == _active_touch_idx:
			_active_touch_idx = -1
			_has_touch_target = false
	elif event is InputEventScreenDrag and _has_touch_target:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		if sd.index == _active_touch_idx:
			_update_relative_touch_target(sd.position)

func _update_relative_touch_target(screen_pos: Vector2) -> void:
	var cur_world: Vector2 = _screen_to_world(screen_pos)
	var raw_target: Vector2 = _ship_anchor_pos + (cur_world - _touch_anchor_world)
	_target_touch_pos = Vector2(
		clampf(raw_target.x, play_min.x + 14.0, play_max.x - 14.0),
		clampf(raw_target.y, play_min.y + 52.0, play_max.y - 20.0)
	)

func _process(delta: float) -> void:
	super._process(delta)

	if is_paused or is_story_card:
		return

	# 1. Explosión de derrota del jugador en cámara lenta
	if is_dying:
		death_slowmo_timer -= delta
		_update_particles(delta * 0.22)
		if playfield:
			playfield.queue_redraw()
		if death_slowmo_timer <= 0.0:
			is_dying = false
			_on_death_explosion_finished()
		return

	# 2. Muerte dramática del Jefe en cámara lenta
	if is_boss_dying:
		boss_death_timer -= delta
		_update_particles(delta * 0.22)
		_update_stars(delta * 0.25)
		if boss_explosion != null:
			boss_explosion.update(delta)
		if playfield:
			playfield.queue_redraw()
		if boss_death_timer <= 0.0:
			is_boss_dying = false
			boss = null
			_clear_boss_rig()
			boss_box.visible = false
			_show_story_card(current_level, false)
		return

	# 3. Mensaje de felicitación + nave saliendo volando de la pantalla
	if is_victory_flyout:
		flyout_timer -= delta
		_update_stars(delta * 1.8)
		_update_particles(delta)
		var center_x: float = (play_min.x + play_max.x) * 0.5
		player_pos.x = move_toward(player_pos.x, center_x, 120.0 * delta)
		flyout_speed += 290.0 * delta
		player_pos.y -= flyout_speed * delta
		if playfield:
			playfield.queue_redraw()
		if flyout_timer <= 0.0 and player_pos.y < play_min.y - 36.0:
			is_victory_flyout = false
			banner_label.visible = false
			_show_galaxy_map()
		return

	# 4. Mapa Intergaláctico entre niveles
	if is_galaxy_map:
		galaxy_map_timer += delta
		if map_canvas:
			map_canvas.queue_redraw()
		if galaxy_map_timer >= 4.0:
			_on_next_mission_pressed()
		return

	# 2. Menú emergente de Continuar con contador regresivo 10..0
	if is_continue_prompt:
		continue_countdown = maxf(0.0, continue_countdown - delta)
		var sec: int = int(ceilf(continue_countdown))
		if sec != _last_countdown_sec:
			_last_countdown_sec = sec
			countdown_label.text = str(sec)
			RetroAudio.play_ui_click()
		if continue_countdown <= 0.0:
			is_continue_prompt = false
			continue_dimmer.visible = false
			_save_current_score()
			request_exit()
		return

	if banner_timer > 0.0:
		banner_timer -= delta
		if banner_timer <= 0.0:
			banner_label.visible = false

	if not is_active:
		_update_stars(delta * 0.3)
		if playfield:
			playfield.queue_redraw()
		return

	_update_stars(delta)
	_update_particles(delta)

	elapsed_time += delta
	invuln_timer = maxf(0.0, invuln_timer - delta)
	life_bar_timer = maxf(0.0, life_bar_timer - delta)
	heal_cooldown = maxf(0.0, heal_cooldown - delta)
	freeze_timer = maxf(0.0, freeze_timer - delta)
	shield_timer = maxf(0.0, shield_timer - delta)
	bomb_flash_timer = maxf(0.0, bomb_flash_timer - delta)

	var enemy_delta: float = 0.0 if freeze_timer > 0.0 else delta

	_update_beam_duration(delta)
	_handle_movement(delta)
	_handle_shooting(delta)
	_handle_level_and_spawning(delta)
	_update_player_bullets(delta)
	_update_enemies(enemy_delta)
	_update_meteors(enemy_delta)
	_update_boss(enemy_delta)
	_update_bouncing_lasers(enemy_delta)
	_update_hazards(enemy_delta)
	_update_enemy_bullets(enemy_delta)
	_update_powerups(delta)
	_update_special_prizes(delta)
	_update_hyper_beam(delta)
	_update_timer_label()

	if playfield:
		playfield.queue_redraw()

func _update_beam_duration(delta: float) -> void:
	if beam_tier > 0:
		beam_timer -= delta
		if beam_timer <= 0.0:
			beam_tier = 0
			beam_timer = 0.0
			weapon_items = 0
			_show_banner(_t("RAYO BÁSICO", "BASIC BEAM"), COL_SKY, 0.8, 12)
		_update_weapon_label()

func _handle_movement(delta: float) -> void:
	var prev_p: Vector2 = player_pos
	var dir: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1.0

	# Soporte para mando Bluetooth / Gamepad (Stick izquierdo + D-Pad)
	if Input.get_connected_joypads().size() > 0:
		var jx: float = Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
		var jy: float = Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
		if absf(jx) > 0.22:
			dir.x += jx
		if absf(jy) > 0.22:
			dir.y += jy
		if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_LEFT):
			dir.x -= 1.0
		if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_RIGHT):
			dir.x += 1.0
		if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_UP):
			dir.y -= 1.0
		if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_DOWN):
			dir.y += 1.0

	if dir != Vector2.ZERO:
		_has_touch_target = false
		dir = dir.normalized()
		player_pos += dir * PLAYER_MOVE_SPEED * delta
		player_tilt = move_toward(player_tilt, dir.x, delta * 8.0)
	elif _has_touch_target:
		# Movimiento uniforme hacia el dedo/ratón a velocidad fija PLAYER_MOVE_SPEED
		var to_target: Vector2 = _target_touch_pos - player_pos
		if to_target.length() > 2.0:
			var step_dir: Vector2 = to_target.normalized()
			player_pos = player_pos.move_toward(_target_touch_pos, PLAYER_MOVE_SPEED * delta)
			player_tilt = move_toward(player_tilt, clampf(step_dir.x, -1.0, 1.0), delta * 8.0)
		else:

			player_tilt = move_toward(player_tilt, 0.0, delta * 6.0)
	else:
		player_tilt = move_toward(player_tilt, 0.0, delta * 6.0)

	_clamp_player()
	var inst_vel: Vector2 = (player_pos - prev_p) / maxf(delta, 0.001)
	player_vel = player_vel.lerp(inst_vel, clampf(delta * 12.0, 0.0, 1.0))

	if Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_SPACE):
		if graze_charge >= 100.0 and hyper_active_timer <= 0.0:
			_activate_hyper_beam()

func _clamp_player() -> void:
	player_pos.x = clampf(player_pos.x, play_min.x + 14.0, play_max.x - 14.0)
	player_pos.y = clampf(player_pos.y, play_min.y + 52.0, play_max.y - 20.0)
	if boss != null:
		var min_y: float = boss.pos.y + 42.0
		if player_pos.y < min_y:
			player_pos.y = min_y
		var b_diff: Vector2 = player_pos - boss.pos
		var b_dist: float = b_diff.length()
		if b_dist < 54.0:
			var push_dir: Vector2 = b_diff.normalized() if b_dist > 0.01 else Vector2.DOWN
			player_pos = boss.pos + push_dir * 54.0

func _handle_shooting(delta: float) -> void:
	if hyper_active_timer > 0.0 or level_intro_timer > 0.0:
		return
	fire_timer -= delta
	if fire_timer > 0.0:
		return

	match selected_ship:
		1:
			# Nave 1: Bolitas (0: básico -> 1: doble -> 2: triple -> 3: súper)
			match beam_tier:
				0:
					fire_timer = 0.16
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -12), Vector2(0, -470), COL_SKY, 3.0, 0))
				1:
					fire_timer = 0.13
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(-7, -10), Vector2(-22, -500), COL_SKY, 3.3, 0))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(7, -10), Vector2(22, -500), COL_SKY, 3.3, 0))
				2:
					fire_timer = 0.11
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(-10, -8), Vector2(-45, -520), COL_SKY, 3.4, 0))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -14), Vector2(0, -550), COL_VANILLA, 3.8, 0))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(10, -8), Vector2(45, -520), COL_SKY, 3.4, 0))
				_:
					fire_timer = 0.095
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(-12, -8), Vector2(-65, -540), COL_SKY, 3.6, 0))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -14), Vector2(0, -580), COL_VANILLA, 4.2, 0))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(12, -8), Vector2(65, -540), COL_SKY, 3.6, 0))
		2:
			# Nave 2: Láseres (0 -> 1 -> 2 -> 3)
			match beam_tier:
				0:
					fire_timer = 0.15
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -16), Vector2(0, -700), COL_PISTACHIO, 3.2, 1, 2.8))
				1:
					fire_timer = 0.12
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(-7, -14), Vector2(0, -740), COL_PISTACHIO, 4.0, 1, 3.8))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(7, -14), Vector2(0, -740), COL_PISTACHIO, 4.0, 1, 3.8))
				2:
					fire_timer = 0.10
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(-11, -12), Vector2(0, -780), COL_PISTACHIO, 4.2, 1, 4.5))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -18), Vector2(0, -820), COL_VANILLA, 5.0, 1, 5.5))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(11, -12), Vector2(0, -780), COL_PISTACHIO, 4.2, 1, 4.5))
				_:
					fire_timer = 0.085
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(-12, -12), Vector2(0, -820), COL_PISTACHIO, 4.8, 1, 5.2))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -18), Vector2(0, -860), COL_VANILLA, 5.8, 1, 6.2))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(12, -12), Vector2(0, -820), COL_PISTACHIO, 4.8, 1, 5.2))
		_:
			# Nave 3: Ondas semicirculares (0 -> 1 -> 2 -> 3)
			match beam_tier:
				0:
					fire_timer = 0.21
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -14), Vector2(0, -420), COL_APRICOT, 8.0, 2, 8.0))
				1:
					fire_timer = 0.17
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -14), Vector2(0, -445), COL_APRICOT, 10.0, 2, 10.0))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -8), Vector2(0, -410), COL_VANILLA, 6.0, 2, 6.0))
				2:
					fire_timer = 0.15
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -15), Vector2(0, -465), COL_VANILLA, 11.0, 2, 11.0))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(-8, -10), Vector2(-48, -440), COL_APRICOT, 8.5, 2, 8.5))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(8, -10), Vector2(48, -440), COL_APRICOT, 8.5, 2, 8.5))
				_:
					fire_timer = 0.135
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(0, -15), Vector2(0, -485), COL_VANILLA, 12.0, 2, 12.0))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(-9, -10), Vector2(-60, -455), COL_APRICOT, 9.5, 2, 9.5))
					player_bullets.append(PlayerBulletData.new(player_pos + Vector2(9, -10), Vector2(60, -455), COL_APRICOT, 9.5, 2, 9.5))

	RetroAudio.play_shot(selected_ship)

func _handle_level_and_spawning(delta: float) -> void:
	if level_intro_timer > 0.0:
		level_intro_timer -= delta
		return

	if boss != null:
		# Durante el Jefe Final siguen cayendo mejoras de rayo (doble/triple/super)
		boss_drop_timer -= delta
		if boss_drop_timer <= 0.0:
			boss_drop_timer = randf_range(7.0, 9.5)
			var drop_x: float = randf_range(play_min.x + 34.0, play_max.x - 34.0)
			powerups.append(PowerUpData.new(PowerUpType.WEAPON, Vector2(drop_x, play_min.y - 16.0)))
		return

	if boss_warning_timer > 0.0:
		boss_warning_timer -= delta
		# Alarma visual roja de peligro parpadeante
		alarm_flash.visible = true
		alarm_flash.color = Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.14 + 0.16 * absf(sin(elapsed_time * 12.0)))
		if boss_warning_timer <= 0.0:
			alarm_flash.visible = false
			_spawn_boss()
		return

	level_time_left = maxf(0.0, level_time_left - delta)
	if level_time_left <= 0.0:
		boss_warning_timer = 2.6
		var b_name: String = BOSS_NAMES[current_level - 1]
		_show_banner(_t("¡JEFE FINAL!\n%s", "FINAL BOSS\n%s") % b_name, COL_STRAWBERRY, 2.5, 22)
		RetroAudio.play_boss_warning()
		_add_shake(0.35)
		return

	# Premio Especial ondulante (2 a 3 veces por nivel mientras luchas contra enemigos)
	if specials_spawned_in_level < max_specials_per_level:
		special_spawn_timer -= delta
		if special_spawn_timer <= 0.0:
			specials_spawned_in_level += 1
			special_spawn_timer = randf_range(22.0, 28.0)
			var sx: float = randf_range(play_min.x + 48.0, play_max.x - 48.0)
			special_prizes.append(SpecialPrizeData.new(Vector2(sx, play_min.y - 18.0)))

	spawn_timer -= delta
	if spawn_timer <= 0.0:
		if current_level >= 4:
			var max_active: int = 6 if current_level <= 6 else (7 if current_level <= 9 else 8)
			if enemies.size() >= max_active:
				spawn_timer = 0.65
			else:
				var lvl_factor: float = float(current_level - 1) / float(MAX_LEVELS - 1)
				var tac_prof: Dictionary = LevelTactics.get_level_profile(current_level)
				spawn_timer = lerpf(1.50, 0.92, lvl_factor) * float(tac_prof["wave_cd_mult"]) * _get_diff_spawn_mult()
				_spawn_wave_by_role()
		else:
			var lvl_factor: float = float(current_level - 1) / float(MAX_LEVELS - 1)
			var tac_prof: Dictionary = LevelTactics.get_level_profile(current_level)
			spawn_timer = lerpf(1.50, 0.92, lvl_factor) * float(tac_prof["wave_cd_mult"]) * _get_diff_spawn_mult()
			_spawn_wave_by_role()

	meteor_spawn_timer -= delta
	if meteor_spawn_timer <= 0.0:
		meteor_spawn_timer = randf_range(3.2, 5.2)
		_spawn_meteor()

func _spawn_wave_by_role() -> void:
	var fort_count: int = 0
	for en in enemies:
		if en.type == EnemyType.FORTRESS:
			fort_count += 1
	var formation: int = LevelTactics.pick_formation(current_level)
	var entries: Array[Dictionary] = LevelTactics.build_formation_spawns(formation, play_min, play_max, current_level, fort_count)
	for entry in entries:
		var etype: EnemyType = int(entry["type"]) as EnemyType
		_spawn_enemy(etype, entry["pos"] as Vector2, int(entry["from_side"]))
		var spawned: EnemyData = enemies[enemies.size() - 1]
		spawned.ai_flags = int(entry["ai_flags"])
		spawned.formation_id = int(entry["formation_id"])
		spawned.target_x = float(entry["target_x"])
		var fdelay: float = float(entry["fire_delay"])
		if fdelay > 0.0:
			spawned.fire_timer = fdelay * _get_diff_fire_cd_mult() * _get_late_fire_cd_mult()

func _spawn_enemy(etype: EnemyType, start_pos: Vector2, from_side: int = 0) -> void:
	var e: EnemyData = EnemyData.new()
	e.type = etype
	e.pos = start_pos
	e.from_side = from_side
	e.phase = randf() * TAU
	var lvl_hp: int = current_level - 1
	var lvl_spd: float = float(current_level - 1) * 10.0

	match etype:
		EnemyType.PAWN:
			e.hp = 1 + int(lvl_hp / 2)
			e.speed = randf_range(90.0, 120.0) + lvl_spd
			e.fire_cd = 1.6
		EnemyType.KAMIKAZE:
			e.hp = 2 + int(lvl_hp / 3)
			e.speed = 95.0 + lvl_spd
			e.fire_cd = 99.0
		EnemyType.FORTRESS:
			e.hp = 12 + lvl_hp * 4
			e.speed = 55.0
			e.fire_cd = maxf(0.85, 1.4 - float(lvl_hp) * 0.08)
		EnemyType.SQUAD:
			e.hp = 1 + int(lvl_hp / 3)
			e.speed = 115.0 + lvl_spd
			e.fire_cd = 1.8
			if from_side != 0:
				e.vel = Vector2(float(-from_side) * e.speed * 0.85, e.speed * 0.35)
		EnemyType.DASHER:
			e.hp = 2 + int(lvl_hp / 2)
			e.speed = 230.0 + lvl_spd
			e.fire_cd = 0.7
		EnemyType.SNIPER:
			e.hp = 3 + int(lvl_hp / 2)
			e.speed = 70.0
			e.fire_cd = maxf(1.0, 1.7 - float(lvl_hp) * 0.1)

	e.hp = maxi(1, int(round(float(e.hp) * _get_diff_hp_mult())))
	e.fire_cd *= _get_diff_fire_cd_mult() * _get_late_fire_cd_mult()
	e.fire_timer = randf_range(0.35, e.fire_cd)
	e.hyper_cd = randf_range(3.0, 6.2)
	enemies.append(e)

func _clear_boss_rig() -> void:
	if boss_explosion != null and is_instance_valid(boss_explosion):
		boss_explosion.queue_free()
	boss_explosion = null
	if boss_rig != null and is_instance_valid(boss_rig):
		boss_rig.queue_free()
	boss_rig = null

func _spawn_boss() -> void:
	boss = BossData.new()
	RetroAudio.play_boss_charge()
	boss.level = current_level
	boss.pos = Vector2((play_min.x + play_max.x) * 0.5, play_min.y - 48.0)
	boss.target_pos = Vector2((play_min.x + play_max.x) * 0.5, play_min.y + 100.0)
	# Jefes imponentes con mucha resistencia incluso contra Rayo Super
	boss.max_hp = maxi(100, int(round(float(650 + (current_level - 1) * 165) * _get_diff_hp_mult())))
	boss.hp = boss.max_hp
	boss.fire_timer = 1.0
	if current_level < MAX_LEVELS:
		boss.special_cooldown = 3.2

	_clear_boss_rig()
	boss_rig = BossRig.new()
	boss_rig.setup(current_level, LEVEL_COLORS[current_level - 1])
	boss_rig.position = boss.pos
	if playfield:
		playfield.add_child(boss_rig)

	var b_name: String = BOSS_NAMES[current_level - 1]
	boss_name_label.text = "FINAL BOSS: %s" % b_name
	boss_bar.max_value = boss.max_hp
	boss_bar.value = boss.hp
	boss_box.visible = false

func _pick_boss_waypoint() -> void:
	if boss != null and boss.level < MAX_LEVELS:
		var wp: Dictionary = BossProfiles.pick_waypoint(boss.level, boss.pos, player_pos, play_min, play_max, boss.phase2_triggered, boss.move_step)
		boss.move_step += 1
		boss.target_pos = wp["target"] as Vector2
		boss.move_speed = float(wp["speed"])
		boss.move_timer = float(wp["timer"])
		return
	var x: float = randf_range(play_min.x + 44.0, play_max.x - 44.0)
	var y: float = randf_range(play_min.y + 68.0, play_min.y + 165.0)
	boss.target_pos = Vector2(x, y)
	# Personalidad impredecible: alterna entre embestidas rápidas y flotación táctica
	var is_dash: bool = randf() < 0.42
	boss.move_speed = (185.0 + float(boss.level) * 14.0) if is_dash else (58.0 + float(boss.level) * 6.0)
	boss.move_timer = randf_range(0.55, 1.25)

func _update_boss(delta: float) -> void:
	if boss == null:
		return

	boss.flash = maxf(0.0, boss.flash - delta * 8.0)

	if not boss.entered:
		boss.pos = boss.pos.move_toward(boss.target_pos, 75.0 * delta)
		if boss.pos.distance_to(boss.target_pos) < 4.0:
			boss.entered = true
			_pick_boss_waypoint()
	else:
		if boss.level == MAX_LEVELS and boss.hyper_beam_timer > 0.0:
			if boss.special_lock_timer > 0.0:
				boss.special_lock_timer = maxf(0.0, boss.special_lock_timer - delta)
			# Desplazamiento lateral suave dejando espacio del ancho de la nave en cada extremo
			var edge_pad7: float = BOSS7_BEAM_OUTER_REACH + BOSS7_BEAM_SAFE_MARGIN
			var min_bx7: float = play_min.x + edge_pad7
			var max_bx7: float = play_max.x - edge_pad7
			boss.pos.x += boss.sweep_dir * BOSS7_BEAM_MOVE_SPEED * delta
			if boss.pos.x <= min_bx7:
				boss.pos.x = min_bx7
				boss.sweep_dir = 1.0
			elif boss.pos.x >= max_bx7:
				boss.pos.x = max_bx7
				boss.sweep_dir = -1.0
		elif boss.special_lock_timer > 0.0:
			boss.special_lock_timer = maxf(0.0, boss.special_lock_timer - delta)
		else:
			boss.move_timer -= delta
			if boss.move_timer <= 0.0 or boss.pos.distance_to(boss.target_pos) < 10.0:
				_pick_boss_waypoint()
			var organic_sway: Vector2 = Vector2(sin(elapsed_time * 2.2) * 18.0, cos(elapsed_time * 3.1) * 9.0)
			var smooth_rate: float = clampf((boss.move_speed / 48.0) * delta, 0.0, 0.25)
			boss.pos = boss.pos.lerp(boss.target_pos + organic_sway, smooth_rate)
			boss.pos.x = clampf(boss.pos.x, play_min.x + 54.0, play_max.x - 54.0)
			boss.pos.y = clampf(boss.pos.y, play_min.y + 74.0, play_min.y + 150.0)

		boss.fire_timer -= delta
		if boss.fire_timer <= 0.0:
			_fire_boss_pattern()

		# Jefes 1 al 10: Transición a Fase 2 (<50% HP) y sistema unificado de Hyper-Rayos personalizados
		if boss.level < MAX_LEVELS:
			if not boss.phase2_triggered and boss.hp <= int(boss.max_hp * 0.50):
				boss.phase2_triggered = true
				var p2_pal: Dictionary = _get_boss_palette(boss.level)
				_spawn_explosion(boss.pos, p2_pal["primary"], 22, 190.0, 0.45, 5.0)
				_spawn_explosion(boss.pos, p2_pal["complement"], 12, 140.0, 0.35, 3.5)
				RetroAudio.play_boss_charge()
				Haptics.pulse_light()
				_add_shake(0.38)

			if boss.special_cooldown > 0.0:
				boss.special_cooldown = maxf(0.0, boss.special_cooldown - delta)

			var bprof: Dictionary = BossProfiles.get_profile(boss.level)
			if boss.hyper_beam_timer > 0.0:
				boss.hyper_beam_timer = maxf(0.0, boss.hyper_beam_timer - delta)
				var elapsed_b: float = maxf(0.0, boss.hyper_total_beam - boss.hyper_beam_timer)
				var segs: Array[Dictionary] = BossProfiles.compute_hyper_segments(
					boss.level, boss.pos, boss.target_pos, play_min, play_max,
					elapsed_b, boss.hyper_total_beam, boss.sweep_dir, boss.phase2_triggered, false
				)
				# Efectos a mitad del rayo para jefes específicos
				if not boss.hyper_mid_triggered and elapsed_b >= boss.hyper_total_beam * 0.50:
					boss.hyper_mid_triggered = true
					if boss.level == 4 and boss.phase2_triggered:
						for mx4 in [-32.0, 32.0]:
							enemy_bullets.append(BulletData.new(boss.pos + Vector2(mx4, 22.0), Vector2(0.0, 140.0), 10.5, 0, 1.05))
					elif boss.level == 8:
						for ang8 in [-0.75, 0.75]:
							var r8: float = PI * 0.5 + ang8
							var vb8 := BulletData.new(boss.pos + Vector2(0.0, 20.0), Vector2(cos(r8), sin(r8)) * 170.0, 6.2, 2)
							vb8.wave_amp = 48.0
							enemy_bullets.append(vb8)
				if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0:
					for seg in segs:
						var s_orig: Vector2 = seg["origin"] as Vector2
						var s_dir: Vector2 = seg["dir"] as Vector2
						var s_len: float = float(seg["length"])
						var s_hw: float = float(seg["hw"])
						var to_p: Vector2 = player_pos - s_orig
						var proj: float = to_p.dot(s_dir)
						if proj > 0.0 and proj <= s_len and (to_p - s_dir * proj).length() <= s_hw:
							_damage_player()
							break
				if boss.hyper_beam_timer <= 0.0 and boss.hyper_retarget_left > 0:
					boss.hyper_retarget_left -= 1
					boss.target_pos = player_pos
					boss.hyper_total_warn = 0.45
					boss.hyper_warn_timer = 0.45
					boss.special_lock_timer = 0.45 + boss.hyper_total_beam + 0.15
					boss.fire_timer = boss.special_lock_timer + 0.25
					RetroAudio.play_boss_warning()
			elif boss.hyper_warn_timer > 0.0:
				if bool(bprof["center_on_warn"]):
					var center_xb: float = (play_min.x + play_max.x) * 0.5
					boss.pos.x = lerpf(boss.pos.x, center_xb, clampf(4.5 * delta, 0.0, 1.0))
				boss.hyper_warn_timer -= delta
				if boss.hyper_warn_timer <= 0.0:
					boss.hyper_warn_timer = 0.0
					boss.hyper_beam_timer = boss.hyper_total_beam
					boss.hyper_mid_triggered = false
					RetroAudio.play_boss_beam()
					RetroAudio.play_hyper_beam(2)
					_add_shake(0.38)
					var launch_o: Vector2 = boss.pos + Vector2(0.0, 20.0)
					match boss.level:
						1:
							for ang1 in [-0.72, 0.72]:
								var r1: float = PI * 0.5 + ang1
								enemy_bullets.append(BulletData.new(launch_o, Vector2(cos(r1), sin(r1)) * 185.0, 6.0, 2))
						2:
							for hx2 in [-26.0, 26.0]:
								var hp2: Vector2 = boss.pos + Vector2(hx2, 18.0)
								var hd2: Vector2 = (player_pos - hp2).normalized()
								enemy_bullets.append(BulletData.new(hp2, hd2 * 135.0, 5.5, 0, 0.0, 0.0, 0.0, 2.4))
						6:
							for ang6 in [-0.88, -0.46, 0.46, 0.88]:
								var r6: float = PI * 0.5 + ang6
								enemy_bullets.append(BulletData.new(launch_o, Vector2(cos(r6), sin(r6)) * 195.0, 7.2, 3))
						10:
							for ang10 in [-0.85, -0.45, 0.45, 0.85]:
								var r10: float = PI * 0.5 + ang10
								enemy_bullets.append(BulletData.new(launch_o, Vector2(cos(r10), sin(r10)) * 185.0, 6.0, 3))

		# Jefe Final 11 (Omega-Core): ráfagas de 10 balas por cada lado + 2 variantes de hyper-láser
		if boss.level == MAX_LEVELS:
			# Ráfaga semicircular (en onda: reloj 8, 7, 6, 5, 4) de 10 balas desde cada cañón lateral
			if boss.burst_shots_left > 0:
				boss.burst_timer -= delta
				if boss.burst_timer <= 0.0:
					boss.burst_timer = BOSS7_BURST_INTERVAL
					var shot_idx: int = BOSS7_BURST_COUNT - boss.burst_shots_left
					var t_arc: float = float(shot_idx) / float(maxi(1, BOSS7_BURST_COUNT - 1))
					# Izquierda barre 8->7->6->5->4 (150°->30°); derecha en espejo 4->5->6->7->8 (30°->150°)
					var left_ang: float = lerpf(deg_to_rad(150.0), deg_to_rad(30.0), t_arc)
					var right_ang: float = lerpf(deg_to_rad(30.0), deg_to_rad(150.0), t_arc)
					enemy_bullets.append(BulletData.new(boss.pos + Vector2(-34.0, 24.0), Vector2(cos(left_ang), sin(left_ang)) * 185.0, 5.2, 0))
					enemy_bullets.append(BulletData.new(boss.pos + Vector2(34.0, 24.0), Vector2(cos(right_ang), sin(right_ang)) * 185.0, 5.2, 0))
					if boss_rig != null and boss.burst_shots_left % 3 == 1:
						boss_rig.trigger_recoil()
					boss.burst_shots_left -= 1

			var b_offs: Array[float] = [-30.0, 30.0]
			if boss.hyper_beam_timer > 0.0:
				boss.hyper_beam_timer = maxf(0.0, boss.hyper_beam_timer - delta)
				for side_x in b_offs:
					var bx: float = boss.pos.x + side_x
					if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and player_pos.y > boss.pos.y + 8.0 and absf(player_pos.x - bx) <= 13.0:
						_damage_player()
						break
			elif boss.hyper_warn_timer > 0.0:
				if boss.hyper_variant == 0:
					var edge_pad7_w: float = BOSS7_BEAM_OUTER_REACH + BOSS7_BEAM_SAFE_MARGIN
					var target_x7: float = clampf(boss.pos.x, play_min.x + edge_pad7_w, play_max.x - edge_pad7_w)
					boss.pos.x = move_toward(boss.pos.x, target_x7, 90.0 * delta)
				boss.hyper_warn_timer -= delta
				if boss.hyper_warn_timer <= 0.0:
					boss.hyper_warn_timer = 0.0
					if boss.hyper_variant == 1:
						_spawn_boss7_clock_lasers()
						boss.fire_timer = 2.6
						RetroAudio.play_clock_laser_fire()
					else:
						boss.hyper_beam_timer = 3.0
						RetroAudio.play_boss_beam()
						RetroAudio.play_hyper_beam(2)
					_add_shake(0.4)
			elif boss.special_beams_left > 0 and bouncing_lasers.is_empty():
				boss.special_cooldown -= delta
				if boss.special_cooldown <= 0.0:
					boss.special_beams_left -= 1
					boss.hyper_variant = boss.next_hyper_variant
					boss.next_hyper_variant = (boss.next_hyper_variant + 1) % 2
					boss.special_cooldown = 30.0
					boss.sweep_dir = -1.0 if boss.pos.x > (play_min.x + play_max.x) * 0.5 else 1.0
					boss.hyper_warn_timer = BOSS7_CLOCK_WARN_DURATION if boss.hyper_variant == 1 else 1.25
					RetroAudio.play_boss_warning()

	if boss_rig != null:
		boss_rig.position = boss.pos
		boss_rig.boss6_warn = boss.hyper_warn_timer
		boss_rig.boss6_beam = boss.hyper_beam_timer
		var hp_r: float = float(boss.hp) / float(maxi(1, boss.max_hp))
		if hp_r < 0.70 and randf() < (0.22 + (0.70 - hp_r) * 0.65):
			var bpal: Dictionary = _get_boss_palette(boss.level)
			var sp_pos: Vector2 = boss.pos + Vector2(randf_range(-26.0, 26.0), randf_range(-18.0, 18.0))
			var sp_col: Color = bpal["complement"] if randf() > 0.45 else bpal["secondary"]
			_spawn_explosion(sp_pos, sp_col, 4, 145.0, 0.34, 4.0)
		var chg_r: float = clampf(1.0 - (boss.fire_timer / 0.35), 0.0, 1.0) if boss.entered else 0.0
		boss_rig.update_rig(delta, player_pos, hp_r, chg_r, boss.flash)

	# Incluso el rayo nivel 3 causa mínimo daño (1 por impacto) para que el jefe sea imponente
	for b_idx in range(player_bullets.size() - 1, -1, -1):
		var pb: PlayerBulletData = player_bullets[b_idx]
		if absf(pb.pos.x - boss.pos.x) <= 51.0 + pb.hit_radius and absf(pb.pos.y - boss.pos.y) <= 33.0 + pb.hit_radius * 0.5:
			player_bullets.remove_at(b_idx)
			boss.hp -= 1
			boss.flash = 0.55
			boss_bar.value = boss.hp
			add_score(10)
			if boss.hp <= 0:
				_defeat_boss()
				return

	if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and boss.pos.distance_to(player_pos) <= 43.0 + PLAYER_HIT_RADIUS:
		_damage_player()

func _is_boss_hyper_active() -> bool:
	if boss == null:
		return false
	return boss.hyper_warn_timer > 0.0 or boss.hyper_beam_timer > 0.0 or not bouncing_lasers.is_empty()

func _trigger_boss_special() -> void:
	if boss == null:
		return
	if _is_boss_hyper_active():
		return
	var origin: Vector2 = boss.pos + Vector2(0, 20.0)
	if boss_rig != null:
		boss_rig.trigger_recoil()

	if boss.level < MAX_LEVELS:
		if boss.special_cooldown <= 0.0:
			var prof: Dictionary = BossProfiles.get_profile(boss.level)
			var w_dur: float = float(prof["warn_dur"])
			var b_dur: float = float(prof["beam_dur"])
			boss.special_cooldown = float(prof["cooldown"]) * (0.82 if boss.phase2_triggered else 1.0)
			boss.hyper_total_warn = w_dur
			boss.hyper_total_beam = b_dur
			boss.hyper_warn_timer = w_dur
			boss.special_lock_timer = w_dur + b_dur + 0.15
			boss.fire_timer = w_dur + b_dur + 0.35
			boss.sweep_dir = -1.0 if randf() < 0.6 else 1.0
			boss.hyper_retarget_left = 1 if (bool(prof["retarget_p2"]) and boss.phase2_triggered) else 0
			if boss.level == 10:
				boss.target_pos = player_pos
			RetroAudio.play_boss_warning()
			return
		# Si el Hyper-Rayo está en enfriamiento, ejecuta un ataque especial secundario propio
		RetroAudio.play_boss_shot()
		match boss.level:
			4:
				enemy_bullets.append(BulletData.new(origin, Vector2(0.0, 145.0), 12.0, 0, 1.15))
				_add_shake(0.35)
			7:
				for sx7 in [-26.0, 26.0]:
					enemy_bullets.append(BulletData.new(boss.pos + Vector2(sx7, 20.0), Vector2(0.0, 150.0), 10.0, 0, 0.95))
				_add_shake(0.3)
			_:
				for ang_s in [-0.75, 0.0, 0.75]:
					var b_ang: float = PI * 0.5 + ang_s
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(b_ang), sin(b_ang)) * 195.0, 6.5, 3))
		return

	# Jefe Final 11 (Omega-Core): Intacto — Alterna entre 2 hiper-láseres rectos y 6 láminas láser rebotantes
	RetroAudio.play_boss_shot()
	boss.hyper_variant = boss.next_hyper_variant
	boss.next_hyper_variant = (boss.next_hyper_variant + 1) % 2
	if boss.hyper_variant == 1:
		boss.special_lock_timer = BOSS7_CLOCK_WARN_DURATION + 0.15
		boss.hyper_warn_timer = BOSS7_CLOCK_WARN_DURATION
		boss.fire_timer = 2.6
		RetroAudio.play_boss_warning()
	else:
		boss.special_lock_timer = 2.85
		boss.hyper_warn_timer = 0.85
		boss.fire_timer = 3.0
		boss.sweep_dir = -1.0 if boss.pos.x > (play_min.x + play_max.x) * 0.5 else 1.0
		RetroAudio.play_boss_warning()
		for ang_off in [-0.85, -0.40, 0.40, 0.85]:
			var o_ang: float = PI * 0.5 + ang_off
			enemy_bullets.append(BulletData.new(origin, Vector2(cos(o_ang), sin(o_ang)) * 195.0, 8.5, 4))

func _fire_boss_pattern() -> void:
	if not _is_boss_hyper_active() and boss.special_lock_timer <= 0.0 and randf() < (0.34 if boss.level < MAX_LEVELS else 0.28):
		_trigger_boss_special()
		if boss.special_lock_timer > 0.0:
			return
	var low_hp: bool = boss.hp <= int(boss.max_hp * 0.45)
	boss.pattern_step = (boss.pattern_step + 1) % 3
	var origin: Vector2 = boss.pos + Vector2(0, 20.0)
	var spd_mult: float = 1.0 + float(boss.level - 1) * (0.065 if boss.level >= 4 else 0.08)
	var base_cd: float = maxf(0.60, 0.98 - float(boss.level - 1) * 0.045) * _get_diff_fire_cd_mult()
	if boss.level >= 4:
		base_cd *= 1.12
	boss.fire_timer = (base_cd * 0.74) if low_hp else base_cd
	if boss_rig != null:
		boss_rig.trigger_recoil()
	RetroAudio.play_boss_shot()

	match boss.level:
		1:
			# Jefe 1 (Zyrax): Abanico ácido, lluvia alterna o bolas rebotantes
			if boss.pattern_step == 0:
				_spawn_fan(origin, (player_pos - origin).angle(), 4 if low_hp else 3, 0.22, 165.0)
			elif boss.pattern_step == 1:
				for x_off in [-30, -10, 10, 30]:
					enemy_bullets.append(BulletData.new(boss.pos + Vector2(x_off, 18), Vector2(0, 180.0)))
			else:
				for ang_off in [-0.85, 0.0, 0.85]:
					var b_ang: float = PI * 0.5 + ang_off
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(b_ang), sin(b_ang)) * 215.0, 6.5, 3))
		2:
			# Jefe 2 (Kragor): Fuego cruzado en X, triple cañón de hombros u orbes de plasma
			if boss.pattern_step == 0:
				for ang_deg in [42.0, 72.0, 108.0, 138.0]:
					var rad: float = deg_to_rad(ang_deg)
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(rad), sin(rad)) * 170.0))
			elif boss.pattern_step == 1:
				for ox in [-26, 0, 26]:
					var p: Vector2 = boss.pos + Vector2(ox, 16)
					var ang: float = (player_pos - p).angle()
					enemy_bullets.append(BulletData.new(p, Vector2(cos(ang), sin(ang)) * 195.0))
			else:
				for ang_off in [-0.42, 0.0, 0.42]:
					var p_ang: float = PI * 0.5 + ang_off
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(p_ang), sin(p_ang)) * 140.0, 10.5))
		3:
			# Jefe 3 (Crion): Espiral criogénica, abanico + lanzas laterales o anillo congelado
			if boss.pattern_step == 0:
				_spawn_ring(origin, 10, elapsed_time * 1.8, 155.0)
			elif boss.pattern_step == 1:
				_spawn_fan(origin, (player_pos - origin).angle(), 5, 0.16, 195.0)
				for mx in [-36.0, 36.0]:
					var m_pos: Vector2 = boss.pos + Vector2(mx, 14.0)
					var m_ang: float = (player_pos - m_pos).angle()
					var dart3 := BulletData.new(m_pos, Vector2(cos(m_ang), sin(m_ang)) * 215.0, 5.2)
					dart3.style = 1
					enemy_bullets.append(dart3)
			else:
				var c_start: int = enemy_bullets.size()
				_spawn_ring(origin, 8, elapsed_time * 0.9, 175.0)
				for ci in range(c_start, enemy_bullets.size()):
					enemy_bullets[ci].freeze_timer = 0.35
		4:
			# Jefe 4 (Vulkan): Barrido en onda de lava, bomba magma fragmentable o escolta kamikaze
			if boss.pattern_step == 1:
				enemy_bullets.append(BulletData.new(origin, Vector2(0.0, 145.0), 12.0, 0, 1.15))
				_add_shake(0.28)
			else:
				var sweep_ang: float = PI * 0.5 + sin(elapsed_time * 3.0) * 0.55
				_spawn_fan(origin, sweep_ang, 5, 0.15, 160.0 * spd_mult)
				if boss.pattern_step == 0 and enemies.size() < 2:
					_spawn_enemy(EnemyType.KAMIKAZE, boss.pos + Vector2(randf_range(-26, 26), 24))
		5:
			# Jefe 5 (Unit-09): Muro de energía con hueco móvil, anillo táctico o ráfaga predictiva
			if boss.pattern_step == 0:
				var gap_idx: int = randi() % 6
				var span: float = (play_max.x - play_min.x) - 40.0
				for k in range(6):
					if k != gap_idx:
						var bx: float = play_min.x + 20.0 + (float(k) / 5.0) * span
						enemy_bullets.append(BulletData.new(Vector2(bx, boss.pos.y + 18), Vector2(0, 185.0)))
			elif boss.pattern_step == 1:
				_spawn_ring(origin, 12, elapsed_time * 0.9, 150.0 * spd_mult)
			else:
				for sx5 in [-32.0, 32.0]:
					var p5: Vector2 = boss.pos + Vector2(sx5, 16.0)
					var a5: float = _aim_toward_player(p5, 230.0, true)
					var d5 := BulletData.new(p5, Vector2(cos(a5), sin(a5)) * 230.0, 5.0)
					d5.style = 1
					enemy_bullets.append(d5)
		6:
			# Jefe 6 (Drakor): Andanada de babor/estribor, salva en X rebotante o barrido corsario
			if boss.pattern_step == 0:
				for cx in [-32.0, 32.0]:
					var c_pos: Vector2 = boss.pos + Vector2(cx, 10.0)
					_spawn_fan(c_pos, (player_pos - c_pos).angle(), 3, 0.20, 195.0)
			elif boss.pattern_step == 1:
				for ang_off in [-0.92, -0.52, -0.18, 0.18, 0.52, 0.92]:
					var d_ang: float = PI * 0.5 + ang_off
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(d_ang), sin(d_ang)) * 195.0, 7.2, 3))
			else:
				_spawn_fan(origin, PI * 0.5 + (-0.35 if int(elapsed_time) % 2 == 0 else 0.35), 4, 0.16, 185.0)
				if enemies.size() < 2:
					_spawn_enemy(EnemyType.KAMIKAZE, Vector2(randf_range(play_min.x + 30.0, play_max.x - 30.0), play_min.y - 16.0))
		7:
			# Jefe 7 (Taron): Plumas solares apuntadas, lluvia incendiaria alar o doble bomba solar
			if boss.pattern_step == 0:
				_spawn_fan(origin, _aim_toward_player(origin, 200.0, true), 4 if low_hp else 3, 0.18, 195.0)
			elif boss.pattern_step == 1:
				for wx in [-38.0, -22.0, 22.0, 38.0]:
					enemy_bullets.append(BulletData.new(boss.pos + Vector2(wx, 14.0), Vector2(wx * 1.4, 180.0), 5.8))
			else:
				for sx7 in [-26.0, 26.0]:
					enemy_bullets.append(BulletData.new(boss.pos + Vector2(sx7, 20.0), Vector2(0.0, 150.0), 10.0, 0, 0.95))
		8:
			# Jefe 8 (Vylan): Anillo ácido ondulante, pinzas laterales o despliegue de enjambre
			if boss.pattern_step == 0:
				var v_start: int = enemy_bullets.size()
				_spawn_ring(origin, 10, elapsed_time * 1.3, 148.0 * spd_mult)
				for vi in range(v_start, enemy_bullets.size()):
					enemy_bullets[vi].wave_amp = 46.0
			elif boss.pattern_step == 1:
				_spawn_fan(boss.pos + Vector2(-34, 14), _aim_toward_player(origin, 180.0, true), 3, 0.20, 175.0)
				_spawn_fan(boss.pos + Vector2(34, 14), _aim_toward_player(origin, 180.0, true), 3, 0.20, 175.0)
			else:
				for ang_off in [-0.85, -0.42, 0.0, 0.42, 0.85]:
					var v_ang: float = PI * 0.5 + ang_off
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(v_ang), sin(v_ang)) * 180.0, 6.5, 3))
				if enemies.size() < 2:
					_spawn_enemy(EnemyType.KAMIKAZE, boss.pos + Vector2(randf_range(-28, 28), 22))
		9:
			# Jefe 9 (Krysthal): Anillo prismático contrarrotatorio, 4 gemas precisas o ráfaga diamante
			if boss.pattern_step == 0:
				_spawn_ring(origin, 12, -elapsed_time * 1.5, 155.0 * spd_mult)
			elif boss.pattern_step == 1:
				for gx in [-42.0, -24.0, 24.0, 42.0]:
					var g_pos: Vector2 = boss.pos + Vector2(gx, 12.0)
					var g_ang: float = _aim_toward_player(g_pos, 225.0, true)
					var gd := BulletData.new(g_pos, Vector2(cos(g_ang), sin(g_ang)) * 225.0, 5.2)
					gd.style = 1
					enemy_bullets.append(gd)
			else:
				for ang_k in [-0.36, -0.12, 0.12, 0.36]:
					var rk: float = _aim_toward_player(origin, 195.0, false) + ang_k
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(rk), sin(rk)) * 195.0, 6.0, 1))
		10:
			# Jefe 10 (Zoltar): Abanicos asimétricos, orbes psíquicos congelados o anillo inverso
			boss.fire_timer = (0.85 if low_hp else 1.10) * _get_diff_fire_cd_mult() * 1.12
			if boss.pattern_step == 0:
				_spawn_fan(boss.pos + Vector2(-28, 16), PI * 0.44, 3, 0.20, 165.0)
				_spawn_fan(boss.pos + Vector2(28, 16), PI * 0.56, 3, 0.20, 165.0)
			elif boss.pattern_step == 1:
				var z_start: int = enemy_bullets.size()
				_spawn_fan(origin, _aim_toward_player(origin, 185.0, true), 5, 0.24, 185.0)
				for zi in range(z_start, enemy_bullets.size()):
					enemy_bullets[zi].freeze_timer = 0.36
			else:
				_spawn_ring(origin, 9, -elapsed_time * 1.4, 140.0)
		_:
			# Jefe Final 11 (Omega Eclipse): Disparos simples aliviados ~10% + ráfagas de 10 balas por lado
			boss.fire_timer = (0.99 if low_hp else 1.32) * _get_diff_fire_cd_mult()
			if boss.pattern_step == 0:
				_spawn_ring(origin, 10, elapsed_time * 2.0, 135.0 * spd_mult)
				if enemies.size() < 2:
					_spawn_enemy(EnemyType.KAMIKAZE, Vector2(randf_range(play_min.x + 30.0, play_max.x - 30.0), play_min.y - 16.0))
			elif boss.pattern_step == 1:
				if boss.burst_shots_left <= 0:
					boss.burst_shots_left = BOSS7_BURST_COUNT
					boss.burst_timer = 0.0
			else:
				_spawn_fan(origin, (player_pos - origin).angle(), 3, 0.20, 185.0)

func _spawn_fan(origin: Vector2, base_ang: float, count: int, step_rad: float, spd: float) -> void:
	count = _get_diff_pattern_count(count)
	for k in range(count):
		var ang: float = base_ang + (float(k) - float(count - 1) * 0.5) * step_rad
		enemy_bullets.append(BulletData.new(origin, Vector2(cos(ang), sin(ang)) * spd))

func _spawn_ring(origin: Vector2, count: int, offset_ang: float, spd: float) -> void:
	count = _get_diff_pattern_count(count)
	for k in range(count):
		var ang: float = (TAU / float(count)) * float(k) + offset_ang
		enemy_bullets.append(BulletData.new(origin, Vector2(cos(ang), sin(ang)) * spd))

func _get_diff_pattern_count(base_count: int) -> int:
	if difficulty_level == 0:
		return maxi(2, int(ceil(float(base_count) * 0.68)))
	if difficulty_level == 2:
		return maxi(base_count, int(ceil(float(base_count) * 1.30)))
	return base_count

func _defeat_boss() -> void:
	var b_pos: Vector2 = boss.pos
	enemy_bullets.clear()
	enemies.clear()
	meteors.clear()
	meteor_fx.clear()
	meteor_spawn_timer = 3.5
	player_bullets.clear()
	powerups.clear()
	special_prizes.clear()
	nova_waves.clear()
	hyper_active_timer = 0.0

	add_score(2000 * current_level)
	magma_blasts.clear()
	bouncing_lasers.clear()
	boss.hyper_warn_timer = 0.0
	boss.hyper_beam_timer = 0.0
	boss_box.visible = false
	banner_label.visible = false
	is_active = false
	is_boss_dying = true
	boss_death_timer = BossExplosion.DURATION

	boss_explosion = BossExplosion.new()
	playfield.add_child(boss_explosion)
	boss_explosion.setup(self, boss_rig, boss.level, b_pos, _get_boss_palette(boss.level))

	Haptics.pulse_heavy()
	_update_hud()

func _start_victory_flyout() -> void:
	is_victory_flyout = true
	flyout_timer = 2.0
	flyout_speed = 80.0
	_show_banner(_t("¡FELICITACIONES!\nHAS TERMINADO\nEL NIVEL %d", "CONGRATULATIONS!\nLEVEL %d\nCOMPLETE") % current_level, COL_PISTACHIO, 2.2, 14)
	RetroAudio.play_insert_jingle()

func _show_galaxy_map() -> void:
	is_galaxy_map = true
	galaxy_map_timer = 0.0
	galaxy_map_dimmer.visible = true
	if RetroAudio.hyper_player and RetroAudio.hyper_player.playing:
		RetroAudio.hyper_player.stop()
	RetroAudio.play_cartridge_music("res://assets/music/map.mp3", true)
	var next_lvl: int = current_level + 1
	map_status_label.text = _t("MISIÓN %d COMPLETADA\nRUMBO A MISIÓN %d: %s", "MISSION %d COMPLETE\nHEADING TO MISSION %d: %s") % [current_level, next_lvl, _get_level_name(next_lvl)]
	if map_canvas:
		map_canvas.queue_redraw()

func _on_next_mission_pressed() -> void:
	if not is_galaxy_map:
		return
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	is_galaxy_map = false
	galaxy_map_dimmer.visible = false
	is_active = true
	_start_level(current_level + 1)

func _on_map_canvas_draw() -> void:
	if not map_canvas:
		return
	var w: float = map_canvas.size.x
	var h: float = map_canvas.size.y
	if w <= 0.0 or h <= 0.0:
		return

	map_canvas.draw_rect(Rect2(0, 0, w, h), COL_OCEAN)
	map_canvas.draw_rect(Rect2(0, 0, w, h), Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.45), false, 1.0)

	# Estrellas de fondo del mapa
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 777
	for i in range(30):
		map_canvas.draw_rect(Rect2(rng.randf_range(4, w - 4), rng.randf_range(4, h - 4), 2, 2), Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.4))

	# Coordenadas en espiral hacia el centro (Nivel 11 = villano final en el centro)
	var center := Vector2(0.50, 0.50)
	var start_ang: float = deg_to_rad(145.0)
	var total_sweep: float = 1.85 * TAU
	var max_rx: float = 0.40
	var max_ry: float = 0.39
	var pts: Array[Vector2] = []
	for i in range(MAX_LEVELS):
		var u: float = float(i) / float(MAX_LEVELS - 1)
		var ang: float = start_ang + u * total_sweep
		var rad_scale: float = pow(1.0 - u, 0.85)
		pts.append(center + Vector2(cos(ang) * max_rx * rad_scale, sin(ang) * max_ry * rad_scale))

	# Rutas suaves en espiral entre planetas
	for i in range(MAX_LEVELS - 1):
		var line_col: Color = Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.85) if i < current_level else Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.3)
		var u0: float = float(i) / float(MAX_LEVELS - 1)
		var u1: float = float(i + 1) / float(MAX_LEVELS - 1)
		var prev_p: Vector2 = pts[i] * Vector2(w, h)
		for s in range(1, 7):
			var us: float = lerpf(u0, u1, float(s) / 6.0)
			var ang_s: float = start_ang + us * total_sweep
			var rs: float = pow(1.0 - us, 0.85)
			var cur_p: Vector2 = (center + Vector2(cos(ang_s) * max_rx * rs, sin(ang_s) * max_ry * rs)) * Vector2(w, h)
			map_canvas.draw_line(prev_p, cur_p, line_col, 2.0)
			prev_p = cur_p

	# Planetas (1..11), con el villano final destacado en el centro
	for i in range(MAX_LEVELS):
		var p: Vector2 = pts[i] * Vector2(w, h)
		var lvl_num: int = i + 1
		var p_col: Color = LEVEL_COLORS[i]
		if lvl_num == MAX_LEVELS and lvl_num > current_level:
			var boss_pulse: float = 10.0 + sin(galaxy_map_timer * 6.0) * 2.0
			map_canvas.draw_circle(p, boss_pulse, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.32))
			map_canvas.draw_circle(p, 7.0, COL_STRAWBERRY)
			map_canvas.draw_circle(p, 3.0, COL_VANILLA)
		elif lvl_num <= current_level:
			map_canvas.draw_circle(p, 8.5, Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.3))
			map_canvas.draw_circle(p, 5.5, COL_PISTACHIO)
			map_canvas.draw_circle(p, 2.2, COL_VANILLA)
		elif lvl_num == current_level + 1:
			var pulse: float = 7.5 + sin(galaxy_map_timer * 8.0) * 2.0
			map_canvas.draw_circle(p, pulse, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.35))
			map_canvas.draw_circle(p, 5.5, COL_STRAWBERRY)
		else:
			map_canvas.draw_circle(p, 4.5, Color(p_col.r, p_col.g, p_col.b, 0.55))

	# Nave viajando del planeta completado al siguiente
	var from_p: Vector2 = pts[current_level - 1] * Vector2(w, h)
	var to_p: Vector2 = pts[mini(current_level, MAX_LEVELS - 1)] * Vector2(w, h)
	var t: float = clampf(galaxy_map_timer / 1.6, 0.0, 1.0)
	var ship_p: Vector2 = from_p.lerp(to_p, t)
	map_canvas.draw_circle(ship_p, 6.0, Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.35))
	map_canvas.draw_rect(Rect2(ship_p - Vector2(4, 4), Vector2(8, 8)), COL_VANILLA)

func _on_pause_glyph_draw() -> void:
	if not pause_glyph:
		return
	var center: Vector2 = pause_glyph.size * 0.5
	var bar_width: float = 4.0
	var bar_height: float = 12.0
	pause_glyph.draw_rect(Rect2(center + Vector2(-6.0, -bar_height * 0.5), Vector2(bar_width, bar_height)), COL_VANILLA)
	pause_glyph.draw_rect(Rect2(center + Vector2(2.0, -bar_height * 0.5), Vector2(bar_width, bar_height)), COL_VANILLA)

func _update_stars(delta: float) -> void:
	var mult: float = 2.0 if hyper_active_timer > 0.0 else 1.0
	for s in stars:
		s.pos.y += s.speed * mult * delta
		if s.pos.y > play_max.y + 4.0:
			s.pos.y = play_min.y - 4.0
			s.pos.x = randf_range(play_min.x, play_max.x)

func _swap_remove(arr: Array, idx: int) -> void:
	var last: int = arr.size() - 1
	if idx < last:
		arr[idx] = arr[last]
	arr.pop_back()

func _update_player_bullets(delta: float) -> void:
	var min_x: float = play_min.x - 24.0
	var max_x: float = play_max.x + 24.0
	var min_y: float = play_min.y - 24.0
	var max_y: float = play_max.y + 24.0
	for i in range(player_bullets.size() - 1, -1, -1):
		var b: PlayerBulletData = player_bullets[i]
		b.age += delta
		b.pos += b.vel * delta
		if b.pos.y < min_y or b.pos.y > max_y or b.pos.x < min_x or b.pos.x > max_x:
			_swap_remove(player_bullets, i)

func _aim_toward_player(origin: Vector2, bullet_spd: float, use_lead: bool) -> float:
	if not use_lead or player_vel.length_squared() < 25.0:
		return (player_pos - origin).angle()
	var dist: float = origin.distance_to(player_pos)
	var t_flight: float = clampf(dist / maxf(120.0, bullet_spd), 0.0, 0.55)
	var predicted: Vector2 = player_pos + player_vel * (t_flight * 0.55)
	predicted.x = clampf(predicted.x, play_min.x + 14.0, play_max.x - 14.0)
	predicted.y = clampf(predicted.y, play_min.y + 40.0, play_max.y - 18.0)
	return (predicted - origin).angle()

func _update_enemies(delta: float) -> void:
	for i in range(enemies.size() - 1, -1, -1):
		var e: EnemyData = enemies[i]
		e.flash = maxf(0.0, e.flash - delta * 8.0)
		var rage_spd: float = 1.0
		if e.enraged_timer > 0.0:
			e.enraged_timer = maxf(0.0, e.enraged_timer - delta)
			rage_spd = 1.32

		match e.type:
			EnemyType.PAWN:
				# Avance táctico; en niveles con AI_FEINT_SHIFT cambia de carril antes de disparar
				e.pos.y += e.speed * rage_spd * delta
				if (e.ai_flags & LevelTactics.AI_FEINT_SHIFT) != 0 and e.target_x > 0.0 and e.pos.y > play_min.y + 72.0:
					e.pos.x = move_toward(e.pos.x, e.target_x, 145.0 * delta)
					if absf(e.pos.x - e.target_x) < 4.0:
						e.feint_done = true
				else:
					var sway_freq: float = 3.2 + float(current_level - 1) * 0.12
					var sway_amp: float = 32.0 + float(current_level - 1) * 2.5
					e.pos.x += sin(elapsed_time * sway_freq + e.phase) * sway_amp * delta
				e.pos.x = clampf(e.pos.x, play_min.x + 16.0, play_max.x - 16.0)
			EnemyType.SQUAD:
				if e.from_side != 0:
					e.pos += e.vel * rage_spd * delta
				else:
					e.pos.y += e.speed * rage_spd * delta
					e.pos.x += sin(elapsed_time * 3.2 + e.phase) * (35.0 + float(current_level - 1) * 3.0) * delta
					e.pos.x = clampf(e.pos.x, play_min.x + 16.0, play_max.x - 16.0)
			EnemyType.KAMIKAZE:
				if e.state == 0:
					if e.from_side != 0:
						e.pos.x += float(-e.from_side) * e.speed * rage_spd * delta
						var enter_x: float = play_min.x + 55.0 if e.from_side == -1 else play_max.x - 55.0
						if (e.from_side == -1 and e.pos.x >= enter_x) or (e.from_side == 1 and e.pos.x <= enter_x):
							if (e.ai_flags & LevelTactics.AI_KAMIKAZE_FEINT) != 0 and not e.feint_done:
								e.feint_done = true
								e.state = 2
								e.state_timer = 0.28
							else:
								e.state = 1
								var k_ang: float = _aim_toward_player(e.pos, 235.0, (e.ai_flags & LevelTactics.AI_LEAD_AIM) != 0)
								e.vel = Vector2(cos(k_ang), sin(k_ang)) * (225.0 + float(current_level - 1) * 10.0)
								_fire_enemy_pattern(e)
					else:
						e.pos.y += e.speed * rage_spd * delta
						if e.pos.y >= play_min.y + 85.0:
							if (e.ai_flags & LevelTactics.AI_KAMIKAZE_FEINT) != 0 and not e.feint_done:
								e.feint_done = true
								e.state = 2
								e.state_timer = 0.28
							else:
								e.state = 1
								var k_ang2: float = _aim_toward_player(e.pos, 230.0, (e.ai_flags & LevelTactics.AI_LEAD_AIM) != 0)
								e.vel = Vector2(cos(k_ang2), sin(k_ang2)) * (220.0 + float(current_level - 1) * 10.0)
								_fire_enemy_pattern(e)
				elif e.state == 2:
					# Finta telegrafiada: frena y apunta al jugador antes de lanzarse
					e.state_timer -= delta
					if e.state_timer <= 0.0:
						e.state = 1
						var k_ang3: float = _aim_toward_player(e.pos, 240.0, (e.ai_flags & LevelTactics.AI_LEAD_AIM) != 0)
						e.vel = Vector2(cos(k_ang3), sin(k_ang3)) * (235.0 + float(current_level - 1) * 10.0)
						_fire_enemy_pattern(e)
				else:
					e.pos += e.vel * rage_spd * delta
			EnemyType.FORTRESS:
				var hold_y: float = play_min.y + 92.0
				if e.pos.y < hold_y:
					e.pos.y = move_toward(e.pos.y, hold_y, e.speed * delta)
				else:
					e.pos.x += sin(elapsed_time * 0.9 + e.phase) * 22.0 * delta
					e.pos.x = clampf(e.pos.x, play_min.x + 34.0, play_max.x - 34.0)
			EnemyType.DASHER:
				if e.from_side != 0:
					var mid_x: float = (play_min.x + play_max.x) * 0.5
					if e.state == 0:
						e.pos.x += float(-e.from_side) * e.speed * rage_spd * delta
						if (e.from_side == -1 and e.pos.x >= mid_x) or (e.from_side == 1 and e.pos.x <= mid_x):
							e.state = 1
							e.state_timer = 0.36
							_fire_enemy_pattern(e)
					elif e.state == 1:
						e.state_timer -= delta
						if e.state_timer <= 0.0:
							if (e.ai_flags & LevelTactics.AI_DOUBLE_DASH) != 0 and e.dash_passes == 0:
								e.dash_passes = 1
								e.from_side = -e.from_side
								e.pos.y = clampf(e.pos.y + 42.0, play_min.y + 70.0, play_max.y - 160.0)
								e.state = 0
							else:
								e.state = 2
					else:
						e.pos.x += float(-e.from_side) * e.speed * 1.15 * delta
				else:
					var dash_y: float = play_min.y + 205.0
					if e.state == 0:
						e.pos.y += e.speed * rage_spd * delta
						if e.pos.y >= dash_y:
							e.state = 1
							e.state_timer = 0.40
							_fire_enemy_pattern(e)
					elif e.state == 1:
						e.state_timer -= delta
						if e.state_timer <= 0.0:
							e.state = 2
					else:
						e.pos.y -= e.speed * 1.1 * delta
						if (e.ai_flags & LevelTactics.AI_DOUBLE_DASH) != 0 and e.dash_passes == 0 and e.pos.y <= play_min.y + 68.0:
							e.dash_passes = 1
							e.pos.x = clampf(player_pos.x + randf_range(-28.0, 28.0), play_min.x + 28.0, play_max.x - 28.0)
							e.state = 0
			EnemyType.SNIPER:
				var top_y: float = play_min.y + 62.0
				if e.pos.y < top_y:
					e.pos.y = move_toward(e.pos.y, top_y, e.speed * delta)
				else:
					var strafe_spd: float = 82.0 if (e.ai_flags & LevelTactics.AI_FEINT_SHIFT) != 0 else 68.0
					e.pos.x += cos(elapsed_time * 1.65 + e.phase) * strafe_spd * delta
					e.pos.x = clampf(e.pos.x, play_min.x + 26.0, play_max.x - 26.0)

		if e.type != EnemyType.KAMIKAZE and e.type != EnemyType.DASHER:
			e.fire_timer -= delta
			if e.fire_timer <= 0.0 and e.pos.y > play_min.y + 18.0 and e.pos.y < play_max.y - 120.0:
				e.fire_timer = e.fire_cd
				_fire_enemy_pattern(e)

		# Ataques especiales selectivos según rol y táctica del nivel (sin spam genérico de láseres)
		var can_sniper_dart: bool = e.type == EnemyType.SNIPER and (e.ai_flags & LevelTactics.AI_SNIPER_DART_BURST) != 0
		var can_beam: bool = e.type == EnemyType.FORTRESS or (e.type == EnemyType.SNIPER and (e.ai_flags & LevelTactics.AI_PRISM_LASER) != 0)
		if can_sniper_dart and not can_beam:
			if e.hyper_beam_timer > 0.0:
				e.hyper_beam_timer = maxf(0.0, e.hyper_beam_timer - delta)
				e.state_timer -= delta
				if e.state_timer <= 0.0:
					e.state_timer = 0.21 if current_level >= 4 else 0.14
					var s_origin: Vector2 = e.pos + Vector2(0.0, 10.0)
					var s_spd: float = 245.0 * (1.0 + float(current_level - 1) * (0.042 if current_level >= 4 else 0.06))
					var s_ang: float = _aim_toward_player(s_origin, s_spd, (e.ai_flags & LevelTactics.AI_LEAD_AIM) != 0)
					var dart := BulletData.new(s_origin, Vector2(cos(s_ang), sin(s_ang)) * s_spd, 4.5)
					dart.style = 1
					enemy_bullets.append(dart)
					RetroAudio.play_enemy_shot()
			elif e.pos.y > play_min.y + 16.0 and e.pos.y < play_max.y - 140.0:
				e.hyper_cd -= delta
				if e.hyper_cd <= 0.0:
					e.hyper_beam_timer = 0.65
					e.state_timer = 0.0
					e.hyper_cd = randf_range(5.0, 7.0) if current_level >= 4 else randf_range(3.6, 5.2)
		elif can_beam:
			var beam_hw: float = 8.0 if e.type == EnemyType.FORTRESS else 6.0
			if e.hyper_beam_timer > 0.0:
				e.hyper_beam_timer = maxf(0.0, e.hyper_beam_timer - delta)
				if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and player_pos.y > e.pos.y + 6.0 and absf(player_pos.x - e.pos.x) <= beam_hw:
					_damage_player()
			elif e.hyper_warn_timer > 0.0:
				e.hyper_warn_timer -= delta
				if e.hyper_warn_timer <= 0.0:
					e.hyper_warn_timer = 0.0
					e.hyper_beam_timer = 2.6 if e.type == EnemyType.FORTRESS else 1.05
					if e.type == EnemyType.FORTRESS:
						RetroAudio.play_fortress_laser()
					else:
						RetroAudio.play_laser()
			elif e.pos.y > play_min.y + 16.0 and e.pos.y < play_max.y - 140.0:
				e.hyper_cd -= delta
				if e.hyper_cd <= 0.0:
					e.hyper_warn_timer = 0.9
					e.hyper_cd = randf_range(7.5, 10.5) if current_level >= 4 else randf_range(5.5, 8.2)

		var hit_radius: float = _enemy_shot_radius(e.type)
		var destroyed: bool = false
		for b_idx in range(player_bullets.size() - 1, -1, -1):
			var pb: PlayerBulletData = player_bullets[b_idx]
			var r_sum: float = hit_radius + pb.hit_radius
			if pb.pos.distance_squared_to(e.pos) <= r_sum * r_sum:
				_swap_remove(player_bullets, b_idx)
				e.hp -= 1
				e.flash = 1.0
				if e.hp <= 0:
					_destroy_enemy(i)
					destroyed = true
					break
		if destroyed:
			continue

		var contact_r: float = (20.0 if e.type == EnemyType.FORTRESS else 12.0) + PLAYER_HIT_RADIUS
		if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and e.pos.distance_squared_to(player_pos) <= contact_r * contact_r:
			_destroy_enemy(i)
			_damage_player()
			continue

		if e.pos.y > play_max.y + 45.0 or e.pos.y < play_min.y - 55.0 or e.pos.x < play_min.x - 65.0 or e.pos.x > play_max.x + 65.0:
			_swap_remove(enemies, i)

func _enemy_shot_radius(etype: EnemyType) -> float:
	match etype:
		EnemyType.FORTRESS:
			return 28.0
		EnemyType.SNIPER:
			return 21.0
		EnemyType.SQUAD:
			return 14.0
		_:
			return 16.0

func _fire_enemy_pattern(e: EnemyData) -> void:
	var origin: Vector2 = e.pos + Vector2(0, 8.0)
	var late_lvl: bool = current_level >= 4
	var spd_mult: float = 1.0 + float(current_level - 1) * (0.042 if late_lvl else 0.065)
	var use_lead: bool = (e.ai_flags & LevelTactics.AI_LEAD_AIM) != 0
	var b_bounces: int = 1 if (e.ai_flags & LevelTactics.AI_BOUNCE_SHOTS) != 0 else 0
	var b_wave: float = 52.0 if (e.ai_flags & LevelTactics.AI_WAVE_BULLETS) != 0 else 0.0
	var b_freeze: float = 0.28 if (e.ai_flags & LevelTactics.AI_FREEZE_BULLETS) != 0 else 0.0
	var start_idx: int = enemy_bullets.size()

	match e.type:
		EnemyType.PAWN:
			if current_level >= 9:
				# Pares convergentes precisos
				var p_ang: float = _aim_toward_player(origin, 185.0 * spd_mult, use_lead)
				enemy_bullets.append(BulletData.new(origin + Vector2(-6.0, 0.0), Vector2(cos(p_ang - 0.12), sin(p_ang - 0.12)) * 180.0 * spd_mult))
				enemy_bullets.append(BulletData.new(origin + Vector2(6.0, 0.0), Vector2(cos(p_ang + 0.12), sin(p_ang + 0.12)) * 180.0 * spd_mult))
			else:
				enemy_bullets.append(BulletData.new(origin + Vector2(-6.0, 0.0), Vector2(0.0, 170.0 * spd_mult)))
				enemy_bullets.append(BulletData.new(origin + Vector2(6.0, 0.0), Vector2(0.0, 170.0 * spd_mult)))
		EnemyType.SQUAD:
			var sq_ang: float = _aim_toward_player(origin, 175.0 * spd_mult, use_lead)
			_spawn_fan(origin, sq_ang, 2, 0.24, 175.0 * spd_mult)
		EnemyType.KAMIKAZE:
			var km_ang: float = _aim_toward_player(origin, 165.0 * spd_mult, use_lead)
			_spawn_fan(origin, km_ang, 2 if late_lvl else 3, 0.30, 160.0 * spd_mult)
		EnemyType.FORTRESS:
			var ft_ang: float = _aim_toward_player(origin, 150.0 * spd_mult, use_lead)
			_spawn_fan(origin, ft_ang, 3 if late_lvl else 5, 0.22 if late_lvl else 0.20, 145.0 * spd_mult)
		EnemyType.DASHER:
			var ds_ang: float = _aim_toward_player(origin, 180.0 * spd_mult, use_lead)
			_spawn_fan(origin, ds_ang, 2 if late_lvl else 3, 0.22, 175.0 * spd_mult)
		EnemyType.SNIPER:
			var sn_ang: float = _aim_toward_player(origin, 250.0 * spd_mult, use_lead)
			var sn_dir := Vector2(cos(sn_ang), sin(sn_ang))
			enemy_bullets.append(BulletData.new(origin, sn_dir * 250.0 * spd_mult, 4.8))
			if not late_lvl:
				enemy_bullets.append(BulletData.new(origin, sn_dir * 210.0 * spd_mult, 4.2))

	# Aplicar modificadores tácticos del nivel a los proyectiles recién creados
	for bi in range(start_idx, enemy_bullets.size()):
		var nb: BulletData = enemy_bullets[bi]
		if b_bounces > 0 and (e.type == EnemyType.SQUAD or e.type == EnemyType.FORTRESS or e.type == EnemyType.DASHER):
			nb.bounces_left = b_bounces
		if b_wave > 0.0 and e.type != EnemyType.SNIPER:
			nb.wave_amp = b_wave
		if b_freeze > 0.0 and (e.type == EnemyType.PAWN or e.type == EnemyType.SQUAD):
			nb.freeze_timer = b_freeze

func _destroy_enemy(idx: int) -> void:
	var e: EnemyData = enemies[idx]
	var pts: int = 100
	var drop_chance: float = 0.26
	if e.type == EnemyType.FORTRESS:
		pts = 600
		drop_chance = 0.75
	elif e.type == EnemyType.DASHER or e.type == EnemyType.SNIPER:
		pts = 250
		drop_chance = 0.34

	# Rabia de colmena (Nivel 8 Vylan): al destruir una Fortress, sus aliados cercanos aceleran brevemente
	if e.type == EnemyType.FORTRESS and (e.ai_flags & LevelTactics.AI_SWARM_ENRAGED) != 0:
		for ally in enemies:
			if ally != e:
				ally.enraged_timer = 2.6

	var e_pal: Dictionary = _get_boss_palette(current_level)
	add_score(fx.kill(e.pos, pts, e_pal["primary"]))
	_spawn_explosion(e.pos, e_pal["primary"], 10)
	RetroAudio.play_explosion()
	Haptics.pulse_light()
	_add_shake(0.32 if e.type == EnemyType.FORTRESS else 0.14)

	if randf() < drop_chance:
		_spawn_random_powerup(e.pos)

	enemies.remove_at(idx)
	_update_hud()

func _spawn_random_powerup(pos: Vector2) -> void:
	var can_heal: bool = (
		heals_spawned_in_level < max_heals_per_level
		and heal_cooldown <= 0.0
		and player_hp < MAX_HP
	)
	if can_heal and randf() < 0.35:
		heals_spawned_in_level += 1
		heal_cooldown = 22.0
		powerups.append(PowerUpData.new(PowerUpType.HEAL, pos))
		return

	var ptype: PowerUpType = PowerUpType.WEAPON if randf() < 0.60 else PowerUpType.ENERGY
	powerups.append(PowerUpData.new(ptype, pos))

func _update_powerups(delta: float) -> void:
	for i in range(powerups.size() - 1, -1, -1):
		var pu: PowerUpData = powerups[i]
		pu.age += delta
		pu.pos.y += pu.speed * delta

		var dist: float = pu.pos.distance_to(player_pos)
		if dist < 52.0:
			pu.pos = pu.pos.move_toward(player_pos, 180.0 * delta)

		if dist <= 22.0:
			_collect_powerup(pu)
			powerups.remove_at(i)
			continue

		if pu.pos.y > play_max.y + 24.0:
			powerups.remove_at(i)

func _update_special_prizes(delta: float) -> void:
	for i in range(special_prizes.size() - 1, -1, -1):
		var sp: SpecialPrizeData = special_prizes[i]
		sp.age += delta
		sp.pos.y += sp.speed * 1.30 * delta
		sp.pos.x = clampf(sp.base_x + sin(sp.age * sp.wave_freq) * sp.wave_amp, play_min.x + 18.0, play_max.x - 18.0)

		if sp.pos.distance_to(player_pos) <= 22.0:
			_collect_special_prize(sp)
			special_prizes.remove_at(i)
			continue

		if sp.pos.y > play_max.y + 24.0:
			# Si el usuario no lo toca, se pierde
			special_prizes.remove_at(i)

func _collect_special_prize(sp: SpecialPrizeData) -> void:
	var stype: SpecialType = sp.get_current_type()
	Haptics.pulse_heavy()
	add_score(300)

	match stype:
		SpecialType.FREEZE:
			freeze_timer = 4.5
			RetroAudio.play_freeze()
			_show_banner(_t("¡TIEMPO CONGELADO!\n(4.5s)", "TIME FREEZE!\n(4.5s)"), COL_SKY, 1.3, 14)
			_spawn_explosion(sp.pos, COL_SKY, 18)
		SpecialType.BOMB:
			bomb_flash_timer = 0.45
			_add_shake(0.75)
			RetroAudio.play_bomb()
			_show_banner(_t("¡BOMBA NOVA!", "NOVA BOMB!"), COL_STRAWBERRY, 1.2, 16)
			nova_waves.append({"pos": sp.pos, "radius": 12.0, "max_r": 480.0, "boss_hit": false})
		SpecialType.SHIELD:
			shield_timer = 5.0
			RetroAudio.play_shield()
			_show_banner(_t("¡CAMPO DE FUERZA!\n(5 SEGUNDOS)", "FORCE FIELD!\n(5 SECONDS)"), COL_PISTACHIO, 1.3, 14)
			_spawn_explosion(sp.pos, COL_PISTACHIO, 18)

	_update_hud()

func _collect_powerup(pu: PowerUpData) -> void:
	Haptics.pulse_medium()
	add_score(150)

	match pu.type:
		PowerUpType.WEAPON:
			if beam_tier < 3:
				weapon_items += 1
				if weapon_items >= 3:
					beam_tier += 1
					weapon_items = 0
					beam_timer = 20.0 if beam_tier == 1 else (16.0 if beam_tier == 2 else 12.0)
					RetroAudio.play_weapon_up()
					_show_banner(_t("¡NIVEL DE ARMA %d!", "WEAPON LEVEL %d!") % beam_tier, COL_SKY if beam_tier < 3 else COL_STRAWBERRY, 1.1, 14)
				else:
					RetroAudio.play_powerup()
					_show_banner(_t("ARMA %d (%d/3)", "WEAPON %d (%d/3)") % [beam_tier + 1, weapon_items], COL_SKY, 0.7, 11)
			else:
				beam_timer = minf(15.0, beam_timer + 3.0)
				RetroAudio.play_powerup()
				_show_banner(_t("+3s NIVEL 3!", "+3s LEVEL 3!"), COL_STRAWBERRY, 0.7, 12)
			_spawn_explosion(pu.pos, COL_STRAWBERRY, 10)
		PowerUpType.HEAL:
			if player_hp < MAX_HP:
				player_hp = mini(MAX_HP, player_hp + HEAL_AMOUNT)
				life_bar_timer = 3.0
				RetroAudio.play_heal()
				_show_banner(_t("+%d VIDA!", "+%d HP!") % HEAL_AMOUNT, COL_PISTACHIO, 0.9, 13)
			else:

				add_score(250)
				RetroAudio.play_powerup()
				_show_banner(_t("MAX VIDA +250", "MAX HP +250"), COL_PISTACHIO, 0.8, 12)
			_spawn_explosion(pu.pos, COL_PISTACHIO, 10)
		PowerUpType.ENERGY:
			var was_ready: bool = graze_charge >= 100.0
			graze_charge = minf(100.0, graze_charge + 35.0)
			if not was_ready and graze_charge >= 100.0:
				RetroAudio.play_hyper_ready()
			else:
				RetroAudio.play_powerup()
			_show_banner(_t("+35% ENERGÍA!", "+35% ENERGY!"), COL_SKY, 0.8, 12)
			_spawn_explosion(pu.pos, COL_SKY, 10)

	_update_hud()

func _spawn_boss7_clock_lasers() -> void:
	if boss == null:
		return
	var pal: Dictionary = _get_boss_palette(MAX_LEVELS)
	for k in range(BOSS7_CLOCK_COUNT):
		var ang: float = deg_to_rad(20.0) + (TAU / float(BOSS7_CLOCK_COUNT)) * float(k)
		var dir := Vector2(cos(ang), sin(ang))
		var start_pos: Vector2 = boss.pos + dir * 28.0
		bouncing_lasers.append(BouncingLaserData.new(start_pos, dir * BOSS7_CLOCK_SPEED, BOSS7_CLOCK_LENGTH, BOSS7_CLOCK_HALF_WIDTH, BOSS7_CLOCK_LIFE, 700 + k * 53))
	_spawn_explosion(boss.pos, pal["primary"], 12, 165.0, 0.3, 3.5)

func _update_bouncing_lasers(delta: float) -> void:
	if bouncing_lasers.is_empty():
		return
	var can_hit_player: bool = invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0
	var pal7: Dictionary = _get_boss_palette(MAX_LEVELS)
	for i in range(bouncing_lasers.size() - 1, -1, -1):
		var bl: BouncingLaserData = bouncing_lasers[i]
		bl.life -= delta
		bl.age += delta
		if bl.life <= 0.0:
			_spawn_explosion(bl.pos, pal7["primary"], 5, 110.0, 0.25, 2.5)
			_swap_remove(bouncing_lasers, i)
			continue
		bl.pos += bl.vel * delta
		var pad: float = bl.half_width + 2.0
		var bounced: bool = false
		if bl.pos.x <= play_min.x + pad and bl.vel.x < 0.0:
			bl.vel.x = -bl.vel.x
			bl.pos.x = play_min.x + pad
			_spawn_explosion(bl.pos, pal7["complement"], 3, 90.0, 0.16, 2.0)
			bounced = true
		elif bl.pos.x >= play_max.x - pad and bl.vel.x > 0.0:
			bl.vel.x = -bl.vel.x
			bl.pos.x = play_max.x - pad
			_spawn_explosion(bl.pos, pal7["complement"], 3, 90.0, 0.16, 2.0)
			bounced = true
		if bl.pos.y <= play_min.y + pad and bl.vel.y < 0.0:
			bl.vel.y = -bl.vel.y
			bl.pos.y = play_min.y + pad
			_spawn_explosion(bl.pos, pal7["complement"], 3, 90.0, 0.16, 2.0)
			bounced = true
		elif bl.pos.y >= play_max.y - pad and bl.vel.y > 0.0:
			bl.vel.y = -bl.vel.y
			bl.pos.y = play_max.y - pad
			_spawn_explosion(bl.pos, pal7["complement"], 3, 90.0, 0.16, 2.0)
			bounced = true
		if bounced:
			RetroAudio.play_clock_laser_bounce()
		if can_hit_player:
			var dir: Vector2 = bl.vel.normalized()
			var tail: Vector2 = bl.pos - dir * (bl.length * 0.5)
			var head: Vector2 = bl.pos + dir * (bl.length * 0.5)
			var seg_vec: Vector2 = head - tail
			var t_proj: float = clampf((player_pos - tail).dot(seg_vec) / maxf(0.001, seg_vec.length_squared()), 0.0, 1.0)
			var closest: Vector2 = tail + seg_vec * t_proj
			if player_pos.distance_to(closest) <= bl.half_width + PLAYER_HIT_RADIUS * 0.6:
				_damage_player()

func _update_enemy_bullets(delta: float) -> void:
	var shield_or_hyper: bool = shield_timer > 0.0 or hyper_active_timer > 0.0
	var can_hit_player: bool = invuln_timer <= 0.0 and not shield_or_hyper
	var graze_sq: float = PLAYER_GRAZE_RADIUS * PLAYER_GRAZE_RADIUS
	var min_x: float = play_min.x - 18.0
	var max_x: float = play_max.x + 18.0
	var min_y: float = play_min.y - 18.0
	var max_y: float = play_max.y + 18.0
	for i in range(enemy_bullets.size() - 1, -1, -1):
		var b: BulletData = enemy_bullets[i]
		if b.freeze_timer > 0.0:
			b.freeze_timer -= delta
			continue
		if b.homing_timer > 0.0:
			b.homing_timer -= delta
			var h_dir: Vector2 = (player_pos - b.pos).normalized()
			b.vel = b.vel.lerp(h_dir * 145.0, clampf(delta * 3.8, 0.0, 1.0))
			if b.homing_timer <= 0.0:
				_spawn_explosion(b.pos, Color("#FF4500"), 8, 120.0, 0.28, 3.0)
				_swap_remove(enemy_bullets, i)
				continue
		b.pos += b.vel * _get_diff_bullet_spd_mult() * delta
		if b.wave_amp > 0.0:
			b.age += delta
			b.pos.x += cos(b.age * 7.5) * b.wave_amp * delta
		if b.bounces_left > 0:
			if (b.pos.x <= play_min.x + 6.0 and b.vel.x < 0.0) or (b.pos.x >= play_max.x - 6.0 and b.vel.x > 0.0):
				b.vel.x = -b.vel.x
				b.pos.x = clampf(b.pos.x, play_min.x + 6.0, play_max.x - 6.0)
				b.bounces_left -= 1
		if b.split_timer > 0.0:
			b.split_timer -= delta
			if b.split_timer <= 0.0:
				var spos: Vector2 = b.pos
				_swap_remove(enemy_bullets, i)
				_spawn_explosion(spos, Color("#FF8C00"), 18, 175.0, 0.42, 4.5)
				magma_blasts.append({"pos": spos, "timer": 0.35, "max_r": 36.0, "hit": false})
				_add_shake(0.35)
				for k in range(12):
					var ang: float = (TAU / 12.0) * float(k)
					enemy_bullets.append(BulletData.new(spos, Vector2(cos(ang), sin(ang)) * 165.0, 6.2))
				continue

		var dist_sq: float = b.pos.distance_squared_to(player_pos)
		if shield_or_hyper and dist_sq <= 576.0:
			_swap_remove(enemy_bullets, i)
			_spawn_explosion(b.pos, COL_VANILLA if hyper_active_timer > 0.0 else COL_PISTACHIO, 4)
			continue

		if can_hit_player:
			var hit_r: float = PLAYER_HIT_RADIUS + b.radius * 0.65
			if dist_sq <= hit_r * hit_r:
				_swap_remove(enemy_bullets, i)
				_damage_player()
				continue

		if not b.grazed and dist_sq <= graze_sq:
			b.grazed = true
			add_score(25 * fx.multiplier())
			fx.combo_left = fx.COMBO_WINDOW if fx.combo > 0 else 0.0
			var was_ready: bool = graze_charge >= 100.0
			graze_charge = minf(100.0, graze_charge + 14.0)
			_spawn_explosion(b.pos, COL_SKY, 4)
			if not was_ready and graze_charge >= 100.0:
				RetroAudio.play_hyper_ready()
			else:
				RetroAudio.play_graze()
			Haptics.pulse_light()
			_update_hud()

		if b.pos.x < min_x or b.pos.x > max_x or b.pos.y < min_y or b.pos.y > max_y:
			_swap_remove(enemy_bullets, i)

func _activate_hyper_beam() -> void:
	graze_charge = 0.0
	hyper_active_timer = HYPER_DURATION
	_hyper_burst_cd = 0.0
	RetroAudio.play_hyper_beam(selected_ship)
	Haptics.pulse_heavy()
	_add_shake(0.55)
	_update_hud()

func _update_hyper_beam(delta: float) -> void:
	if hyper_active_timer <= 0.0:
		return
	hyper_active_timer -= delta

	if selected_ship == 1:
		# Nave 1 Hyper: Expulsar gran cantidad de bolitas en forma circular y eliminar disparos enemigos
		_hyper_burst_cd -= delta
		if _hyper_burst_cd <= 0.0:
			_hyper_burst_cd = 0.14
			var count: int = 16
			var offset_ang: float = elapsed_time * 3.5
			for k in range(count):
				var ang: float = (TAU / float(count)) * float(k) + offset_ang
				var col: Color = COL_VANILLA if k % 2 == 0 else COL_APRICOT
				player_bullets.append(PlayerBulletData.new(player_pos, Vector2(cos(ang), sin(ang)) * 420.0, col, 4.2, 0, 4.0))

		for i in range(enemy_bullets.size() - 1, -1, -1):
			var eb: BulletData = enemy_bullets[i]
			var cleared: bool = eb.pos.distance_squared_to(player_pos) <= 1936.0
			if not cleared:
				for pb in player_bullets:
					if pb.kind == 0 and pb.hit_radius >= 4.0 and pb.pos.distance_squared_to(eb.pos) <= 169.0:
						cleared = true
						break
			if cleared:
				_spawn_explosion(eb.pos, COL_VANILLA, 3)
				_swap_remove(enemy_bullets, i)
	elif selected_ship == 2:
		# Nave 2 Hyper: Súper Láser vertical continuo (el hyper rayo original)
		var beam_half_w: float = 24.0
		for i in range(enemies.size() - 1, -1, -1):
			var e: EnemyData = enemies[i]
			if e.pos.y < player_pos.y and absf(e.pos.x - player_pos.x) <= beam_half_w + 14.0:
				_destroy_enemy(i)

		if boss != null and boss.pos.y < player_pos.y and absf(boss.pos.x - player_pos.x) <= beam_half_w + 52.0:
			if int(hyper_active_timer * 10.0) != int((hyper_active_timer + delta) * 10.0):
				var hits_needed: float = 5.0 if boss.level >= 6 else 4.0
				var tick_dmg: int = maxi(1, ceili(float(boss.max_hp) / (hits_needed * 48.0)))
				boss.hp -= tick_dmg
				boss.flash = 0.8
				boss_bar.value = boss.hp
				add_score(15)
				if boss.hp <= 0:
					_defeat_boss()

		for i in range(enemy_bullets.size() - 1, -1, -1):
			var b: BulletData = enemy_bullets[i]
			if b.pos.y < player_pos.y and absf(b.pos.x - player_pos.x) <= beam_half_w:
				_spawn_explosion(b.pos, COL_VANILLA, 3)
				_swap_remove(enemy_bullets, i)
	else:
		# Nave 3 Hyper: Gran cantidad de rayos ondulares semicirculares
		_hyper_burst_cd -= delta
		if _hyper_burst_cd <= 0.0:
			_hyper_burst_cd = 0.13
			for k in range(-2, 3):
				var ang: float = -PI * 0.5 + float(k) * 0.24
				var col: Color = COL_VANILLA if k == 0 else COL_APRICOT
				player_bullets.append(PlayerBulletData.new(player_pos + Vector2(float(k) * 8.0, -10.0), Vector2(cos(ang), sin(ang)) * 470.0, col, 22.0, 2, 22.0))

		for i in range(enemy_bullets.size() - 1, -1, -1):
			var eb: BulletData = enemy_bullets[i]
			var cleared: bool = eb.pos.distance_squared_to(player_pos) <= 1024.0
			if not cleared:
				for pb in player_bullets:
					if pb.kind == 2 and pb.pos.distance_squared_to(eb.pos) <= 400.0:
						cleared = true
						break
			if cleared:
				_spawn_explosion(eb.pos, COL_VANILLA, 3)
				_swap_remove(enemy_bullets, i)

func _damage_player(mult: int = 1) -> void:
	if shield_timer > 0.0 or hyper_active_timer > 0.0:
		return
	invuln_timer = 1.5
	fx.combo = 0
	life_bar_timer = 3.0
	player_hp = maxi(0, player_hp - _get_diff_damage() * mult)
	RetroAudio.play_hit()
	Haptics.pulse_heavy()
	_add_shake(0.6)

	if player_hp <= 0:
		_trigger_slowmo_death()
	else:
		_spawn_explosion(player_pos, COL_STRAWBERRY, 14)
		_hit_stop(0.06)
	_update_hud()

func _trigger_slowmo_death() -> void:
	is_active = false
	is_dying = true
	death_slowmo_timer = 1.85
	hyper_active_timer = 0.0
	_hyper_burst_cd = 0.0
	graze_charge = 0.0
	if RetroAudio.hyper_player and RetroAudio.hyper_player.playing:
		RetroAudio.hyper_player.stop()
	_add_shake(0.9)
	RetroAudio.play_explosion()

	_spawn_explosion(player_pos, COL_STRAWBERRY, 28, 180.0, 0.9, 5.0)
	_spawn_explosion(player_pos, COL_SKY, 24, 140.0, 0.85, 4.0)
	_spawn_explosion(player_pos, COL_VANILLA, 18, 100.0, 0.8, 3.5)

func _on_death_explosion_finished() -> void:
	if continues_left > 0:
		_show_continue_prompt(true)
	else:
		_show_end_screen(false)

func _show_continue_prompt(reset_timer: bool = true) -> void:
	is_continue_prompt = true
	if reset_timer:
		continue_countdown = 10.0
		_last_countdown_sec = 10
		countdown_label.text = "10"
	else:
		_last_countdown_sec = int(ceilf(continue_countdown))
		countdown_label.text = str(_last_countdown_sec)
	continues_left_label.text = _t("CONTINUACIONES: %d / %d", "CONTINUES: %d / %d") % [continues_left, MAX_CONTINUES]
	continue_score_label.text = "SCORE: %06d" % current_score
	continue_dimmer.visible = true

func _toggle_pause(pause: bool) -> void:
	is_paused = pause
	pause_dimmer.visible = pause
	_set_pause_settings_view(false)
	RetroAudio.set_music_ducking(pause)
	RetroAudio.play_ui_click()
	Haptics.pulse_light()

func _set_pause_settings_view(show_settings: bool) -> void:
	if pause_actions_box:
		pause_actions_box.visible = not show_settings
	if pause_settings_box:
		pause_settings_box.visible = show_settings
	var es: bool = _is_es()
	if pause_title_label:
		pause_title_label.text = ("CONFIGURACIÓN" if es else "SETTINGS") if show_settings else ("PAUSA" if es else "PAUSED")
	if show_settings:
		_sync_pause_settings_ui()

func _sync_pause_settings_ui() -> void:
	var es: bool = _is_es()
	var m_pct: int = int(round(RetroAudio.music_volume * 100.0))
	var s_pct: int = int(round(RetroAudio.sfx_volume * 100.0))
	if pause_sound_check:
		pause_sound_check.set_pressed_no_signal(not RetroAudio.is_sound_muted)
		pause_sound_check.text = "SONIDO" if es else "SOUND"
	if pause_music_vol_slider:
		pause_music_vol_slider.set_value_no_signal(RetroAudio.music_volume)
	if pause_music_vol_label:
		pause_music_vol_label.text = ("%s: %d%%" % ["VOL. MÚSICA" if es else "MUSIC VOL", m_pct])
	if pause_sfx_vol_slider:
		pause_sfx_vol_slider.set_value_no_signal(RetroAudio.sfx_volume)
	if pause_sfx_vol_label:
		pause_sfx_vol_label.text = ("%s: %d%%" % ["VOL. SFX" if es else "SFX VOL", s_pct])
	if pause_haptics_check:
		pause_haptics_check.set_pressed_no_signal(Haptics.enabled)
		pause_haptics_check.text = "VIBRACIÓN" if es else "VIBRATION"
	if pause_crt_check:
		pause_crt_check.set_pressed_no_signal(SaveManager.crt_enabled)
		pause_crt_check.text = "MODO CRT" if es else "CRT MODE"
	if pause_back_btn:
		pause_back_btn.text = "VOLVER" if es else "BACK"

func _on_pause_pressed() -> void:
	if is_active and not is_dying and not is_continue_prompt and not is_story_card and not is_galaxy_map:
		_toggle_pause(not is_paused)

func _on_resume_pressed() -> void:
	_toggle_pause(false)

func _on_pause_settings_pressed() -> void:
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	_set_pause_settings_view(true)

func _on_pause_settings_back_pressed() -> void:
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	_set_pause_settings_view(false)

func _on_pause_sound_toggled(toggled_on: bool) -> void:
	Haptics.pulse_light()
	var muted: bool = not toggled_on
	RetroAudio.set_sound_muted(muted)
	SaveManager.set_sound_muted(muted)
	if not muted:
		RetroAudio.play_ui_click()

func _on_pause_music_vol_changed(val: float) -> void:
	RetroAudio.set_music_volume(val)
	if pause_music_vol_label:
		pause_music_vol_label.text = ("%s: %d%%" % ["VOL. MÚSICA" if _is_es() else "MUSIC VOL", int(round(val * 100.0))])

func _on_pause_music_vol_drag_ended(value_changed: bool) -> void:
	if value_changed and pause_music_vol_slider:
		SaveManager.set_music_volume(pause_music_vol_slider.value)
		Haptics.pulse_light()

func _on_pause_sfx_vol_changed(val: float) -> void:
	RetroAudio.set_sfx_volume(val)
	if pause_sfx_vol_label:
		pause_sfx_vol_label.text = ("%s: %d%%" % ["VOL. SFX" if _is_es() else "SFX VOL", int(round(val * 100.0))])

func _on_pause_sfx_vol_drag_ended(value_changed: bool) -> void:
	if value_changed and pause_sfx_vol_slider:
		SaveManager.set_sfx_volume(pause_sfx_vol_slider.value)
		Haptics.pulse_light()
		RetroAudio.play_ui_click()

func _on_pause_haptics_toggled(toggled_on: bool) -> void:
	Haptics.set_enabled(toggled_on)
	SaveManager.set_haptics_enabled(toggled_on)
	if toggled_on:
		Haptics.pulse_medium()
	RetroAudio.play_ui_click()

func _on_pause_crt_toggled(toggled_on: bool) -> void:
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	var cs: Node = get_tree().current_scene if get_tree() else null
	if cs != null and cs.has_method("set_crt_enabled"):
		cs.call("set_crt_enabled", toggled_on)
	else:
		SaveManager.set_crt_enabled(toggled_on)

func _on_continue_pressed() -> void:
	if not is_continue_prompt or continues_left <= 0:
		return
	Haptics.pulse_heavy()
	RetroAudio.play_insert_jingle()
	is_continue_prompt = false
	continue_dimmer.visible = false
	_open_ship_select(true)

func _on_continue_quit_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	is_continue_prompt = false
	continue_dimmer.visible = false
	_save_current_score()
	request_exit()

func _save_current_score() -> void:
	var prev_best: int = SaveManager.get_high_score("astro_burst")
	if current_score > prev_best and current_score > 0:
		SaveManager.update_high_score("astro_burst", current_score)

func _is_end_screen_visible() -> bool:
	return gameover_dimmer.visible or (_victory_dimmer != null and _victory_dimmer.visible)

func _show_end_screen(won: bool) -> void:
	_end_screen_won = won
	on_game_end(won)

func on_game_end(won: bool) -> void:
	boss_box.visible = false
	banner_label.visible = false
	alarm_flash.visible = false
	pause_dimmer.visible = false
	continue_dimmer.visible = false

	var prev_best: int = SaveManager.get_high_score("astro_burst")
	var is_new_record: bool = current_score > prev_best and current_score > 0
	if is_new_record:
		SaveManager.update_high_score("astro_burst", current_score)

	if won:
		RetroAudio.play_victory()
		gameover_dimmer.visible = false
		_show_victory_overlay(is_new_record)
		return

	if _victory_dimmer != null:
		_victory_dimmer.visible = false
	RetroAudio.play_gameover()
	gameover_title.text = _t("JUEGO TERMINADO", "GAME OVER")
	gameover_title.add_theme_color_override("font_color", COL_STRAWBERRY)
	gameover_dimmer.visible = true
	var end_vbox: VBoxContainer = gameover_title.get_parent() as VBoxContainer
	if end_vbox != null:
		var end_img: TextureRect = end_vbox.get_node_or_null("EndingStoryImg") as TextureRect
		if end_img != null:
			end_img.visible = false
	level_reached_label.text = _t("Has perdido... la galaxia está perdida.", "You lost... the galaxy is lost.")
	level_reached_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if end_vbox != null:
		var retry_b := end_vbox.get_node_or_null("RetryBtn") as Button
		var eject_b := end_vbox.get_node_or_null("EjectBtn") as Button
		if retry_b != null:
			retry_b.visible = true
			retry_b.text = _t("COMENZAR DE NUEVO", "START OVER")
		if eject_b != null:
			eject_b.text = _t("MENÚ PRINCIPAL", "MAIN MENU")
	final_score_label.text = _t("SCORE FINAL: %06d", "FINAL SCORE: %06d") % current_score
	new_record_label.visible = is_new_record

	get_tree().create_timer(7.0).timeout.connect(func() -> void:
		if is_inside_tree() and gameover_dimmer.visible:
			request_exit()
	)

func _add_shake(amount: float) -> void:
	var jm: Node = get_node_or_null("/root/JuiceManager")
	if jm and jm.has_method("add_shake"):
		jm.call("add_shake", amount)

func _hit_stop(duration: float) -> void:
	var jm: Node = get_node_or_null("/root/JuiceManager")
	if jm and jm.has_method("hit_stop"):
		jm.call("hit_stop", duration)

func _spawn_explosion(pos: Vector2, col: Color, count: int, max_spd: float = 160.0, max_life: float = 0.38, sz: float = 3.0) -> void:
	var budget: int = mini(count, maxi(0, 180 - particles.size()))
	for i in range(budget):
		var ang: float = randf() * TAU
		var spd: float = randf_range(35.0, max_spd)
		particles.append(ParticleData.new(
			pos,
			Vector2(cos(ang), sin(ang)) * spd,
			randf_range(max_life * 0.55, max_life),
			col,
			sz
		))

func _update_particles(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var p: ParticleData = particles[i]
		p.pos += p.vel * delta
		p.life -= delta
		if p.life <= 0.0:
			_swap_remove(particles, i)

func _update_hazards(delta: float) -> void:
	for i in range(magma_blasts.size() - 1, -1, -1):
		var mb: Dictionary = magma_blasts[i]
		mb["timer"] = float(mb["timer"]) - delta
		if not bool(mb["hit"]) and invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0:
			if (mb["pos"] as Vector2).distance_to(player_pos) <= float(mb["max_r"]):
				mb["hit"] = true
				_damage_player()
		if float(mb["timer"]) <= 0.0:
			_swap_remove(magma_blasts, i)

	for i in range(nova_waves.size() - 1, -1, -1):
		var nw: Dictionary = nova_waves[i]
		var nr: float = float(nw["radius"]) + 850.0 * delta
		nw["radius"] = nr
		var npos: Vector2 = nw["pos"]
		var nr_sq: float = nr * nr
		for b_i in range(enemy_bullets.size() - 1, -1, -1):
			if enemy_bullets[b_i].pos.distance_squared_to(npos) <= nr_sq:
				_swap_remove(enemy_bullets, b_i)
		for e_i in range(enemies.size() - 1, -1, -1):
			if enemies[e_i].pos.distance_squared_to(npos) <= nr_sq:
				_destroy_enemy(e_i)
		if boss != null and not bool(nw["boss_hit"]) and boss.pos.distance_squared_to(npos) <= nr_sq:
			nw["boss_hit"] = true
			boss.hp = maxi(1, boss.hp - 25)
			boss.flash = 1.0
			boss_bar.value = boss.hp
		if nr >= float(nw["max_r"]):
			_swap_remove(nova_waves, i)

func _update_timer_label() -> void:
	if not mission_timer_label:
		return
	if boss != null or boss_warning_timer > 0.0:
		mission_timer_label.text = "M%d · BOSS!" % current_level
	else:
		var secs: int = int(ceilf(level_time_left))
		var mins: int = int(secs / 60)
		var rem: int = secs % 60
		mission_timer_label.text = "M%d · %02d:%02d" % [current_level, mins, rem]

func _update_weapon_label() -> void:
	if not weapon_label:
		return
	if beam_tier == 0:
		weapon_label.text = _t("RAYO %d/%d", "BEAM %d/%d") % [weapon_items, MEDIO_REQ]
		weapon_label.add_theme_color_override("font_color", COL_SKY)
	elif beam_tier == 1:
		weapon_label.text = _t("RAYO I · %ds", "BEAM I · %ds") % int(ceilf(beam_timer))
		weapon_label.add_theme_color_override("font_color", COL_SKY)
	elif beam_tier == 2:
		weapon_label.text = _t("RAYO II · %ds", "BEAM II · %ds") % int(ceilf(beam_timer))
		weapon_label.add_theme_color_override("font_color", COL_VANILLA)
	else:
		weapon_label.text = _t("RAYO III · %ds", "BEAM III · %ds") % int(ceilf(beam_timer))
		weapon_label.add_theme_color_override("font_color", COL_STRAWBERRY)

func _update_hud() -> void:
	if score_label:
		score_label.text = "PTS %06d" % current_score
	if health_label:
		health_label.text = "HP %d" % player_hp
		health_label.add_theme_color_override("font_color", COL_STRAWBERRY if player_hp <= 35 else COL_PISTACHIO)
	_update_weapon_label()
	if hyper_hint_label:
		hyper_hint_label.visible = (graze_charge >= 100.0 and hyper_active_timer <= 0.0)
		hyper_hint_label.tooltip_text = _t("Doble toque para activar Hyper", "Double tap to activate Hyper")
	_update_timer_label()

func _on_retry_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	RetroAudio.set_music_ducking(false)
	_save_current_score()
	reset_minigame()
	start_minigame()

func _on_exit_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	RetroAudio.set_music_ducking(false)
	_save_current_score()
	if _end_screen_won and ((_victory_dimmer != null and _victory_dimmer.visible) or gameover_dimmer.visible):
		is_active = false
		minigame_completed.emit(true, current_score)
	else:
		request_exit()

func _on_playfield_draw() -> void:
	var area_rect: Rect2 = Rect2(play_min, play_max - play_min)
	var level_index: int = clampi(current_level - 1, 0, LEVEL_BG_TOP_COLORS.size() - 1)
	var bg_top: Color = LEVEL_BG_TOP_COLORS[level_index]
	var dom_col: Color = _get_boss_palette(current_level)["primary"]
	var bg_bottom: Color = bg_top.lerp(dom_col, 0.28)
	# Bandas discretas: degradado vertical suave, conservando el acabado pixel art.
	const GRADIENT_BANDS: int = 32
	var band_height: float = area_rect.size.y / float(GRADIENT_BANDS)
	for band_index in range(GRADIENT_BANDS):
		var blend: float = float(band_index) / float(GRADIENT_BANDS - 1)
		var band_color: Color = bg_top.lerp(bg_bottom, blend)
		var band_y: float = area_rect.position.y + band_height * float(band_index)
		playfield.draw_rect(Rect2(area_rect.position.x, band_y, area_rect.size.x, band_height + 1.0), band_color)

	for s in stars:
		playfield.draw_rect(Rect2(s.pos, Vector2(s.size, s.size)), Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, s.alpha))

	if freeze_timer > 0.0:
		playfield.draw_rect(area_rect, Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.2))

	if bomb_flash_timer > 0.0:
		playfield.draw_rect(area_rect, Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, bomb_flash_timer))

	# Renderizado unificado de Hyper-Rayos personalizados para Jefes 1 al 10 (con paleta del jefe)
	if boss != null and boss.level < MAX_LEVELS and (boss.hyper_warn_timer > 0.0 or boss.hyper_beam_timer > 0.0):
		var bp_draw: Dictionary = _get_boss_palette(boss.level)
		var c_prim: Color = bp_draw["primary"]
		var c_sec: Color = bp_draw["secondary"]
		var is_warn: bool = boss.hyper_warn_timer > 0.0
		var elapsed_b: float = 0.0 if is_warn else maxf(0.0, boss.hyper_total_beam - boss.hyper_beam_timer)
		var segs_draw: Array[Dictionary] = BossProfiles.compute_hyper_segments(
			boss.level, boss.pos, boss.target_pos, play_min, play_max,
			elapsed_b, boss.hyper_total_beam, boss.sweep_dir, boss.phase2_triggered, is_warn
		)
		var warn_prog: float = clampf(1.0 - boss.hyper_warn_timer / maxf(0.01, boss.hyper_total_warn), 0.0, 1.0)
		for seg in segs_draw:
			var s_orig: Vector2 = seg["origin"] as Vector2
			var s_dir: Vector2 = seg["dir"] as Vector2
			var s_len: float = float(seg["length"])
			var s_hw: float = float(seg["hw"])
			var s_col: Color = c_sec if bool(seg["use_secondary"]) else c_prim
			var s_edge: Color = c_prim if bool(seg["use_secondary"]) else c_sec
			if is_warn:
				LaserFx.warning(playfield, s_orig, s_dir, s_len, s_hw, s_col, warn_prog, elapsed_time)
			else:
				LaserFx.beam(playfield, s_orig, s_dir, s_len, s_hw, s_col, s_edge, elapsed_b, boss.hyper_beam_timer, elapsed_time, int(seg["seed_id"]))
				if bool(seg["has_impact"]):
					var imp_p: Vector2 = seg["impact"] as Vector2
					if imp_p.x >= play_min.x - 4.0 and imp_p.x <= play_max.x + 4.0:
						LaserFx.impact(playfield, imp_p, s_hw, s_col, elapsed_time)

	if boss != null and boss.level == MAX_LEVELS:
		var hb_pal: Dictionary = _get_boss_palette(MAX_LEVELS)
		if boss.hyper_variant == 1 and boss.hyper_warn_timer > 0.0:
			var prog7: float = 1.0 - boss.hyper_warn_timer / BOSS7_CLOCK_WARN_DURATION
			var w_alpha: float = 0.25 + 0.55 * prog7 * (0.7 + 0.3 * sin(elapsed_time * 32.0))
			for k7 in range(BOSS7_CLOCK_COUNT):
				var ang7: float = deg_to_rad(20.0) + (TAU / float(BOSS7_CLOCK_COUNT)) * float(k7)
				var dir7 := Vector2(cos(ang7), sin(ang7))
				var o7_ring: Vector2 = boss.pos + dir7 * 22.0
				var e7_ring: Vector2 = o7_ring + dir7 * (BOSS7_CLOCK_LENGTH + 14.0)
				playfield.draw_line(o7_ring, e7_ring, Color(1.0, 0.12, 0.22, w_alpha * 0.45), 6.0)
				playfield.draw_line(o7_ring, e7_ring, Color(1.0, 0.92, 0.94, w_alpha * 0.85), 1.5)
		else:
			var b_offs: Array[float] = [-30.0, 30.0]
			var b_y_off: float = 2.0
			for sx in b_offs:
				var o7 := Vector2(boss.pos.x + sx, boss.pos.y + b_y_off)
				var len7: float = play_max.y - o7.y
				if boss.hyper_warn_timer > 0.0 and boss.hyper_variant == 0:
					LaserFx.warning(playfield, o7, Vector2.DOWN, len7, 13.0, hb_pal["primary"], 1.0 - boss.hyper_warn_timer / 1.25, elapsed_time)
				elif boss.hyper_beam_timer > 0.0:
					LaserFx.beam(playfield, o7, Vector2.DOWN, len7, 13.0, hb_pal["primary"], hb_pal["secondary"], 3.0 - boss.hyper_beam_timer, boss.hyper_beam_timer, elapsed_time, int(sx))
					LaserFx.impact(playfield, Vector2(o7.x, play_max.y), 13.0, hb_pal["primary"], elapsed_time)

	if not bouncing_lasers.is_empty():
		var pulse_bl: float = 0.88 + 0.12 * sin(elapsed_time * 28.0)
		for bl in bouncing_lasers:
			var bl_dir: Vector2 = bl.vel.normalized()
			var bl_half: float = bl.length * 0.5
			var bl_tail: Vector2 = bl.pos - bl_dir * bl_half
			var bl_head: Vector2 = bl.pos + bl_dir * bl_half
			var fade_bl: float = clampf(bl.life / 0.4, 0.0, 1.0)
			var c_outer := Color(1.0, 0.10, 0.20, 0.24 * fade_bl * pulse_bl)
			var c_mid := Color(1.0, 0.16, 0.26, 0.58 * fade_bl)
			var c_body := Color(1.0, 0.06, 0.18, 0.95 * fade_bl)
			var c_core := Color(1.0, 1.0, 1.0, fade_bl)
			# Halo rojo luminiscente + línea roja simple + núcleo blanco en todo el centro
			playfield.draw_line(bl_tail, bl_head, c_outer, 12.0)
			playfield.draw_line(bl_tail, bl_head, c_mid, 7.0)
			playfield.draw_line(bl_tail, bl_head, c_body, 4.0)
			playfield.draw_line(bl_tail, bl_head, c_core, 1.6)
			playfield.draw_circle(bl_tail, 3.2, c_mid)
			playfield.draw_circle(bl_head, 3.2, c_mid)
			playfield.draw_circle(bl_tail, 1.2, c_core)
			playfield.draw_circle(bl_head, 1.2, c_core)

	if hyper_active_timer > 0.0 and selected_ship == 2:
		var pulse: float = 0.75 + 0.25 * sin(elapsed_time * 50.0)
		var beam_h: float = player_pos.y - play_min.y
		playfield.draw_rect(Rect2(player_pos.x - 32.0, play_min.y, 64.0, beam_h), Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.28 * pulse))
		playfield.draw_rect(Rect2(player_pos.x - 20.0, play_min.y, 40.0, beam_h), Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.55 * pulse))
		playfield.draw_rect(Rect2(player_pos.x - 8.0, play_min.y, 16.0, beam_h), Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.95 * pulse))

	# Disparos del jugador en blanco (COL_VANILLA)
	for b in player_bullets:
		if b.kind == 1:
			var half_w: float = b.width
			playfield.draw_rect(Rect2(b.pos.x - half_w * 1.4, b.pos.y - 16.0, half_w * 2.8, 32.0), Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.35))
			playfield.draw_rect(Rect2(b.pos.x - half_w * 0.65, b.pos.y - 15.0, half_w * 1.3, 30.0), COL_VANILLA)
		elif b.kind == 2:
			var wave_r: float = b.width + b.age * 5.0
			playfield.draw_arc(b.pos + Vector2(0, wave_r * 0.45), wave_r, -PI * 0.85, -PI * 0.15, 16, Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.45), 4.0)
			playfield.draw_arc(b.pos + Vector2(0, wave_r * 0.45), wave_r, -PI * 0.85, -PI * 0.15, 16, COL_VANILLA, 1.8)
		else:
			var dir_back: Vector2 = -b.vel.normalized()
			var r: float = b.width
			playfield.draw_circle(b.pos, r * 2.4, Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.22))
			playfield.draw_circle(b.pos + dir_back * 5.5, r * 0.9, Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.45))
			playfield.draw_circle(b.pos, r * 1.3, Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.9))
			playfield.draw_circle(b.pos, r * 0.65, COL_VANILLA)

	for pu in powerups:
		var p_col: Color = COL_STRAWBERRY
		var p_key: String = "weapon"
		if pu.type == PowerUpType.HEAL:
			p_col = COL_PISTACHIO
			p_key = "heal"
		elif pu.type == PowerUpType.ENERGY:
			p_col = COL_SKY
			p_key = "energy"
		var c_pos: Vector2 = pu.pos + Vector2(0, sin(pu.age * 8.0) * 1.5)
		var p_pulse: float = 0.85 + 0.15 * sin(pu.age * 10.0)
		var p_rot: float = pu.age * 4.5
		playfield.draw_circle(c_pos, 13.0 * p_pulse, Color(p_col.r, p_col.g, p_col.b, 0.22))
		playfield.draw_arc(c_pos, 13.5, p_rot, p_rot + PI * 1.45, 18, p_col, 1.8)
		playfield.draw_circle(c_pos + Vector2(cos(p_rot), sin(p_rot)) * 13.5, 2.2, COL_VANILLA)
		var itex: ImageTexture = _item_texs.get(p_key) as ImageTexture
		if itex != null:
			playfield.draw_texture_rect(itex, Rect2(c_pos - Vector2(10, 10), Vector2(20, 20)), false)

	# Premios Especiales ondulantes que alternan cada 1.0s (Congelar, Bomba, Campo de Fuerza)
	for sp in special_prizes:
		_draw_special_prize(sp)

	var lvl_col: Color = LEVEL_COLORS[current_level - 1]
	for e in enemies:
		_draw_enemy(e, lvl_col)
	_draw_meteors()

	var orb_pulse: float = 0.85 + 0.2 * sin(elapsed_time * 18.0)
	var b_pal: Dictionary = _get_boss_palette(boss.level if boss != null else current_level)
	var eb_prim: Color = b_pal["primary"]
	var eb_sec: Color = b_pal["secondary"]
	var eb_comp: Color = b_pal["complement"]
	var col_tail := Color(eb_sec.r, eb_sec.g, eb_sec.b, 0.45)
	var col_glow := Color(eb_sec.r, eb_sec.g, eb_sec.b, 0.28)
	for b in enemy_bullets:
		if b.style == 1:
			LaserFx.bolt(playfield, b.pos, b.vel, eb_prim, eb_sec, elapsed_time, int(b.get_instance_id() % 997))
			continue
		var tail_dir: Vector2 = -b.vel.normalized() if b.vel.length_squared() > 1.0 else Vector2.UP
		playfield.draw_line(b.pos, b.pos + tail_dir * 8.0, col_tail, b.radius * 1.4)
		playfield.draw_circle(b.pos, b.radius * 1.9 * orb_pulse, col_glow)
		playfield.draw_circle(b.pos, b.radius * 1.15, eb_prim)
		playfield.draw_circle(b.pos, b.radius * 0.55, eb_comp)

	for p in particles:
		var a: float = clampf(p.life / p.max_life, 0.0, 1.0)
		var c: Color = p.color
		c.a = a
		playfield.draw_rect(Rect2(p.pos - Vector2(p.size * 0.5, p.size * 0.5), Vector2(p.size, p.size)), c)

	for mb in magma_blasts:
		var t: float = clampf(1.0 - float(mb["timer"]) / 0.35, 0.0, 1.0)
		var r: float = float(mb["max_r"]) * (0.35 + 0.65 * t)
		var a: float = 1.0 - t
		playfield.draw_circle(mb["pos"], r, Color(1.0, 0.55, 0.0, 0.42 * a))
		playfield.draw_arc(mb["pos"], r, 0.0, TAU, 24, Color(1.0, 0.93, 0.0, 0.9 * a), 3.0)

	for nw in nova_waves:
		var nr: float = float(nw["radius"])
		var na: float = clampf(1.0 - nr / float(nw["max_r"]), 0.0, 1.0)
		playfield.draw_arc(nw["pos"], nr, 0.0, TAU, 36, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.75 * na), 6.0)
		playfield.draw_arc(nw["pos"], maxf(2.0, nr - 6.0), 0.0, TAU, 36, Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.9 * na), 2.5)

	# Barra de vida del jefe vertical y sutil al lado izquierdo
	if boss != null and boss.hp > 0:
		var bh_tot: float = 160.0
		var bx_l: float = play_min.x + 7.0
		var by_t: float = (play_min.y + play_max.y) * 0.5 - bh_tot * 0.5
		var b_ratio: float = clampf(float(boss.hp) / float(maxi(1, boss.max_hp)), 0.0, 1.0)
		var b_col: Color = _get_boss_palette(boss.level)["primary"]
		if ThemeDB.fallback_font != null:
			playfield.draw_string(ThemeDB.fallback_font, Vector2(bx_l - 1.0, by_t - 4.0), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, b_col)
		playfield.draw_rect(Rect2(bx_l, by_t, 5.0, bh_tot), Color(COL_OCEAN.r, COL_OCEAN.g, COL_OCEAN.b, 0.55))
		playfield.draw_rect(Rect2(bx_l + 1.0, by_t + bh_tot * (1.0 - b_ratio), 3.0, bh_tot * b_ratio), Color(b_col.r, b_col.g, b_col.b, 0.9))
		playfield.draw_rect(Rect2(bx_l, by_t, 5.0, bh_tot), Color(b_col.r, b_col.g, b_col.b, 0.45), false, 1.0)

	# Barras visuales graduales abajo: 1) HP (Verde), 2) HYPER BEAM (Cian), 3) WEAPON (Coral)
	if is_active or is_dying:
		var bar_font: Font = ThemeDB.fallback_font
		var by_bot: float = play_max.y - 18.0

		# 1) HP (Izquierda - Verde Menta)
		var hp_x: float = play_min.x + 12.0
		var hp_r: float = clampf(float(player_hp) / float(MAX_HP), 0.0, 1.0)
		if bar_font != null:
			playfield.draw_string(bar_font, Vector2(hp_x, by_bot - 4.0), "HP", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_PISTACHIO)
		playfield.draw_rect(Rect2(hp_x, by_bot, 60.0, 7.0), Color(COL_OCEAN.r, COL_OCEAN.g, COL_OCEAN.b, 0.85))
		if hp_r > 0.0:
			playfield.draw_rect(Rect2(hp_x + 1.0, by_bot + 1.0, 58.0 * hp_r, 5.0), COL_PISTACHIO)
		playfield.draw_rect(Rect2(hp_x, by_bot, 60.0, 7.0), COL_PISTACHIO, false, 1.0)

		# 2) HYPER BEAM (Centro - Cian Neón)
		var hx: float = (play_min.x + play_max.x) * 0.5 - 32.0
		if bar_font != null:
			playfield.draw_string(bar_font, Vector2(hx, by_bot - 4.0), _t("HIPER RAYO", "HYPER BEAM"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_SKY)
		var h_ratio: float = clampf(graze_charge / 100.0, 0.0, 1.0)
		var h_ready: bool = graze_charge >= 100.0
		var h_col: Color = (COL_VANILLA if int(elapsed_time * 12.0) % 2 == 0 else COL_SKY) if h_ready else COL_SKY
		playfield.draw_rect(Rect2(hx, by_bot, 64.0, 7.0), Color(COL_OCEAN.r, COL_OCEAN.g, COL_OCEAN.b, 0.85))
		if h_ratio > 0.0:
			playfield.draw_rect(Rect2(hx + 1.0, by_bot + 1.0, 62.0 * h_ratio, 5.0), h_col)
		playfield.draw_rect(Rect2(hx, by_bot, 64.0, 7.0), COL_VANILLA if h_ready else COL_SKY, false, 1.0)

		# 3) WEAPON (Derecha - Magenta Coral)
		var bx: float = play_max.x - 74.0
		if bar_font != null:
			playfield.draw_string(bar_font, Vector2(bx, by_bot - 4.0), _t("ARMA", "WEAPON"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_STRAWBERRY)
		for seg in range(3):
			var sx: float = bx + float(seg) * 22.0
			var fill_r: float = 1.0 if beam_tier > seg else (float(weapon_items) / 3.0 if beam_tier == seg else 0.0)
			playfield.draw_rect(Rect2(sx, by_bot, 18.0, 7.0), Color(COL_OCEAN.r, COL_OCEAN.g, COL_OCEAN.b, 0.85))
			if fill_r > 0.0:
				playfield.draw_rect(Rect2(sx + 1.0, by_bot + 1.0, 16.0 * fill_r, 5.0), COL_STRAWBERRY)
			playfield.draw_rect(Rect2(sx, by_bot, 18.0, 7.0), COL_VANILLA if beam_tier > seg else COL_STRAWBERRY, false, 1.0)

	if player_hp > 0 and not is_dying and not is_continue_prompt:
		var blink: bool = invuln_timer > 0.0 and int(invuln_timer * 18.0) % 2 == 0
		if not blink:
			var hyper_ready: bool = graze_charge >= 100.0 and hyper_active_timer <= 0.0
			if hyper_ready:
				var hpulse: float = 0.65 + 0.35 * sin(elapsed_time * 16.0)
				playfield.draw_circle(player_pos, 20.0 + sin(elapsed_time * 14.0) * 3.0, Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.28 * hpulse))
				playfield.draw_arc(player_pos, 22.0, elapsed_time * 4.0, elapsed_time * 4.0 + PI * 1.4, 20, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.9 * hpulse), 2.0)
				playfield.draw_arc(player_pos, 17.0, -elapsed_time * 5.0, -elapsed_time * 5.0 + PI * 1.2, 18, Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.9 * hpulse), 1.5)
			else:

				playfield.draw_arc(player_pos, PLAYER_GRAZE_RADIUS, 0.0, TAU, 24, Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.18), 1.0)

			var flame_h: float = 4.0 + float(int(elapsed_time * 30.0) % 4)
			var tilt_squeeze: float = 1.0 - absf(player_tilt) * 0.14
			var ship_tex: ImageTexture = _player_ship_texs.get(selected_ship) as ImageTexture
			if ship_tex != null:
				var sw: float = 28.0 * tilt_squeeze
				var sh: float = 28.0
				var mod_ship: Color = COL_VANILLA if hyper_ready else Color.WHITE
				playfield.draw_texture_rect(ship_tex, Rect2(player_pos - Vector2(sw * 0.5, sh * 0.5), Vector2(sw, sh)), false, mod_ship)
			if selected_ship == 3:
				playfield.draw_rect(Rect2(player_pos + Vector2(-5.0, 9.0), Vector2(3.0, flame_h)), COL_STRAWBERRY)
				playfield.draw_rect(Rect2(player_pos + Vector2(2.0, 9.0), Vector2(3.0, flame_h)), COL_STRAWBERRY)
			else:
				playfield.draw_rect(Rect2(player_pos + Vector2(-2.0, 10.0), Vector2(4.0, flame_h)), COL_STRAWBERRY)
			playfield.draw_circle(player_pos, PLAYER_HIT_RADIUS, COL_STRAWBERRY)
			playfield.draw_circle(player_pos, 2.0, COL_VANILLA)

		if shield_timer > 0.0:
			var spulse: float = 0.7 + 0.3 * sin(elapsed_time * 16.0)
			playfield.draw_circle(player_pos, 22.0, Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.24 * spulse))
			playfield.draw_arc(player_pos, 22.0, 0.0, TAU, 24, Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.9 * spulse), 2.2)

		if life_bar_timer > 0.0:
			var alpha: float = clampf(life_bar_timer / 0.4, 0.0, 1.0)
			var bar_w: float = 34.0
			var bar_h: float = 4.0
			var bar_pos: Vector2 = player_pos + Vector2(-bar_w * 0.5, 16.0)
			var ratio: float = clampf(float(player_hp) / float(MAX_HP), 0.0, 1.0)
			var bar_col: Color = Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, alpha) if ratio > 0.35 else Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, alpha)
			playfield.draw_rect(Rect2(bar_pos - Vector2(1, 1), Vector2(bar_w + 2, bar_h + 2)), Color(COL_OCEAN.r, COL_OCEAN.g, COL_OCEAN.b, 0.9 * alpha))
			playfield.draw_rect(Rect2(bar_pos, Vector2(bar_w * ratio, bar_h)), bar_col)

func _build_pixel_tex(rows: Array, pal: Dictionary) -> ImageTexture:
	var h: int = rows.size()
	var w: int = rows[0].length()
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		var line: String = rows[y]
		for x in range(w):
			var ch: String = line[x]
			var px: Color = pal.get(ch, Color(0, 0, 0, 0))
			img.set_pixel(x, y, px)
	return ImageTexture.create_from_image(img)

func _init_pixel_sprites() -> void:
	var ship_pal: Dictionary = {
		"D": COL_OCEAN,
		"B": COL_SKY,
		"G": COL_PISTACHIO,
		"A": COL_APRICOT,
		"W": COL_VANILLA,
		"R": COL_STRAWBERRY
	}
	_player_ship_texs[1] = _build_pixel_tex([
		".......DD.......",
		"......DWWD......",
		"......DWWWD.....",
		".....DWBBWD.....",
		".....DWDDWD.....",
		"....DBWWWWBD....",
		"...DBBWWWWBBD...",
		"..DBBWWDDWWBBD..",
		".DBBWWDRRDWWBBD.",
		"DRBBWWDRRDWWBBRD",
		"DRBWWWWWWWWWWBRD",
		"DDBBWWWWWWWWBBDD",
		"..DDBBWWWWBBDD..",
		"....DDWWWWDD....",
		".....DD..DD.....",
		"................"
	], ship_pal)
	_player_ship_texs[2] = _build_pixel_tex([
		".......DD.......",
		"......DWWD......",
		"..DD..DWWD..DD..",
		".DGGD.DWWD.DGGD.",
		".DGGDDWDDWDDGGD.",
		".DGGDWGGGGWDGGD.",
		".DGGDWGWWGWDGGD.",
		"DDGGDWGWWGWDGGDD",
		"DGGGDWDRRDWDGGGD",
		"DGGGDWDRRDWDGGGD",
		"DGGGGWWWWWWGGGGD",
		".DDGGWWWWWWGGDD.",
		"...DDWWWWWWDD...",
		"....DDWWWWDD....",
		".....DD..DD.....",
		"................"
	], ship_pal)
	_player_ship_texs[3] = _build_pixel_tex([
		"......DDDD......",
		".....DWWWWD.....",
		"....DWWBBWWD....",
		"...DWWDDDDWWD...",
		"..DAAWWBBWWAAD..",
		".DAAWWDRRDWWAAD.",
		"DAAAWWDRRDWWAAAD",
		"DAAWWWWWWWWWWAAAD".substr(0, 16),
		"DAAWWDDDDDDWWAAD",
		"DDAAWDDDDDDWAADD",
		".DDAA......AADD.",
		"..DDD......DDD..",
		"..DRD......DRD..",
		"...D........D...",
		"................",
		"................"
	], ship_pal)
	_item_texs["weapon"] = _build_pixel_tex([
		"....DDDDDDDD....",
		"..DDRRRRRRRRDD..",
		".DRRWWWWWWWWRRD.",
		".DRWWRRRRRRWWRD.",
		".DRWRRDRRDRRWRD.",
		".DRWRRDRRDRRWRD.",
		".DRWRRDWWDRRWRD.",
		".DRWRRDWWDRRWRD.",
		".DRWRWWRRWWRWRD.",
		".DRRRWWRRWWRRRD.",
		".DRRRRRRRRRRRRD.",
		"..DDRRRRRRRRDD..",
		"....DDDDDDDD....",
		"................",
		"................",
		"................"
	], ship_pal)
	_item_texs["heal"] = _build_pixel_tex([
		"................",
		"..DDDD....DDDD..",
		".DGGGGD..DGGGGD.",
		"DGGWWGGDDGGGGGGD",
		"DGWGGGGGGGGGGGGD",
		"DGGGGGGGGGGGGGGD",
		"DGGGGGGGGGGGGGGD",
		".DGGGGGGGGGGGGD.",
		"..DGGGGGGGGGGD..",
		"...DGGGGGGGGD...",
		"....DGGGGGGD....",
		".....DGGGGD.....",
		"......DGGD......",
		".......DD.......",
		"................",
		"................"
	], ship_pal)
	_item_texs["energy"] = _build_pixel_tex([
		".......DDDD.....",
		"......DBBBD.....",
		".....DBBWBD.....",
		"....DBBWWBD.....",
		"...DBBWWBD......",
		"..DBBWWBBDDDD...",
		"..DBBWWWWWWBBD..",
		"..DDDDDBBWWBD...",
		"......DBBWBD....",
		".....DBBWBD.....",
		"....DBBWBD......",
		"....DBBBD.......",
		"....DDDD........",
		"................",
		"................",
		"................"
	], ship_pal)
	_item_texs["freeze"] = _build_pixel_tex([
		".......DD.......",
		"......DWWD......",
		"...DD.DBBD.DD...",
		"..DBBDBWWBDBBD..",
		"...DDBBWWBBDD...",
		".DD..DBWWBD..DD.",
		"DBBBDWWWWWWDBBBD",
		"DBBBDWWWWWWDBBBD",
		".DD..DBWWBD..DD.",
		"...DDBBWWBBDD...",
		"..DBBDBWWBDBBD..",
		"...DD.DBBD.DD...",
		"......DWWD......",
		".......DD.......",
		"................",
		"................"
	], ship_pal)
	_item_texs["bomb"] = _build_pixel_tex([
		".........DD.....",
		"........DWW.....",
		".......DAAD.....",
		"......DDDD......",
		"....DDRRRRDD....",
		"...DRRRRRRRRD...",
		"..DRRWWWRRRRRD..",
		"..DRWWRRRRRRRD..",
		"..DRRRRRRRRRRD..",
		"..DRRRRRRRRRRD..",
		"..DRRRRRRRRRRD..",
		"...DRRRRRRRRD...",
		"....DDRRRRDD....",
		"......DDDD......",
		"................",
		"................"
	], ship_pal)
	_item_texs["shield"] = _build_pixel_tex([
		"....DDDDDDDD....",
		"..DDGGGGGGGGDD..",
		".DGGWWWWWWWWGGD.",
		".DGWGDDDDDDGWGD.",
		".DGGGDGGGGDGGGD.",
		".DGGGDGWWGDGGGD.",
		".DGGGDGWWGDGGGD.",
		"..DGGDGGGGDGGD..",
		"..DGGDDDDDDGGD..",
		"...DGGGGGGGGD...",
		"....DGGGGGGD....",
		".....DGGGGD.....",
		"......DGGD......",
		".......DD.......",
		"................",
		"................"
	], ship_pal)

func _draw_enemy(e: EnemyData, _lvl_col: Color) -> void:
	var pos: Vector2 = e.pos.round()
	var rotated_180: bool = e.type == EnemyType.DASHER and e.from_side == 0 and e.state == 2
	if rotated_180:
		playfield.draw_set_transform(pos, PI, Vector2.ONE)
		pos = Vector2.ZERO
	var lvl: int = clampi(current_level, 1, MAX_LEVELS)
	var charging: bool = e.type == EnemyType.KAMIKAZE and e.state == 1
	var white: bool = e.flash > 0.2 or (charging and int(elapsed_time * 24.0) % 2 == 0)
	var firing_soon: bool = e.fire_timer < 0.20 and e.type != EnemyType.KAMIKAZE

	var ship: String = EnemySprites.NAMES[0]
	match e.type:
		EnemyType.KAMIKAZE:
			ship = "kamikaze"
		EnemyType.SQUAD:
			ship = "squad"
		EnemyType.DASHER:
			ship = "dasher"
		EnemyType.SNIPER:
			ship = "sniper"
		EnemyType.FORTRESS:
			ship = "fortress"
	var tex: Texture2D = EnemySprites.get_tex(lvl, ship, white)
	if tex == null:
		return
	var size: Vector2 = tex.get_size()
	var top_left: Vector2 = pos - (size * 0.5).floor()

	# Propulsores (detrás de la nave, apuntan hacia arriba)
	var b_pal: Dictionary = _get_boss_palette(lvl)
	var flame_col: Color = b_pal["secondary"]
	var flame_core: Color = b_pal["complement"]
	var flame_h: float = 4.0 + 2.0 * float(int(elapsed_time * 18.0 + e.phase) % 3) + (4.0 if charging else 0.0)
	var jets: Array[float] = [0.0]
	if e.type == EnemyType.DASHER or e.type == EnemyType.SNIPER:
		jets = [-6.0, 6.0]
	elif e.type == EnemyType.FORTRESS:
		jets = [-12.0, 12.0]
	for jx: float in jets:
		var base_y: float = top_left.y + 8.0
		playfield.draw_rect(Rect2(pos.x + jx - 4.0, base_y - flame_h - 4.0, 8.0, flame_h + 4.0), flame_col)
		playfield.draw_rect(Rect2(pos.x + jx - 2.0, base_y - flame_h, 4.0, flame_h), flame_core)

	playfield.draw_texture(tex, top_left)

	# Aviso de disparo: destello en la boca de fuego
	if firing_soon and int(elapsed_time * 20.0) % 2 == 0:
		var muzzle: Vector2 = Vector2(pos.x, top_left.y + size.y - 4.0)
		playfield.draw_rect(Rect2(muzzle - Vector2(2.0, 1.0), Vector2(4.0, 2.0)), COL_VANILLA)
		playfield.draw_rect(Rect2(muzzle - Vector2(1.0, 2.0), Vector2(2.0, 4.0)), COL_VANILLA)

	if rotated_180:
		playfield.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Aviso y hyper-rayo enemigo con la paleta del jefe del nivel
	var muzzle_pos: Vector2 = e.pos.round() + Vector2(0.0, 10.0)
	var beam_prim: Color = b_pal["primary"]
	var beam_sec: Color = b_pal["secondary"]
	if e.type == EnemyType.SNIPER and (e.ai_flags & LevelTactics.AI_PRISM_LASER) == 0:
		if e.hyper_beam_timer > 0.0:
			LaserFx.muzzle(playfield, muzzle_pos, beam_prim, elapsed_time)
		return
	var beam_len: float = play_max.y - muzzle_pos.y
	var e_hw: float = 8.0 if e.type == EnemyType.FORTRESS else 6.0
	if e.hyper_warn_timer > 0.0:
		LaserFx.warning(playfield, muzzle_pos, Vector2.DOWN, beam_len, e_hw, beam_prim, 1.0 - e.hyper_warn_timer / 0.9, elapsed_time)
	elif e.hyper_beam_timer > 0.0:
		var dur: float = 2.6 if e.type == EnemyType.FORTRESS else 1.05
		LaserFx.beam(playfield, muzzle_pos, Vector2.DOWN, beam_len, e_hw, beam_prim, beam_sec, dur - e.hyper_beam_timer, e.hyper_beam_timer, elapsed_time, int(e.phase * 100.0))
		LaserFx.impact(playfield, Vector2(muzzle_pos.x, play_max.y), e_hw, beam_prim, elapsed_time)

func _spawn_meteor() -> void:
	var x_min: float = play_min.x + 32.0
	var x_max: float = play_max.x - 32.0
	var r: float = randf_range(22.0, 28.0)
	var kind: int = randi() % 2
	meteors.append({
		"pos": Vector2(randf_range(x_min, x_max), play_min.y - 32.0),
		"speed": randf_range(190.0, 245.0),
		"hp": 7,
		"max_hp": 7,
		"radius": r,
		"kind": kind,
		"rot": randf() * TAU,
		"rot_speed": randf_range(-1.4, 1.4),
		"flash": 0.0,
	})

func _update_meteors(delta: float) -> void:
	meteor_fx.update(delta, meteors)
	for i in range(meteors.size() - 1, -1, -1):
		var m: Dictionary = meteors[i]
		m["pos"] = (m["pos"] as Vector2) + Vector2(0.0, float(m["speed"]) * delta)
		m["rot"] = float(m["rot"]) + float(m["rot_speed"]) * delta
		m["flash"] = maxf(0.0, float(m["flash"]) - delta * 8.0)

		var mpos: Vector2 = m["pos"] as Vector2
		var mrad: float = float(m["radius"])
		var destroyed: bool = false

		# Destrucción por Hyper-ataque de cualquiera de las 3 naves
		if hyper_active_timer > 0.0:
			var hyper_hit: bool = false
			if selected_ship == 1 and mpos.distance_squared_to(player_pos) <= (150.0 + mrad) * (150.0 + mrad):
				hyper_hit = true
			elif selected_ship == 2 and mpos.y < player_pos.y and absf(mpos.x - player_pos.x) <= 24.0 + mrad:
				hyper_hit = true
			elif selected_ship == 3 and mpos.y > play_min.y:
				hyper_hit = true
			if hyper_hit:
				add_score(fx.kill(mpos, 150, Color("#D98245")))
				_spawn_explosion(mpos, Color("#D98245"), 12)
				RetroAudio.play_explosion()
				Haptics.pulse_light()
				meteors.remove_at(i)
				continue

		# Colisión con balas del jugador: reduce velocidad hasta explotar
		for b_i in range(player_bullets.size() - 1, -1, -1):
			var b: PlayerBulletData = player_bullets[b_i]
			if b.pos.distance_squared_to(mpos) <= (mrad + 4.0) * (mrad + 4.0):
				_swap_remove(player_bullets, b_i)
				m["hp"] = int(m["hp"]) - 1
				m["speed"] = maxf(22.0, float(m["speed"]) * 0.76)
				m["flash"] = 1.0
				_spawn_explosion(b.pos, Color("#C98A5B"), 3)
				if int(m["hp"]) <= 0:
					add_score(fx.kill(mpos, 150, Color("#D98245")))
					_spawn_explosion(mpos, Color("#D98245"), 12)
					RetroAudio.play_explosion()
					Haptics.pulse_light()
					_add_shake(0.18)
					meteors.remove_at(i)
					destroyed = true
					break
		if destroyed:
			continue

		# Colisión con el jugador
		if not is_dying and invuln_timer <= 0.0 and shield_timer <= 0.0:
			if mpos.distance_squared_to(player_pos) <= (mrad + 8.0) * (mrad + 8.0):
				_damage_player(2)
				_spawn_explosion(mpos, Color("#D98245"), 10)
				meteors.remove_at(i)
				continue

		if mpos.y > play_max.y + 34.0:
			meteors.remove_at(i)

func _draw_meteors() -> void:
	playfield.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	meteor_fx.draw(playfield, meteors, elapsed_time)

func _draw_special_prize(sp: SpecialPrizeData) -> void:
	var stype: SpecialType = sp.get_current_type()
	var pos: Vector2 = sp.pos
	var pulse: float = 0.85 + 0.15 * sin(sp.age * 10.0)

	var col: Color = COL_SKY     # FREEZE
	var s_key: String = "freeze"
	if stype == SpecialType.BOMB:
		col = COL_STRAWBERRY           # BOMB
		s_key = "bomb"
	elif stype == SpecialType.SHIELD:
		col = COL_PISTACHIO         # SHIELD
		s_key = "shield"

	var sp_rot: float = sp.age * 4.5
	playfield.draw_circle(pos, 15.0 * pulse, Color(col.r, col.g, col.b, 0.24))
	playfield.draw_arc(pos, 15.5, sp_rot, sp_rot + PI * 1.45, 20, col, 2.0)
	playfield.draw_circle(pos + Vector2(cos(sp_rot), sin(sp_rot)) * 15.5, 2.4, COL_VANILLA)
	var stex: ImageTexture = _item_texs.get(s_key) as ImageTexture
	if stex != null:
		playfield.draw_texture_rect(stex, Rect2(pos - Vector2(11, 11), Vector2(22, 22)), false)

func _init_story_overlay() -> void:
	if not hud_root:
		return
	_story_dimmer = ColorRect.new()
	_story_dimmer.name = "StoryDimmer"
	_story_dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_story_dimmer.color = BOSS_BG_COLORS[0]
	_story_dimmer.visible = false
	_story_dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_root.add_child(_story_dimmer)

	_story_margin = MarginContainer.new()
	_story_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_story_margin.add_theme_constant_override("margin_left", 0)
	_story_margin.add_theme_constant_override("margin_right", 0)
	_story_margin.add_theme_constant_override("margin_top", 13)
	_story_margin.add_theme_constant_override("margin_bottom", 36)
	_story_dimmer.add_child(_story_margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_story_margin.add_child(vbox)

	# Contenedor superior con 10% de padding horizontal
	_story_top_pad = MarginContainer.new()
	_story_top_pad.add_theme_constant_override("margin_left", 36)
	_story_top_pad.add_theme_constant_override("margin_right", 36)
	vbox.add_child(_story_top_pad)

	var top_vbox := VBoxContainer.new()
	top_vbox.add_theme_constant_override("separation", 4)
	_story_top_pad.add_child(top_vbox)

	# 1. Icono superior de precaución
	_story_caution_icon = TextureRect.new()
	_story_caution_icon.custom_minimum_size = Vector2(0.0, 38.0)
	_story_caution_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_story_caution_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/backgrounds/caution.png"):
		_story_caution_icon.texture = load("res://assets/backgrounds/caution.png")
	top_vbox.add_child(_story_caution_icon)

	# 2. Solo Nombre del jefe y Poder/Habilidad arriba
	_story_title_label = Label.new()
	_story_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_title_label.add_theme_font_size_override("font_size", 13)
	_story_title_label.add_theme_color_override("font_color", Color.WHITE)
	top_vbox.add_child(_story_title_label)

	_story_power_label = Label.new()
	_story_power_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story_power_label.add_theme_font_size_override("font_size", 9)
	_story_power_label.add_theme_color_override("font_color", Color("#8CE657"))
	top_vbox.add_child(_story_power_label)

	# 3. Imagen del jefe al 100% del ancho
	_story_portrait = TextureRect.new()
	_story_portrait.custom_minimum_size = Vector2(0.0, 210.0)
	_story_portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_story_portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_story_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_story_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_story_portrait.clip_contents = true
	vbox.add_child(_story_portrait)

	# 4. Contenedor con ~10% de padding horizontal para descripciones y botón
	var bottom_pad := MarginContainer.new()
	bottom_pad.add_theme_constant_override("margin_left", 36)
	bottom_pad.add_theme_constant_override("margin_right", 36)
	vbox.add_child(bottom_pad)

	var bottom_vbox := VBoxContainer.new()
	bottom_vbox.add_theme_constant_override("separation", 8)
	bottom_pad.add_child(bottom_vbox)

	var desc_panel := PanelContainer.new()
	var desc_style := StyleBoxFlat.new()
	desc_style.bg_color = Color(0.05, 0.02, 0.12, 0.85)
	desc_style.border_color = Color.WHITE
	desc_style.set_border_width_all(2)
	desc_style.set_corner_radius_all(8)
	desc_style.set_content_margin_all(8)
	desc_panel.add_theme_stylebox_override("panel", desc_style)
	bottom_vbox.add_child(desc_panel)

	var desc_vbox := VBoxContainer.new()
	desc_vbox.add_theme_constant_override("separation", 4)
	desc_panel.add_child(desc_vbox)

	_story_text_label = Label.new()
	_story_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_text_label.add_theme_font_size_override("font_size", 9)
	_story_text_label.add_theme_color_override("font_color", Color.WHITE)
	desc_vbox.add_child(_story_text_label)

	_story_warn_label = Label.new()
	_story_warn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story_warn_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_warn_label.add_theme_font_size_override("font_size", 9)
	_story_warn_label.add_theme_color_override("font_color", Color("#E8F568"))
	desc_vbox.add_child(_story_warn_label)

	# 5. Botón CONTINUAR
	_story_continue_btn = Button.new()
	_story_continue_btn.text = _t("CONTINUAR", "CONTINUE")
	_story_continue_btn.custom_minimum_size = Vector2(0.0, 34.0)
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color("#6E9E26")
	btn_style.border_color = Color.WHITE
	btn_style.set_border_width_all(2)
	btn_style.set_corner_radius_all(8)
	_story_continue_btn.add_theme_stylebox_override("normal", btn_style)
	_story_continue_btn.add_theme_color_override("font_color", Color.WHITE)
	_story_continue_btn.add_theme_font_size_override("font_size", 12)
	_story_continue_btn.pressed.connect(_on_story_continue_pressed)
	bottom_vbox.add_child(_story_continue_btn)

const BOSS_BG_COLORS: Array[Color] = [
	Color("#14002e"), # 1: Zyrax
	Color("#420108"), # 2: Imperio Escama
	Color("#07012f"), # 3: Emperador de Hielo
	Color("#2c0110"), # 4: Gólem de Magma
	Color("#030325"), # 5: Ángel Cibernético
	Color("#1d001a"), # 6: Drakor
	Color("#170013"), # 7: Taron
	Color("#011416"), # 8: Vylan
	Color("#13001e"), # 9: Krysthal
	Color("#21002e"), # 10: Zoltar
	Color("#250030"), # 11: Emperador del Vacío
]
const BOSS_POWERS_ES: Array[String] = [
	"ENJAMBRE ÁCIDO",
	"FURIA DRACÓNICA",
	"TORMENTA CRIOGÉNICA",
	"NÚCLEO DE MAGMA",
	"JUICIO CIBERNÉTICO",
	"CAÑÓN DEL CAOS",
	"FÉNIX INCANDESCENTE",
	"ENJAMBRE CORROSIVO",
	"PRISMA CRISTALINO",
	"SINGULARIDAD OSCURA",
	"DOMINIO DEL VACÍO",
]
const BOSS_POWERS_EN: Array[String] = [
	"ACID SWARM",
	"DRACONIC FURY",
	"CRYOGENIC STORM",
	"MAGMA CORE",
	"CYBERNETIC JUDGMENT",
	"CHAOS CANNON",
	"BLAZING PHOENIX",
	"CORROSIVE SWARM",
	"CRYSTAL PRISM",
	"DARK SINGULARITY",
	"VOID DOMINION",
]
var _story_margin: MarginContainer = null
var _story_top_pad: MarginContainer = null
var _story_caution_icon: TextureRect = null
var _story_alert_label: Label = null
var _story_power_label: Label = null
var _story_warn_label: Label = null
var _victory_dimmer: ColorRect = null
var _victory_portrait: TextureRect = null
var _victory_title_label: Label = null
var _victory_desc_label: Label = null
var _victory_score_label: Label = null
var _victory_record_label: Label = null
var _victory_retry_btn: Button = null
var _victory_finish_btn: Button = null

func _init_victory_overlay() -> void:
	if _victory_dimmer != null or not hud_root:
		return
	_victory_dimmer = ColorRect.new()
	_victory_dimmer.name = "VictoryDimmer"
	_victory_dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_victory_dimmer.color = Color("#05042f")
	_victory_dimmer.visible = false
	_victory_dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_root.add_child(_victory_dimmer)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 0)
	margin.add_theme_constant_override("margin_right", 0)
	margin.add_theme_constant_override("margin_top", 0)
	margin.add_theme_constant_override("margin_bottom", 36)
	_victory_dimmer.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	_victory_portrait = TextureRect.new()
	_victory_portrait.custom_minimum_size = Vector2(0.0, 220.0)
	_victory_portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_victory_portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_victory_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_victory_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_victory_portrait.clip_contents = true
	if ResourceLoader.exists("res://assets/nueva-interface/end_final.png"):
		_victory_portrait.texture = load("res://assets/nueva-interface/end_final.png") as Texture2D
	vbox.add_child(_victory_portrait)

	var bottom_pad := MarginContainer.new()
	bottom_pad.add_theme_constant_override("margin_left", 36)
	bottom_pad.add_theme_constant_override("margin_right", 36)
	vbox.add_child(bottom_pad)

	var bottom_vbox := VBoxContainer.new()
	bottom_vbox.add_theme_constant_override("separation", 8)
	bottom_pad.add_child(bottom_vbox)

	var desc_panel := PanelContainer.new()
	var desc_style := StyleBoxFlat.new()
	desc_style.bg_color = Color(0.05, 0.02, 0.12, 0.85)
	desc_style.border_color = Color.WHITE
	desc_style.set_border_width_all(2)
	desc_style.set_corner_radius_all(8)
	desc_style.set_content_margin_all(10)
	desc_panel.add_theme_stylebox_override("panel", desc_style)
	bottom_vbox.add_child(desc_panel)

	var desc_vbox := VBoxContainer.new()
	desc_vbox.add_theme_constant_override("separation", 5)
	desc_panel.add_child(desc_vbox)

	_victory_title_label = Label.new()
	_victory_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_victory_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_victory_title_label.add_theme_font_size_override("font_size", 11)
	_victory_title_label.add_theme_color_override("font_color", COL_PISTACHIO)
	desc_vbox.add_child(_victory_title_label)

	_victory_desc_label = Label.new()
	_victory_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_victory_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_victory_desc_label.add_theme_font_size_override("font_size", 9)
	_victory_desc_label.add_theme_color_override("font_color", Color.WHITE)
	desc_vbox.add_child(_victory_desc_label)

	_victory_score_label = Label.new()
	_victory_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_victory_score_label.add_theme_font_size_override("font_size", 10)
	_victory_score_label.add_theme_color_override("font_color", COL_VANILLA)
	desc_vbox.add_child(_victory_score_label)

	_victory_record_label = Label.new()
	_victory_record_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_victory_record_label.add_theme_font_size_override("font_size", 9)
	_victory_record_label.add_theme_color_override("font_color", COL_STRAWBERRY)
	_victory_record_label.visible = false
	desc_vbox.add_child(_victory_record_label)

	_victory_retry_btn = Button.new()
	_victory_retry_btn.custom_minimum_size = Vector2(0.0, 34.0)
	var retry_style := StyleBoxFlat.new()
	retry_style.bg_color = COL_STRAWBERRY.darkened(0.1)
	retry_style.border_color = Color.WHITE
	retry_style.set_border_width_all(2)
	retry_style.set_corner_radius_all(8)
	_victory_retry_btn.add_theme_stylebox_override("normal", retry_style)
	_victory_retry_btn.add_theme_stylebox_override("hover", retry_style)
	_victory_retry_btn.add_theme_stylebox_override("focus", retry_style)
	_victory_retry_btn.add_theme_color_override("font_color", Color.WHITE)
	_victory_retry_btn.add_theme_font_size_override("font_size", 11)
	_victory_retry_btn.pressed.connect(_on_retry_pressed)
	bottom_vbox.add_child(_victory_retry_btn)

	_victory_finish_btn = Button.new()
	_victory_finish_btn.custom_minimum_size = Vector2(0.0, 32.0)
	var finish_style := StyleBoxFlat.new()
	finish_style.bg_color = Color("#3D6F8E")
	finish_style.border_color = Color.WHITE
	finish_style.set_border_width_all(2)
	finish_style.set_corner_radius_all(8)
	_victory_finish_btn.add_theme_stylebox_override("normal", finish_style)
	_victory_finish_btn.add_theme_stylebox_override("hover", finish_style)
	_victory_finish_btn.add_theme_stylebox_override("focus", finish_style)
	_victory_finish_btn.add_theme_color_override("font_color", Color.WHITE)
	_victory_finish_btn.add_theme_font_size_override("font_size", 10)
	_victory_finish_btn.pressed.connect(_on_exit_pressed)
	bottom_vbox.add_child(_victory_finish_btn)

func _show_victory_overlay(is_new_record: bool) -> void:
	_init_victory_overlay()
	if _victory_dimmer == null:
		return
	var es: bool = _is_es()
	_victory_title_label.text = "¡FINAL FELIZ · GALAXIA A SALVO!" if es else "HAPPY ENDING · GALAXY SAVED!"
	var end_story: String = String(STORY_DATA[MAX_LEVELS - 1]["defeat"] if es else STORY_DATA_EN[MAX_LEVELS - 1]["defeat"]).to_upper()
	_victory_desc_label.text = end_story
	_victory_score_label.text = (_t("SCORE FINAL: %06d", "FINAL SCORE: %06d")) % current_score
	_victory_record_label.text = _t("¡NUEVO RÉCORD!", "NEW RECORD!")
	_victory_record_label.visible = is_new_record
	_victory_retry_btn.text = _t("VOLVER A JUGAR", "PLAY AGAIN")
	_victory_finish_btn.text = _t("FINALIZAR", "FINISH")
	_victory_dimmer.visible = true
	_victory_retry_btn.grab_focus()

func _show_story_card(lvl: int, is_intro: bool) -> void:
	if not _story_dimmer:
		return
	is_story_card = true
	_story_is_intro = is_intro
	var idx: int = clampi(lvl - 1, 0, STORY_DATA.size() - 1)
	var data: Dictionary = STORY_DATA[idx] if _is_es() else STORY_DATA_EN[idx]
	_story_dimmer.color = BOSS_BG_COLORS[idx]
	if _story_margin:
		_story_margin.add_theme_constant_override("margin_top", 13 if is_intro else 0)
	if _story_top_pad:
		_story_top_pad.visible = is_intro
	if _story_caution_icon:
		_story_caution_icon.visible = is_intro
	if _story_alert_label:
		_story_alert_label.text = _t("AMENAZA DETECTADA", "THREAT DETECTED") if is_intro else _t("VILLANO DERROTADO", "VILLAIN DEFEATED")
		_story_alert_label.add_theme_color_override("font_color", Color("#FF3B8D") if is_intro else COL_PISTACHIO)
	_story_title_label.visible = is_intro
	_story_title_label.text = String(data.get("villain", "")).to_upper()
	var boss_rep_col: Color = _get_boss_palette(lvl)["primary"]
	if _story_power_label:
		_story_power_label.visible = is_intro
		_story_power_label.text = BOSS_POWERS_ES[idx] if _is_es() else BOSS_POWERS_EN[idx]
		_story_power_label.add_theme_color_override("font_color", boss_rep_col)
	if _story_warn_label:
		_story_warn_label.add_theme_color_override("font_color", boss_rep_col)
	if _story_continue_btn:
		if not is_intro and lvl >= MAX_LEVELS:
			_story_continue_btn.text = _t("GRACIAS POR JUGAR", "THANK YOU FOR PLAYING")
		else:
			_story_continue_btn.text = _t("CONTINUAR", "CONTINUE")
		var dyn_btn := StyleBoxFlat.new()
		dyn_btn.bg_color = boss_rep_col.darkened(0.25)
		dyn_btn.border_color = Color.WHITE
		dyn_btn.set_border_width_all(2)
		dyn_btn.set_corner_radius_all(8)
		_story_continue_btn.add_theme_stylebox_override("normal", dyn_btn)
		_story_continue_btn.add_theme_stylebox_override("hover", dyn_btn)
		_story_continue_btn.add_theme_stylebox_override("focus", dyn_btn)

	var full_txt: String = String(data.get("intro" if is_intro else "defeat", ""))
	var split_idx: int = full_txt.find("¡")
	var top_txt: String = full_txt
	var warn_txt: String = ""
	if split_idx > 0:
		top_txt = full_txt.substr(0, split_idx).strip_edges()
		warn_txt = full_txt.substr(split_idx).strip_edges()
	else:
		var dot_idx: int = full_txt.rfind(". ")
		if dot_idx > 0:
			top_txt = full_txt.substr(0, dot_idx + 1).strip_edges()
			warn_txt = full_txt.substr(dot_idx + 2).strip_edges()
	_story_text_label.text = top_txt.to_upper()
	if not warn_txt.is_empty() and _story_warn_label:
		_story_warn_label.text = warn_txt.to_upper()
		_story_warn_label.visible = true
	elif _story_warn_label:
		_story_warn_label.visible = false

	var img_path: String = "res://assets/nueva-interface/%d-fondo-jefe-level%d.png" % [lvl, lvl] if is_intro else "res://assets/nueva-interface/%d-fondo-jefe-level%d_defeat.png" % [lvl, lvl]
	if ResourceLoader.exists(img_path):
		_story_portrait.texture = load(img_path)
		_story_portrait.visible = true
	else:
		_story_portrait.texture = null
		_story_portrait.visible = false

	_story_dimmer.visible = true
	if _story_continue_btn:
		_story_continue_btn.grab_focus()

func _on_story_continue_pressed() -> void:
	if not is_story_card:
		return
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	is_story_card = false
	_story_dimmer.visible = false
	if _story_is_intro:
		is_active = true
		level_intro_timer = 1.6
		var sec_name: String = _get_level_name(current_level)
		_show_banner(_t("MISIÓN %d:\n%s", "MISSION %d:\n%s") % [current_level, sec_name], COL_SKY, 1.8, 16)
		_play_level_music(current_level)
	else:
		if current_level >= MAX_LEVELS:
			_show_end_screen(true)
		else:
			_start_victory_flyout()
