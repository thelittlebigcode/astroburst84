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
const HIT_DAMAGE: int = 25
const HEAL_AMOUNT: int = 35
const MAX_LEVELS: int = 7
const MAX_CONTINUES: int = 3

const MEDIO_REQ: int = 3
const SUPER_REQ: int = 2
const MEDIO_DURATION: float = 20.0
const SUPER_DURATION: float = 10.0

const GAME_MUSIC_PATH: String = "res://assets/backgrounds/music-1.mp3"

enum EnemyType { PAWN, KAMIKAZE, FORTRESS, SQUAD, DASHER, SNIPER }
enum PowerUpType { WEAPON, HEAL, ENERGY }
enum SpecialType { FREEZE, BOMB, SHIELD }

const LEVEL_NAMES: Array[String] = [
	"GALAXIA CENTRY",
	"NEBULOSA VORTEX",
	"ABISMO ESTELAR",
	"CINTURÓN KRONOS",
	"ESTRELLA CARMESÍ",
	"PORTAL ANDRÓMEDA",
	"ECLIPSE OMEGA"
]

const LEVEL_COLORS: Array[Color] = [
	COL_STRAWBERRY,
	COL_APRICOT,
	COL_PISTACHIO,
	COL_SKY,
	COL_STRAWBERRY,
	COL_APRICOT,
	COL_STRAWBERRY
]

const LEVEL_BG_TOP_COLORS: Array[Color] = [
	Color(0.035, 0.020, 0.105), # Violeta profundo
	Color(0.060, 0.015, 0.090), # Magenta noche
	Color(0.015, 0.045, 0.080), # Azul abismo
	Color(0.060, 0.035, 0.015), # Bronce espacial
	Color(0.085, 0.012, 0.035), # Carmesí oscuro
	Color(0.010, 0.055, 0.060), # Teal profundo
	Color(0.030, 0.012, 0.085)  # Eclipse índigo
]

const LEVEL_BG_BOTTOM_COLORS: Array[Color] = [
	Color(0.20, 0.045, 0.25),
	Color(0.28, 0.035, 0.19),
	Color(0.025, 0.115, 0.16),
	Color(0.22, 0.105, 0.035),
	Color(0.29, 0.035, 0.11),
	Color(0.025, 0.16, 0.14),
	Color(0.12, 0.025, 0.23)
]

const BOSS_SPECIAL_HP_THRESHOLDS: Array[float] = [0.90, 0.70, 0.50, 0.30, 0.20, 0.10, 0.05]

const BOSS_NAMES: Array[String] = [
	"IRON VANGUARD",
	"NEON HYDRA",
	"PHANTOM VIPER",
	"BIO-LEVIATHAN",
	"SOLAR TITAN",
	"CRIMSON CITADEL",
	"OMEGA ECLIPSE"
]

const BOSS_PALETTES: Array[Dictionary] = [
	{"primary": Color("#7CFF00"), "secondary": Color("#9D00FF"), "complement": Color("#E6FF99")}, # 1 Zyrax
	{"primary": Color("#FF4500"), "secondary": Color("#D50000"), "complement": Color("#FFD600")}, # 2 Kragor
	{"primary": Color("#00E5FF"), "secondary": Color("#0066FF"), "complement": Color("#E0FFFF")}, # 3 Crion
	{"primary": Color("#FF8C00"), "secondary": Color("#FF2A00"), "complement": Color("#FFEE00")}, # 4 Vulkan
	{"primary": Color("#0099FF"), "secondary": Color("#B0C4DE"), "complement": Color("#00FFFF")}, # 5 Unit-09
	{"primary": Color("#FF00CC"), "secondary": Color("#FF4500"), "complement": Color("#7A00CC")}, # 6 Zoltar
	{"primary": Color("#FF1744"), "secondary": Color("#AA00FF"), "complement": Color("#FFC400")}  # 7 Omega-Core
]

func _get_boss_palette(lvl: int) -> Dictionary:
	return BOSS_PALETTES[clampi(lvl - 1, 0, BOSS_PALETTES.size() - 1)]

func _get_boss3_beam_spread() -> float:
	if boss == null or boss.hyper_warn_timer > 0.0:
		return deg_to_rad(45.0)
	var elapsed_beam: float = clampf(2.2 - boss.hyper_beam_timer, 0.0, 0.6)
	return lerpf(deg_to_rad(45.0), deg_to_rad(30.0), elapsed_beam / 0.6)

func _is_es() -> bool:
	return TranslationServer.get_locale().begins_with("es")

func _t(es_txt: String, en_txt: String) -> String:
	return es_txt if _is_es() else en_txt

const STORY_DATA_EN: Array[Dictionary] = [
	{
		"villain": "COMMANDER ZYRAX · ACID SWARM",
		"intro": "Commander Zyrax leads the insectoid swarm in his biomechanical wasp ship. Dodge his acid stingers!",
		"defeat": "Zyrax's translucent wings shatter in the void. The Hive Sector is clear."
	},
	{
		"villain": "WARLORD KRAGOR · PLASMA SCALE",
		"intro": "Kragor commands the reptilian fleet with twin plasma cannons. Break through his armored scales!",
		"defeat": "Kragor's plasma core collapses. The Reptilian Sector falls silent."
	},
	{
		"villain": "CRION · CRYSTAL SOVEREIGN",
		"intro": "Crion freezes the stars with converging crystal laser beams. Watch the closing angles!",
		"defeat": "Crion's crystal spires fracture into stardust. The Frost Sector is free."
	},
	{
		"villain": "VULKAN · MAGMA TITAN",
		"intro": "Vulkan erupts from the volcanic core, hurling exploding magma bombs. Stay clear of the blast!",
		"defeat": "Vulkan's molten reactor cools into dark stone. The Magma Sector is secured."
	},
	{
		"villain": "UNIT-09 · LASER SENTINEL",
		"intro": "Unit-09 locks onto targets with dual orbital laser pods. Move when the guide lines flash!",
		"defeat": "Unit-09's optical matrix powers down. The Cyber Sector is liberated."
	},
	{
		"villain": "ZOLTAR · PSYCHIC OVERLORD",
		"intro": "Zoltar's cyber-octopus saucer bends space with aimed mental rays and bouncing orbs!",
		"defeat": "Zoltar's psychic dome cracks open. Only the Omega-Core remains."
	},
	{
		"villain": "EMPEROR OMEGA-CORE",
		"intro": "The supreme fortress awakens with six wing cannons and twin hyper-lasers. Give it everything!",
		"defeat": "Omega-Core's evil eye fades forever. Peace returns to the galaxy—you are a true legend!"
	}
]

const STORY_DATA: Array[Dictionary] = [
	{
		"villain": "COMANDANTE ZYRAX · ENJAMBRE ÁCIDO",
		"intro": "El Comandante Zyrax lidera el enjambre insectoide con su nave avispa biomecánica. ¡Esquiva sus aguijones de ácido!",
		"defeat": "Las alas translúcidas de Zyrax se quiebran en el vacío. El Sector Colmena queda despejado."
	},
	{
		"villain": "SEÑOR KRAGOR · IMPERIO ESCAMA",
		"intro": "El Señor de la Guerra Kragor comanda cazas acorazados de bronce y escamas. ¡Resiste sus cañones de plasma!",
		"defeat": "El visor cibernético de Kragor estalla entre chispas. La flota reptiliana se retira."
	},
	{
		"villain": "CRION · NÉBULA GLACIAL",
		"intro": "La entidad cristalina Crion pilota un prisma glacial que congela el espacio. ¡Rompe su escudo de escarcha!",
		"defeat": "Los cristales de Crion se fragmentan en polvo estelar. La Nébula Glacial recupera su curso."
	},
	{
		"villain": "VULKAN · NÚCLEO VOLCÁNICO",
		"intro": "El coloso de obsidiana Vulkan embiste con su nave asteroide fundida. ¡Enfría su furia de magma!",
		"defeat": "La roca incandescente de Vulkan se solidifica y se apaga. El Núcleo Volcánico está a salvo."
	},
	{
		"villain": "UNIT-09 · RED CENTRAL",
		"intro": "El androide táctico Unit-09 calcula cada disparo desde su caza delta cromado. ¡Supera su precisión láser!",
		"defeat": "Los drones escudo de Unit-09 colapsan. La Red Central pierde el control del sector."
	},
	{
		"villain": "ZOLTAR · VACÍO CÓSMICO",
		"intro": "El ser abisal Zoltar manipula energía psíquica desde su platillo con tentáculos metálicos. ¡No caigas en su trance!",
		"defeat": "El orbe magenta de Zoltar implosiona en silencio. El portal hacia el trono final se abre."
	},
	{
		"villain": "EMPERADOR OMEGA-CORE · FUSIÓN SUPREMA",
		"intro": "El Emperador del Vacío despliega sus seis alas mecánicas y su acorazado dorado. ¡Es la batalla final por la galaxia!",
		"defeat": "El reactor carmesí de Omega-Core se extingue para siempre. ¡Has salvado la galaxia!"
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

	var layer_back: Node2D
	var layer_limbs: Node2D
	var layer_chassis: Node2D
	var layer_core: Node2D
	var layer_turrets: Node2D
	var boss1_sprite: AnimatedSprite2D = null
	var _boss1_tex: ImageTexture = null
	var _boss2_tex: ImageTexture = null
	var _boss3_tex: ImageTexture = null
	var _boss4_tex: ImageTexture = null
	var _boss5_tex: ImageTexture = null
	var _boss6_tex: ImageTexture = null
	var _boss7_tex: ImageTexture = null

	func _init() -> void:
		_build_boss1_pixel_art()
		_build_boss2_pixel_art()
		_build_boss3_pixel_art()
		_build_boss4_pixel_art()
		_build_boss5_pixel_art()
		_build_boss6_pixel_art()
		_build_boss7_pixel_art()
		layer_back = Node2D.new()
		layer_back.z_index = -2
		add_child(layer_back)
		layer_back.draw.connect(_draw_back_layer)

		layer_limbs = Node2D.new()
		layer_limbs.z_index = -1
		add_child(layer_limbs)
		layer_limbs.draw.connect(_draw_limbs_layer)

		layer_chassis = Node2D.new()
		layer_chassis.z_index = 0
		layer_chassis.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(layer_chassis)
		layer_chassis.draw.connect(_draw_chassis_layer)

		layer_core = Node2D.new()
		layer_core.z_index = 1
		add_child(layer_core)
		layer_core.draw.connect(_draw_core_layer)

		layer_turrets = Node2D.new()
		layer_turrets.z_index = 2
		add_child(layer_turrets)
		layer_turrets.draw.connect(_draw_turrets_layer)

		boss1_sprite = AnimatedSprite2D.new()
		boss1_sprite.name = "IronVanguardSprite"
		boss1_sprite.visible = false
		boss1_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		boss1_sprite.scale = Vector2(1.74, 1.74)
		var flight_frames := SpriteFrames.new()
		flight_frames.add_animation("flight")
		flight_frames.set_animation_loop("flight", true)
		flight_frames.set_animation_speed("flight", 32.0)
		for frame_number in range(1, 17):
			var frame_path: String = "res://assets/sprites/bosses/iron_vanguard/flight_%02d.png" % frame_number
			var frame_texture := load(frame_path) as Texture2D
			if frame_texture != null:
				flight_frames.add_frame("flight", frame_texture)
		boss1_sprite.sprite_frames = flight_frames
		add_child(boss1_sprite)

	func setup(p_level: int, p_accent: Color) -> void:
		level = clampi(p_level, 1, 7)
		accent_col = p_accent
		time_acc = 0.0
		hp_ratio = 1.0
		charge_ratio = 0.0
		flash_amt = 0.0
		recoil_amt = 0.0
		modulate = Color.WHITE
		boss1_sprite.visible = false
		_queue_all()

	func update_rig(delta: float, p_target_pos: Vector2, p_hp_ratio: float, p_charge: float, p_flash: float) -> void:
		var rage_mult: float = 1.7 if p_hp_ratio < 0.5 else 1.0
		time_acc += delta * rage_mult
		target_world_pos = p_target_pos
		hp_ratio = clampf(p_hp_ratio, 0.0, 1.0)
		charge_ratio = clampf(p_charge, 0.0, 1.0)
		flash_amt = p_flash
		recoil_amt = maxf(0.0, recoil_amt - delta * 4.5)

		layer_back.position = Vector2(0.0, sin(time_acc * 2.4) * 2.0)
		layer_limbs.position = Vector2(0.0, sin(time_acc * 3.2) * 1.4)
		layer_chassis.position = Vector2(0.0, sin(time_acc * 2.6) * 1.1)
		layer_core.position = Vector2(0.0, cos(time_acc * 3.5) * 1.5 - recoil_amt * 1.5)
		layer_turrets.position = Vector2(0.0, -recoil_amt * 4.0)
		if flash_amt > 0.2:
			modulate = COL_VANILLA
		elif hp_ratio < 0.70:
			var dmg_ratio: float = clampf((0.70 - hp_ratio) / 0.70, 0.0, 1.0)
			var blink_spd: float = 7.0 + dmg_ratio * 22.0
			var blink_mix: float = (0.28 + dmg_ratio * 0.58) * (0.5 + 0.5 * sin(time_acc * blink_spd))
			modulate = Color.WHITE.lerp(COL_STRAWBERRY, blink_mix)
		else:
			modulate = Color.WHITE
		if boss1_sprite.visible:
			boss1_sprite.position = Vector2(0.0, -recoil_amt * 4.0)
			boss1_sprite.modulate = COL_VANILLA if flash_amt > 0.2 else Color.WHITE
		_queue_all()

	func trigger_recoil() -> void:
		recoil_amt = 1.0

	func _queue_all() -> void:
		layer_back.queue_redraw()
		layer_limbs.queue_redraw()
		layer_chassis.queue_redraw()
		layer_core.queue_redraw()
		layer_turrets.queue_redraw()

	func _hull_color(base: Color) -> Color:
		return COL_VANILLA if flash_amt > 0.2 else base

	func _aim_dir(from_local: Vector2 = Vector2.ZERO) -> Vector2:
		var delta_v: Vector2 = target_world_pos - (global_position + from_local)
		return delta_v.normalized() if delta_v.length_squared() > 1.0 else Vector2.DOWN

	func _draw_back_layer() -> void:
		if boss1_sprite.visible:
			return
		var wing_col := Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.52)
		var flap: float = sin(time_acc * 24.0) * 0.28

		match level:
			1:
				var spread: float = 2.0 + charge_ratio * 7.0
				layer_back.draw_arc(Vector2(-spread, -2), 26.0, PI * 0.65, PI * 1.45, 14, COL_OCEAN, 9.0)
				layer_back.draw_arc(Vector2(spread, -2), 26.0, -PI * 0.45, PI * 0.35, 14, COL_OCEAN, 9.0)
			2:
				# Jefe 2: 4 grandes alas mecánicas vibrantes
				for side in [-1.0, 1.0]:
					layer_back.draw_arc(Vector2(side * 12.0, -10.0), 34.0, -PI * 0.85 + flap * side, -PI * 0.12 + flap * side, 14, wing_col, 9.0)
					layer_back.draw_arc(Vector2(side * 10.0, 4.0), 26.0, -PI * 0.72 - flap * side, -PI * 0.05 - flap * side, 14, wing_col, 7.0)
			3:
				# Jefe 3: Enormes alas de apoyo blindadas con puntas energéticas
				for side in [-1.0, 1.0]:
					var wx: float = side * 44.0
					layer_back.draw_rect(Rect2(minf(0.0, wx), -12.0, absf(wx), 16.0), COL_OCEAN)
					layer_back.draw_rect(Rect2(minf(side * 12.0, side * 40.0), -9.0, 28.0, 10.0), COL_PISTACHIO)
					layer_back.draw_line(Vector2(side * 10.0, -14.0), Vector2(wx, -20.0 + flap * 8.0), COL_SKY, 4.5)
					layer_back.draw_rect(Rect2(wx - 3.0, -14.0, 6.0, 6.0), COL_STRAWBERRY)
				layer_back.draw_rect(Rect2(-5, 22, 10, 14.0 + sin(time_acc * 22.0) * 5.0), COL_STRAWBERRY)
			4:
				# Jefe 4: Llamaradas de los 2 grandes propulsores laterales
				var flame_l: float = 16.0 + sin(time_acc * 26.0) * 6.0 + charge_ratio * 10.0
				for side in [-1.0, 1.0]:
					var tx: float = side * 32.0
					layer_back.draw_rect(Rect2(tx - 6.0, -24.0 - flame_l, 12.0, flame_l), COL_STRAWBERRY)
					layer_back.draw_rect(Rect2(tx - 3.0, -22.0 - flame_l * 0.7, 6.0, flame_l * 0.7), COL_APRICOT)
			5:
				# Jefe 5: Anillo orbital fino alrededor de la gran esfera
				var rot5: float = time_acc * 1.4
				layer_back.draw_arc(Vector2.ZERO, 34.0, rot5, rot5 + PI * 1.2, 18, COL_APRICOT, 3.0)
				layer_back.draw_arc(Vector2.ZERO, 34.0, rot5 + PI * 1.3, rot5 + TAU, 14, COL_SKY, 2.0)
			6:
				# Jefe 6: Escudo dorsal en arco + aletas estabilizadoras traseras
				layer_back.draw_arc(Vector2(0, -10), 30.0, -PI * 0.9, -PI * 0.1, 16, COL_OCEAN, 8.0)
				for side in [-1.0, 1.0]:
					layer_back.draw_rect(Rect2(side * 22.0 - 4.0, -24.0, 8.0, 16.0), COL_SKY)
					layer_back.draw_rect(Rect2(side * 22.0 - 2.5, -30.0, 5.0, 7.0), COL_STRAWBERRY)
			_:
				# Jefe 7 (Final): Doble anillo orbital contrarrotatorio gigante + 4 alas imperiales
				var rot: float = time_acc * 1.8
				layer_back.draw_circle(Vector2.ZERO, 44.0, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.14 + charge_ratio * 0.18))
				layer_back.draw_arc(Vector2.ZERO, 48.0, rot, rot + PI * 0.85, 20, COL_PISTACHIO, 5.0)
				layer_back.draw_arc(Vector2.ZERO, 48.0, rot + PI, rot + PI * 1.85, 20, COL_STRAWBERRY, 5.0)
				layer_back.draw_arc(Vector2.ZERO, 38.0, -rot * 1.4, -rot * 1.4 + PI * 1.2, 18, COL_APRICOT, 3.0)
				for side in [-1.0, 1.0]:
					layer_back.draw_arc(Vector2(side * 18.0, -10.0), 34.0, -PI * 0.82 + flap * side * 0.5, -PI * 0.12 + flap * side * 0.5, 14, wing_col, 8.0)
					layer_back.draw_arc(Vector2(side * 16.0, 8.0), 26.0, -PI * 0.7 - flap * side * 0.5, 0.0, 12, wing_col, 6.0)

	func _draw_limbs_layer() -> void:
		if boss1_sprite.visible:
			return
		match level:
			1:
				# Jefe 1: 4 patas + 2 brazos largos con pinzas hidráulicas
				_draw_insect_legs(2, 20.0, -6.0, 14.0, 6.0)
				var reach: float = sin(time_acc * 3.2) * 5.0 + charge_ratio * 8.0
				for side in [-1.0, 1.0]:
					var sh := Vector2(side * 22.0, 4.0)
					var el := sh + Vector2(side * 14.0, 10.0)
					var hand := el + Vector2(-side * 4.0, 14.0 + reach)
					layer_limbs.draw_line(sh, el, COL_PISTACHIO, 4.5)
					layer_limbs.draw_line(el, hand, COL_APRICOT, 3.8)
					layer_limbs.draw_rect(Rect2(hand - Vector2(4, 3), Vector2(8, 7)), COL_VANILLA)
			2:
				_draw_insect_legs(2, 14.0, 4.0, 10.0, 8.0)
				var prev := Vector2(0.0, -14.0)
				for seg in range(1, 5):
					var nxt := prev + Vector2(sin(time_acc * 5.0 + float(seg)) * 4.5, -7.0)
					layer_limbs.draw_line(prev, nxt, COL_PISTACHIO if seg % 2 == 0 else COL_SKY, 5.0 - float(seg) * 0.6)
					prev = nxt
			3:
				# Jefe 3: Segador imponente de 4 grandes brazos-guadaña acorazados
				var open_ang: float = sin(time_acc * 3.8) * 6.0 + charge_ratio * 12.0
				for side in [-1.0, 1.0]:
					for arm in [0, 1]:
						var sh := Vector2(side * 16.0, -16.0 + float(arm) * 18.0)
						var el := sh + Vector2(side * 20.0, -6.0 + float(arm) * 8.0)
						var tip := el + Vector2(side * (6.0 + open_ang * 0.5), 22.0 + float(arm) * 8.0)
						layer_limbs.draw_rect(Rect2(sh - Vector2(4, 4), Vector2(8, 8)), COL_OCEAN)
						layer_limbs.draw_line(sh, el, COL_PISTACHIO, 5.5)
						layer_limbs.draw_line(el, tip, COL_VANILLA, 4.0)
						layer_limbs.draw_circle(tip, 3.0, COL_STRAWBERRY)
			4:
				# Jefe 4: 2 grandes propulsores blindados a los costados
				for side in [-1.0, 1.0]:
					var px: float = side * 32.0
					layer_limbs.draw_rect(Rect2(px - 9.0, -20.0, 18.0, 38.0), COL_OCEAN)
					layer_limbs.draw_rect(Rect2(px - 7.0, -18.0, 14.0, 34.0), COL_PISTACHIO)
					layer_limbs.draw_rect(Rect2(px - 5.0, -10.0, 10.0, 16.0), COL_SKY)
			5:
				# Jefe 5: Estabilizadores curvos cortos de la gran esfera
				for side in [-1.0, 1.0]:
					layer_limbs.draw_arc(Vector2(side * 24.0, 0.0), 10.0, -PI * 0.4, PI * 0.4, 8, COL_PISTACHIO, 4.0)
			6:
				# Jefe 6: Patas + brazos mecánicos laterales que sostienen las 2 esferas
				_draw_insect_legs(3, 18.0, -10.0, 10.0, 6.5)
				for side in [-1.0, 1.0]:
					var elbow := Vector2(side * 26.0, 2.0)
					var sphere_pos := Vector2(side * 36.0, 12.0)
					layer_limbs.draw_line(Vector2(side * 18.0, -4.0), elbow, COL_PISTACHIO, 6.0)
					layer_limbs.draw_line(elbow, sphere_pos, COL_SKY, 5.5)
			_:
				# Jefe 7 (Final): 4 brazos pesados con garras + 4 tentáculos mecánicos inferiores
				for side in [-1.0, 1.0]:
					for arm in [0, 1]:
						var swing: float = sin(time_acc * 3.8 + float(arm) * 1.5) * 6.0 + charge_ratio * 8.0
						var sh := Vector2(side * 28.0, -14.0 + float(arm) * 20.0)
						var el := sh + Vector2(side * 16.0, 4.0 + swing * 0.4)
						var claw := el + Vector2(-side * 4.0, 14.0 + swing * 0.5)
						layer_limbs.draw_line(sh, el, COL_PISTACHIO, 5.5)
						layer_limbs.draw_line(el, claw, COL_APRICOT, 4.5)
						layer_limbs.draw_rect(Rect2(claw - Vector2(4, 4), Vector2(8, 8)), COL_VANILLA)
				for t in [-1.5, -0.5, 0.5, 1.5]:
					var prev := Vector2(t * 11.0, 22.0)
					for seg in range(1, 5):
						var nxt := prev + Vector2(sin(time_acc * 5.0 + float(seg) + t) * 5.0, 7.0)
						layer_limbs.draw_line(prev, nxt, COL_SKY if seg % 2 == 0 else COL_PISTACHIO, 4.5 - float(seg) * 0.6)
						prev = nxt

	func _draw_insect_legs(pairs: int, x_off: float, y_start: float, y_step: float, speed: float) -> void:
		for side in [-1.0, 1.0]:
			for i in range(pairs):
				var phase: float = time_acc * speed + float(i) * 1.3 + (0.0 if side < 0.0 else PI)
				var swing: float = sin(phase) * 5.0
				var base := Vector2(side * x_off, y_start + float(i) * y_step)
				var knee := base + Vector2(side * 15.0, -5.0 + swing * 0.4)
				var foot := knee + Vector2(side * 9.0, 11.0 + swing)
				layer_limbs.draw_line(base, knee, COL_PISTACHIO, 3.2)
				layer_limbs.draw_line(knee, foot, COL_SKY, 2.4)

	func _build_boss1_pixel_art() -> void:
		var rows: Array[String] = [
			"......DD............DD......",
			".....DPPD..........DPPD.....",
			".....DGWD....DD....DGWD.....",
			".....DPPD...DGGD...DPPD.....",
			".....DBBD...DPPD...DBBD.....",
			".....DDDDDDDGWWGDDDDDDD.....",
			".......DDDGPPPPPPGDDC.......".substr(0, 28),
			"......DGGGDPPPPPPDGGGD......",
			".....DGGGDDPPPPPPDDGGGD.....",
			".....DGGDDGDDDDDDGDDGGD.....",
			"......DDDGDGGGGGGDGDDD......",
			".......DDGPPPPPPPGGDD.......",
			".......DDDDDDDDDDDDDD.......",
			"......DDGPPPPPPPPPPGGDD.....",
			"......DDDDDDDDDDDDDDDD......",
			".......DDGPPPPPPPGGDD.......",
			"........DDDDDDDDDDDD........",
			".........DDGPPPPGGDD........",
			"..........DDDDDDDD..........",
			"...........DGPPGD...........",
			"...........DPPPPD...........",
			"............DDDD............",
			"............................",
			"............................",
		]
		var h: int = rows.size()
		var w: int = rows[0].length()
		var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in range(h):
			var line: String = rows[y]
			for x in range(w):
				var ch: String = line[x]
				var px_col: Color = Color(0, 0, 0, 0)
				match ch:
					"D": px_col = COL_OCEAN
					"G": px_col = COL_PISTACHIO
					"B": px_col = COL_SKY
					"A": px_col = COL_APRICOT
					"W": px_col = COL_VANILLA
					"R": px_col = COL_STRAWBERRY
					"P": px_col = Color("#9D00FF")
				img.set_pixel(x, y, px_col)
		_boss1_tex = ImageTexture.create_from_image(img)

	func _build_boss2_pixel_art() -> void:
		var rows: Array[String] = [
			"......DDD..........DDD......",
			".....DAAAD........DAAAD.....",
			".....DDDDDD..AA..DDDDDD.....",
			"....DAAGGAADAGGAADAAGGAAD...",
			"...DAAGGGAAADGGADAAAGGGAAAD.",
			"..DAAGGGGAAAAAAAAGGGGGGAAAD.",
			".DAAGGGDDDDAAWWAAADDDDGGGAA.",
			"DAAGGDDDD..DARRAD..DDDDGGAAD",
			"DAAGDDD....DARRAD....DDDGGAAD".substr(0, 28),
			"DDD........DARRAD........DDD",
			".....DDD...DARRAD...DDD.....",
			"....DRRRD..DARRAD..DRRRD....",
			"....DAAAD..DAWWAD..DAAAD....",
			"....DDDDD..DRRRRD..DDDDD....",
			"...........DRRRRD...........",
			"...........DARRAD...........",
			"............DGGD............",
			"............DGGD............",
			"............DAAD............",
			"............DAAD............",
			".............AA.............",
			".............AA.............",
			"............................",
			"............................",
		]
		var h: int = rows.size()
		var w: int = rows[0].length()
		var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in range(h):
			var line: String = rows[y]
			for x in range(w):
				var ch: String = line[x]
				var px_col: Color = Color(0, 0, 0, 0)
				match ch:
					"D": px_col = COL_OCEAN
					"G": px_col = COL_PISTACHIO
					"B": px_col = COL_SKY
					"A": px_col = COL_APRICOT
					"W": px_col = COL_VANILLA
					"R": px_col = COL_STRAWBERRY
					"P": px_col = Color("#9D00FF")
				img.set_pixel(x, y, px_col)
		_boss2_tex = ImageTexture.create_from_image(img)

	func _build_pixel_grid(rows: Array[String]) -> ImageTexture:
		var h: int = rows.size()
		var w: int = rows[0].length()
		var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in range(h):
			var line: String = rows[y]
			for x in range(w):
				var ch: String = line[x]
				var px_col: Color = Color(0, 0, 0, 0)
				match ch:
					"D": px_col = COL_OCEAN
					"G": px_col = COL_PISTACHIO
					"B": px_col = COL_SKY
					"A": px_col = COL_APRICOT
					"W": px_col = COL_VANILLA
					"R": px_col = COL_STRAWBERRY
					"P": px_col = Color("#9D00FF")
				img.set_pixel(x, y, px_col)
		return ImageTexture.create_from_image(img)

	func _build_boss3_pixel_art() -> void:
		_boss3_tex = _build_pixel_grid([
			"............DDDD............",
			"...........DWWWWB...........",
			"..........DBBBBBBD..........",
			"....DDD..DBWWWWWWBD..DDD....",
			"...DBWBDDBBBWWWWBBBDDBWBD...",
			"..DBWWWBBBBDDDDDDBBBBWWWBD..",
			".DBBWWWBDDDDWWWWDDDDBWWWBBD.",
			"DBBBWWBDDBBBBBBBBBBBDDBWWBBD",
			"DBBWWBBDDBWWBBBBWWBBDDBBWWBD",
			".DBBWBBDDBBWWWWWWBBBDDBBWBD.",
			"..DBBBBDDBBBBBBBBBBBDDBBBD..",
			"...DDDD.DBBDDDDDDBBD.DDDD...",
			"........DBBWWWWWWBBD........",
			".........DBBBBBBBBD.........",
			"..........DBWWWWBD..........",
			"...........DBBBBD...........",
			"............DBBD............",
			".............WW.............",
			"............................",
			"............................",
		])

	func _build_boss4_pixel_art() -> void:
		var rows: Array[String] = [
			"......YY..........YY........",
			".....YOOY..DDDD..YOOY.......",
			"....DDDDDDBYYYYBDDDDDD......",
			"...DDDDRRDBYDDYBDRRDDDD.....",
			"..DDRRRRDDBYYYYBDRRRRRDD....",
			".DDRROORRRDDDDDDRRROORRDD...",
			"DDRROYYOORROYYOORROYYOORRD..",
			"DDRROYYOORROYYOORROYYOORRD..",
			".DDRROORRRROYYOORRROORRDD...",
			"..DDRRRRRRROYYOORRRRRRDD....",
			"...DDDDDDRROYYOORDDDDDD.....",
			"....DDDDRRROYYOORRRDDD......",
			".....DDRRROYYYYOORRDD.......",
			"......DDRROORROORRDD........",
			".......DDYYDDDDYYDD.........",
			"........YY......YY..........",
			"............................",
			"............................",
		]
		var h: int = rows.size()
		var w: int = rows[0].length()
		var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
		var c_dark := Color("#2D161E")
		var c_red := Color("#FF2A00")
		var c_orange := Color("#FF8C00")
		var c_yellow := Color("#FFEE00")
		for y in range(h):
			var line: String = rows[y]
			for x in range(w):
				var ch: String = line[x]
				var px_col: Color = Color(0, 0, 0, 0)
				match ch:
					"D": px_col = c_dark
					"R": px_col = c_red
					"O": px_col = c_orange
					"Y": px_col = c_yellow
				img.set_pixel(x, y, px_col)
		_boss4_tex = ImageTexture.create_from_image(img)

	func _build_boss5_pixel_art() -> void:
		var rows: Array[String] = [
			"....DDDDDDDDDDDDDDDDDDDD....",
			"...DSSSSSSSSSSSSSSSSSSSSSD..".substr(0, 28),
			"..DSSPPPPPPPPPPPPPPPPPPSSD..",
			".DSSPPPDDDDDDDDDDDDDDPPPSSD.",
			"DSSPPCCMMMMMMMMMMMMMMCCPPSSD",
			"DSPPCCDDDDDDDDDDDDDDDDCCPPSD",
			"DSPPCPCCCCCCCCCCCCCCCCPCPPSD",
			"DSPPCPCCCCCCCCCCCCCCCCPCPPSD",
			"DSPPCCDDDDDDDDDDDDDDDDCCPPSD",
			"DSSPPCCMMMMMMMMMMMMMMCCPPSSD",
			".DSSPPPDDDDDDDDDDDDDDPPPSSD.",
			"..DSSPPPPPPPPPPPPPPPPPPSSD..",
			"...DSSSSSSSSSSSSSSSSSSSSSD..".substr(0, 28),
			"....DDDDD..DDDDDD..DDDDD....",
			".....DSSM...DCCD...MSSM.....",
			".....DCCD...DCCD...DCCD.....",
			"......DD.....DD.....DD......",
			"............................",
		]
		var h: int = rows.size()
		var w: int = rows[0].length()
		var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
		var c_dark := Color("#0A2540")
		var c_mid := Color("#1B4965")
		var c_prim := Color("#0099FF")
		var c_sec := Color("#B0C4DE")
		var c_comp := Color("#00FFFF")
		for y in range(h):
			var line: String = rows[y]
			for x in range(w):
				var ch: String = line[x]
				var px_col: Color = Color(0, 0, 0, 0)
				match ch:
					"D": px_col = c_dark
					"M": px_col = c_mid
					"P": px_col = c_prim
					"S": px_col = c_sec
					"C": px_col = c_comp
				img.set_pixel(x, y, px_col)
		_boss5_tex = ImageTexture.create_from_image(img)

	func _build_boss6_pixel_art() -> void:
		var rows: Array[String] = [
			"...........CCCCCC...........",
			".........CCOOOOOOCC.........",
			"........COOWWWWWWOOC........",
			".......COOOWWWWWWOOC........",
			".....CCCOOOOOOOOOOCCC.......",
			"...CCPPPPCCCCCCCCCCPPPPCC...",
			"..CPPPPPBBBBBBBBBBBBPPPPPC..",
			".CPPPBBBCCCCCCCCCCCCBBBPPPC.",
			"CPPBBCCOOCCCCCCCCCCOOCCBBPPC",
			"CPPBCCCCCCCCCCCCCCCCCCCCBPPC",
			".CPPPBBBBBBBBBBBBBBBBBBPPPC.",
			"..CCPPPPPPPPPPPPPPPPPPPPCC..",
			"....CCCCOOCCCCCCCCOOCCCC....",
			"........BBBBBBBBBBBB........",
			"............................",
			"............................",
		]
		var h: int = rows.size()
		var w: int = rows[0].length()
		var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
		var c_prim := Color("#FF00CC")
		var c_orange := Color("#FF4500")
		var c_comp := Color("#7A00CC")
		var c_dark := Color("#2B0044")
		var c_white := Color("#FFF5D6")
		for y in range(h):
			var line: String = rows[y]
			for x in range(w):
				var ch: String = line[x]
				var px_col: Color = Color(0, 0, 0, 0)
				match ch:
					"P": px_col = c_prim
					"O": px_col = c_orange
					"C": px_col = c_comp
					"B": px_col = c_dark
					"W": px_col = c_white
				img.set_pixel(x, y, px_col)
		_boss6_tex = ImageTexture.create_from_image(img)

	func _build_boss7_pixel_art() -> void:
		var rows: Array[String] = [
			"............GGGG............",
			"...........GGRRGG...........",
			"....GG....GGRRRRGG....GG....",
			"...GRRG..DGGRRRRGGD..GRRG...",
			"..DDRRRDDGGRRRRRRGGDDRRRDD..",
			".DDDRRRRRGGDDDDDDGGRRRRRDDD.",
			"DDDRRGGDDRRDDDDDDRRDDGGRRDDD",
			"DDRRGGDDRRDDDDDDDDDDRRDGGRDD",
			".DDRRGDDRDDDDDDDDDDDRDDGRDD.",
			"..DDRRDDRDDDDDDDDDDDRDDRDD..",
			".DDRRGGDDRDDDDDDDDDDRDDGGRD.",
			"DDDRRGGDDRRDDDDDDRRDDGGRRDDD",
			".DDDRRRRRGGDDDDDDGGRRRRRDDD.",
			"..DDRRRDDGGRRRRRRGGDDRRRDD..",
			"...GRRG..DGGRRRRGGD..GRRG...",
			"....GG....GGRRRRGG....GG....",
			"...........GGRRGG...........",
			"............GGGG............",
		]
		var h: int = rows.size()
		var w: int = rows[0].length()
		var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
		var c_dark := Color("#1C0A24")
		var c_gold := Color("#FFC400")
		var c_red := Color("#FF1744")
		for y in range(h):
			var line: String = rows[y]
			for x in range(w):
				var ch: String = line[x]
				var px_col: Color = Color(0, 0, 0, 0)
				match ch:
					"D": px_col = c_dark
					"G": px_col = c_gold
					"R": px_col = c_red
				img.set_pixel(x, y, px_col)
		_boss7_tex = ImageTexture.create_from_image(img)

	func _draw_chassis_layer() -> void:
		if boss1_sprite.visible:
			return
		var c_col: Color = _hull_color(accent_col)
		match level:
			1:
				# Jefe 1 (Avispa Cibernética): 2 pares de alas vibrantes + patas articuladas
				var flap: float = sin(time_acc * 18.0) * 4.5
				var wing_col := Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.82)
				var wing_vein := COL_OCEAN
				for side in [-1.0, 1.0]:
					# Ala superior grande
					var u_pts := PackedVector2Array([
						Vector2(side * 8.0, -6.0),
						Vector2(side * 46.0, -18.0 + flap),
						Vector2(side * 42.0, -2.0 + flap),
						Vector2(side * 10.0, 2.0)
					])
					layer_chassis.draw_colored_polygon(u_pts, wing_col)
					layer_chassis.draw_polyline(u_pts, wing_vein, 1.6)
					# Ala inferior más pequeña
					var l_pts := PackedVector2Array([
						Vector2(side * 8.0, 2.0),
						Vector2(side * 34.0, 8.0 - flap * 0.7),
						Vector2(side * 28.0, 16.0 - flap * 0.7),
						Vector2(side * 8.0, 8.0)
					])
					layer_chassis.draw_colored_polygon(l_pts, wing_col)
					layer_chassis.draw_polyline(l_pts, wing_vein, 1.4)
				if _boss1_tex != null:
					var mod_col: Color = COL_VANILLA if flash_amt > 0.2 else Color.WHITE
					layer_chassis.draw_texture_rect(_boss1_tex, Rect2(-28, -24, 56, 48), false, mod_col)
				else:
					layer_chassis.draw_rect(Rect2(-22, -20, 44, 38), c_col)
			2:
				# Jefe 2: Nave interceptor escamada con llamas de propulsores animadas
				var fl2: float = 6.0 + float(int(time_acc * 26.0) % 5)
				for tx in [-12.0, 12.0]:
					layer_chassis.draw_rect(Rect2(tx - 3.5, -24.0 - fl2, 7.0, fl2), COL_STRAWBERRY)
					layer_chassis.draw_rect(Rect2(tx - 2.0, -24.0 - fl2 * 0.65, 4.0, fl2 * 0.65), COL_VANILLA)
				if _boss2_tex != null:
					var mod2: Color = COL_VANILLA if flash_amt > 0.2 else Color.WHITE
					layer_chassis.draw_texture_rect(_boss2_tex, Rect2(-28, -24, 56, 48), false, mod2)
				else:
					layer_chassis.draw_rect(Rect2(-14, -14, 28, 28), c_col)
			3:
				# Jefe 3 (Hielo / Cristal): Alas cristalinas oscilantes + sprite cristalino
				var cry_osc: float = sin(time_acc * 3.6) * 3.0 + charge_ratio * 4.0
				layer_chassis.draw_rect(Rect2(-34.0 - cry_osc, -10.0, 8.0, 20.0), COL_SKY)
				layer_chassis.draw_rect(Rect2(26.0 + cry_osc, -10.0, 8.0, 20.0), COL_SKY)
				if _boss3_tex != null:
					var mod3: Color = COL_VANILLA if flash_amt > 0.2 else Color.WHITE
					layer_chassis.draw_texture_rect(_boss3_tex, Rect2(-28, -22, 56, 44), false, mod3)
			4:
				# Jefe 4 (Vulkan): Robonave volcánica con 2 puños gigantes de magma animados
				var mag_p: float = 0.7 + 0.3 * sin(time_acc * 8.0)
				for side4 in [-1.0, 1.0]:
					var fy4: float = 6.0 + sin(time_acc * 4.2 + side4) * 3.5
					var fx4: float = side4 * 34.0
					layer_chassis.draw_rect(Rect2(fx4 - 8.0, fy4 - 8.0, 16.0, 16.0), Color("#2D161E"))
					layer_chassis.draw_rect(Rect2(fx4 - 6.0, fy4 - 6.0, 12.0, 12.0), Color("#FF2A00"), false, 2.0)
					layer_chassis.draw_rect(Rect2(fx4 - 4.0, fy4 + 2.0, 8.0, 5.0), Color(1.0, 0.93, 0.0, mag_p))
				if _boss4_tex != null:
					var mod4: Color = COL_VANILLA if flash_amt > 0.2 else Color.WHITE
					layer_chassis.draw_texture_rect(_boss4_tex, Rect2(-28, -22, 56, 44), false, mod4)
			5:
				# Jefe 5 (Robots Láser): Estación cibernética + 2 esferas cañón laterales
				var sp_y5: float = 4.0 + sin(time_acc * 3.5) * 2.5
				for sx5 in [-36.0, 36.0]:
					layer_chassis.draw_circle(Vector2(sx5, sp_y5), 9.0, Color("#0A2540"))
					layer_chassis.draw_arc(Vector2(sx5, sp_y5), 9.0, 0.0, TAU, 16, Color("#0099FF"), 2.0)
					layer_chassis.draw_circle(Vector2(sx5, sp_y5), 4.2, Color("#00FFFF"))
				if _boss5_tex != null:
					var mod5: Color = COL_VANILLA if flash_amt > 0.2 else Color.WHITE
					layer_chassis.draw_texture_rect(_boss5_tex, Rect2(-28, -22, 56, 44), false, mod5)
			6:
				# Jefe 6 (Zoltar): Platillo pulpo cibernético con 6 tentáculos ondulantes
				for k in range(6):
					var tx_base: float = (float(k) - 2.5) * 8.5
					var wave1: float = sin(time_acc * 4.5 + float(k) * 0.9) * 4.5
					var wave2: float = sin(time_acc * 4.5 + float(k) * 0.9 + 1.4) * 6.0
					var p0 := Vector2(tx_base, 10.0)
					var p1 := Vector2(tx_base + wave1, 20.0)
					var p2 := Vector2(tx_base + wave2, 30.0)
					layer_chassis.draw_line(p0, p1, Color("#7A00CC"), 3.2)
					layer_chassis.draw_line(p1, p2, Color("#FF00CC"), 2.2)
					layer_chassis.draw_circle(p2, 2.0, Color("#FF4500"))
				var psy_rot: float = time_acc * 3.0
				layer_chassis.draw_arc(Vector2.ZERO, 29.0, psy_rot, psy_rot + PI * 1.2, 18, Color(1.0, 0.0, 0.8, 0.45), 1.6)
				if _boss6_tex != null:
					var mod6: Color = COL_VANILLA if flash_amt > 0.2 else Color.WHITE
					layer_chassis.draw_texture_rect(_boss6_tex, Rect2(-28, -20, 56, 40), false, mod6)
			_:
				# Jefe 7 (Omega-Core): Fortaleza guerrera con 6 cañones alares, vórtice central y rayos violetas
				var fl7: float = 5.0 + float(int(time_acc * 26.0) % 5)
				for tx7 in [-14.0, 0.0, 14.0]:
					layer_chassis.draw_rect(Rect2(tx7 - 3.0, -28.0 - fl7, 6.0, fl7), Color("#FF1744"))
					layer_chassis.draw_rect(Rect2(tx7 - 1.5, -28.0 - fl7 * 0.6, 3.0, fl7 * 0.6), Color("#FFC400"))
				for row7 in range(3):
					var ry7: float = -12.0 + float(row7) * 12.0
					var osc7: float = sin(time_acc * 3.8 + float(row7) * 1.1) * 3.5 + charge_ratio * 3.0
					for side7 in [-1.0, 1.0]:
						var wx7: float = side7 * (32.0 + osc7)
						layer_chassis.draw_rect(Rect2(wx7 - 11.0, ry7 - 3.5, 22.0, 7.0), Color("#1C0A24"))
						layer_chassis.draw_rect(Rect2(wx7 - 9.0, ry7 - 2.0, 18.0, 4.0), Color("#FFC400"), false, 1.4)
						layer_chassis.draw_circle(Vector2(wx7 + side7 * 9.0, ry7), 2.8, Color("#FF1744"))
				var v_rot: float = time_acc * 5.0
				layer_chassis.draw_arc(Vector2.ZERO, 32.0, v_rot, v_rot + PI * 1.3, 18, Color("#AA00FF"), 1.8)
				if _boss7_tex != null:
					var mod7: Color = COL_VANILLA if flash_amt > 0.2 else Color.WHITE
					layer_chassis.draw_texture_rect(_boss7_tex, Rect2(-32, -24, 64, 48), false, mod7)
				layer_chassis.draw_circle(Vector2.ZERO, 9.5, Color("#1C0A24"))
				layer_chassis.draw_arc(Vector2.ZERO, 9.5, -v_rot * 1.4, -v_rot * 1.4 + PI * 1.5, 16, Color("#FF1744"), 2.6)
				# Ojo malévolo central que sigue al jugador
				var eye_dir: Vector2 = (target_world_pos - position).normalized() if (target_world_pos - position).length_squared() > 1.0 else Vector2.DOWN
				var pupil_pos: Vector2 = eye_dir * 2.8
				layer_chassis.draw_circle(Vector2.ZERO, 6.2, Color("#FF1744"))
				layer_chassis.draw_rect(Rect2(pupil_pos - Vector2(1.4, 4.5), Vector2(2.8, 9.0)), Color("#1C0A24"))
				layer_chassis.draw_circle(pupil_pos + Vector2(-0.6, -1.5), 1.4, Color("#FFC400"))

	func _draw_core_layer() -> void:
		if boss1_sprite.visible:
			return
		var rage: bool = hp_ratio < 0.5 or charge_ratio > 0.65
		var core_col: Color = COL_STRAWBERRY if rage else COL_SKY
		var pulse: float = 1.0 + sin(time_acc * 12.0) * 0.16 + charge_ratio * 0.25

		if level == 5:
			# Jefe 5: Gran Ojo/Lente mecánico único en el centro de la esfera
			var look: Vector2 = _aim_dir() * 3.5
			layer_core.draw_circle(Vector2.ZERO, 13.0, COL_OCEAN)
			layer_core.draw_circle(Vector2.ZERO, 10.0, COL_VANILLA)
			layer_core.draw_circle(look, 5.5, core_col)
			layer_core.draw_circle(look + Vector2(-1.5, -1.5), 2.0, COL_VANILLA)
		elif level == 7:
			# Jefe 7: Triple núcleo imperial sincronizado
			for nx in [-16.0, 0.0, 16.0]:
				var rad: float = (7.5 if nx == 0.0 else 4.5) * pulse
				layer_core.draw_circle(Vector2(nx, 0.0), rad + 2.0, COL_OCEAN)
				layer_core.draw_circle(Vector2(nx, 0.0), rad, core_col)
				layer_core.draw_circle(Vector2(nx, 0.0), rad * 0.45, COL_VANILLA)
		else:

			for side in [-1.0, 1.0]:
				layer_core.draw_line(Vector2(side * 6.0, 12.0), Vector2(side * 12.0, 22.0 + charge_ratio * 4.0), COL_VANILLA, 2.0)

			layer_core.draw_rect(Rect2(-10, -8, 20, 14), COL_OCEAN)
			layer_core.draw_circle(Vector2(0, -1), 5.5 * pulse, core_col)
			layer_core.draw_circle(Vector2(0, -1), 2.3, COL_VANILLA)

			var open_w: float = 3.0 + charge_ratio * 4.0
			for side in [-1.0, 1.0]:
				layer_core.draw_rect(Rect2(side * (6.0 + open_w) - 2.0, 12.0, 4.0, 7.0), COL_PISTACHIO)

	func _draw_turrets_layer() -> void:
		if boss1_sprite.visible:
			return
		var glow_col: Color = COL_STRAWBERRY if charge_ratio > 0.6 else COL_VANILLA
		var aim: Vector2 = _aim_dir()

		match level:
			2:
				for ox in [-22.0, 0.0, 22.0]:
					var p := Vector2(ox, 8.0)
					layer_turrets.draw_line(p, p + aim * 9.0, COL_PISTACHIO, 3.5)
					layer_turrets.draw_circle(p + aim * 9.0, 2.5, glow_col)
			3:
				# Jefe 3: Misiles montados bajo las alas de apoyo (2 por ala)
				for mx in [-38.0, -28.0, 28.0, 38.0]:
					layer_turrets.draw_rect(Rect2(mx - 3.0, -2.0, 6.0, 14.0), COL_OCEAN)
					layer_turrets.draw_rect(Rect2(mx - 2.0, 0.0, 4.0, 10.0), COL_VANILLA)
					layer_turrets.draw_rect(Rect2(mx - 2.0, 10.0, 4.0, 4.0), COL_STRAWBERRY if charge_ratio > 0.5 else COL_APRICOT)
					layer_turrets.draw_circle(Vector2(mx, 14.0), 2.2, glow_col)
			5:
				# Jefe 5: 3 pequeñas lunas orbitando muy cerca alrededor de la esfera
				var moon_cols: Array = [COL_APRICOT, COL_PISTACHIO, COL_SKY]
				for m in range(3):
					var ang: float = time_acc * 2.4 + float(m) * (TAU / 3.0)
					var mp := Vector2(cos(ang), sin(ang) * 0.72) * 31.0
					layer_turrets.draw_circle(mp, 5.2, COL_OCEAN)
					layer_turrets.draw_circle(mp, 3.8, moon_cols[m])
					layer_turrets.draw_circle(mp + Vector2(-1.2, -1.2), 1.3, COL_VANILLA)
			6:
				# Jefe 6: 2 esferas emisoras de hyper-rayos a los costados + luz de preaviso
				for sx in [-36.0, 36.0]:
					var mp := Vector2(sx, 12.0)
					layer_turrets.draw_circle(mp, 10.5, COL_OCEAN)
					layer_turrets.draw_circle(mp, 8.0, COL_PISTACHIO)
					layer_turrets.draw_circle(mp + Vector2(-2.0, -2.0), 2.5, COL_VANILLA)
					var orb_col: Color = COL_VANILLA if boss6_beam > 0.0 else COL_STRAWBERRY
					layer_turrets.draw_circle(mp, 4.5, orb_col)
					if boss6_warn > 0.0:
						var wpulse: float = 0.65 + 0.35 * sin(time_acc * 28.0)
						layer_turrets.draw_circle(mp, 13.5 * wpulse, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.48))
						layer_turrets.draw_circle(mp, 5.5, COL_VANILLA)
					elif boss6_beam > 0.0:
						layer_turrets.draw_circle(mp, 8.5, COL_VANILLA)
			7:
				# Jefe 7: 4 cañones imperiales (2 frontales pesados + 2 torretas orientables)
				for sx in [-18.0, 18.0]:
					layer_turrets.draw_rect(Rect2(sx - 5.0, 10.0, 10.0, 16.0), COL_OCEAN)
					layer_turrets.draw_rect(Rect2(sx - 3.0, 12.0, 6.0, 12.0), COL_PISTACHIO)
					layer_turrets.draw_circle(Vector2(sx, 24.0), 3.2, glow_col)
				for ox in [-30.0, 30.0]:
					var p := Vector2(ox, 2.0)
					layer_turrets.draw_line(p, p + aim * 12.0, COL_SKY, 4.5)
					layer_turrets.draw_circle(p + aim * 12.0, 2.8, glow_col)
					if boss6_warn > 0.0:
						var wpulse7: float = 0.65 + 0.35 * sin(time_acc * 28.0)
						layer_turrets.draw_circle(p, 11.5 * wpulse7, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.5))
						layer_turrets.draw_circle(p, 4.8, COL_VANILLA)
					elif boss6_beam > 0.0:
						layer_turrets.draw_circle(p, 7.5, COL_VANILLA)
			1:
				var kick1: float = -recoil_amt * 5.0
				for sx in [-16.0, 16.0]:
					var tp := Vector2(sx, 12.0 + kick1)
					layer_turrets.draw_rect(Rect2(tp - Vector2(3.5, 4.0), Vector2(7.0, 9.0)), COL_PISTACHIO)
					if charge_ratio > 0.55:
						layer_turrets.draw_circle(tp + Vector2(0, 6.0), 4.2 * charge_ratio, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.55))
					layer_turrets.draw_circle(tp + Vector2(0, 6.0), 2.6, glow_col)
			_:
				for sx in [-16.0, 16.0]:
					var tp := Vector2(sx, 12.0)
					layer_turrets.draw_rect(Rect2(tp - Vector2(3, 3), Vector2(6, 7)), COL_PISTACHIO)
					layer_turrets.draw_circle(tp + Vector2(0, 5), 2.4, glow_col)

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
@onready var ship_select_dimmer: ColorRect = $HUDLayer/HUD/ShipSelectDimmer
@onready var diff_escudero_btn: Button = $HUDLayer/HUD/ShipSelectDimmer/Center/ShipSelectPanel/VBox/DifficultyRow/EscuderoBtn
@onready var diff_caballero_btn: Button = $HUDLayer/HUD/ShipSelectDimmer/Center/ShipSelectPanel/VBox/DifficultyRow/CaballeroBtn
@onready var diff_guerrero_btn: Button = $HUDLayer/HUD/ShipSelectDimmer/Center/ShipSelectPanel/VBox/DifficultyRow/GuerreroBtn
@onready var difficulty_row: HBoxContainer = $HUDLayer/HUD/ShipSelectDimmer/Center/ShipSelectPanel/VBox/DifficultyRow
@onready var play_button: Button = $HUDLayer/HUD/ShipSelectDimmer/Center/ShipSelectPanel/VBox/PlayBtn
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
var boss_death_burst_cd: float = 0.0
var is_victory_flyout: bool = false
var flyout_timer: float = 0.0
var flyout_speed: float = 60.0
var is_galaxy_map: bool = false
var galaxy_map_timer: float = 0.0
var is_continue_prompt: bool = false
var continue_countdown: float = 10.0
var _last_countdown_sec: int = 10

var _has_touch_target: bool = false
var _target_touch_pos: Vector2 = Vector2.ZERO
var _touch_anchor_world: Vector2 = Vector2.ZERO
var _ship_anchor_pos: Vector2 = Vector2.ZERO
var _last_tap_msec: int = 0

var stars: Array[StarData] = []
var player_bullets: Array[PlayerBulletData] = []
var enemy_bullets: Array[BulletData] = []
var enemies: Array[EnemyData] = []
var powerups: Array[PowerUpData] = []
var special_prizes: Array[SpecialPrizeData] = []
var particles: Array[ParticleData] = []
var magma_blasts: Array[Dictionary] = []
var nova_waves: Array[Dictionary] = []
var _player_ship_texs: Dictionary = {}
var _item_texs: Dictionary = {}

var _hyper_ready_announced: bool = false

func _ready() -> void:
	fx = FxLayer.new(self)
	$Playfield.add_child(fx)
	super._ready()
	_apply_locale_texts()
	_init_pixel_sprites()
	_update_playfield_bounds()
	get_viewport().size_changed.connect(_update_playfield_bounds)
	_init_starfield()
	gameover_dimmer.visible = false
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
		if is_active and not is_dying and not is_continue_prompt:
			_toggle_pause(not is_paused)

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
	if ship_select_dimmer != null:
		var t := ship_select_dimmer.get_node_or_null("Center/ShipSelectPanel/VBox/ShipSelectTitle") as Label
		if t: t.text = "ELIGE TU NAVE" if es else "CHOOSE YOUR SHIP"
		var ssl := ship_select_dimmer.get_node_or_null("Center/ShipSelectPanel/VBox/ShipSectionLabel") as Label
		if ssl: ssl.text = "ELIGE TU NAVE" if es else "CHOOSE YOUR SHIP"
		var sub := ship_select_dimmer.get_node_or_null("Center/ShipSelectPanel/VBox/ShipSelectSubtitle") as Label
		if sub: sub.text = "CADA NAVE TIENE SU PROPIO DISPARO E HYPER RAYO" if es else "EACH SHIP HAS ITS OWN WEAPON & HYPER BEAM"
		var dl := ship_select_dimmer.get_node_or_null("Center/ShipSelectPanel/VBox/DifficultyLabel") as Label
		if dl: dl.text = "NIVEL DE DIFICULTAD" if es else "DIFFICULTY LEVEL"
		if diff_escudero_btn:
			diff_escudero_btn.text = "<"
			diff_escudero_btn.custom_minimum_size = Vector2(38, 30)
			diff_escudero_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if diff_guerrero_btn:
			diff_guerrero_btn.text = ">"
			diff_guerrero_btn.custom_minimum_size = Vector2(38, 30)
			diff_guerrero_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_update_difficulty_buttons()
		var s1 := ship_select_dimmer.get_node_or_null("Center/ShipSelectPanel/VBox/Ship1Row/Ship1Btn") as Button
		if s1: s1.text = "NAVE 1 · NOVA\nOrbes · Hyper Radial" if es else "SHIP 1 · NOVA\nOrbs · Radial Hyper"
		var s2 := ship_select_dimmer.get_node_or_null("Center/ShipSelectPanel/VBox/Ship2Row/Ship2Btn") as Button
		if s2: s2.text = "NAVE 2 · LÁSER\nLáser · Súper Láser" if es else "SHIP 2 · LASER\nLaser · Super Laser"
		var s3 := ship_select_dimmer.get_node_or_null("Center/ShipSelectPanel/VBox/Ship3Row/Ship3Btn") as Button
		if s3: s3.text = "NAVE 3 · SÓNICA\nOndas · Maremoto" if es else "SHIP 3 · SONIC\nWaves · Tidal Hyper"
		if play_button: play_button.text = "JUGAR" if es else "PLAY"
		var cb := ship_select_dimmer.get_node_or_null("Center/ShipSelectPanel/VBox/CancelBtn") as Button
		if cb: cb.text = "CANCELAR" if es else "CANCEL"
	if pause_dimmer != null:
		var pt := pause_dimmer.get_node_or_null("Center/PausePanel/VBox/PauseTitle") as Label
		if pt: pt.text = "PAUSA" if es else "PAUSED"
		var rb := pause_dimmer.get_node_or_null("Center/PausePanel/VBox/ResumeBtn") as Button
		if rb: rb.text = "CONTINUAR" if es else "RESUME"
		var rsb := pause_dimmer.get_node_or_null("Center/PausePanel/VBox/RestartBtn") as Button
		if rsb: rsb.text = "REINICIAR" if es else "RESTART"
		var peb := pause_dimmer.get_node_or_null("Center/PausePanel/VBox/PauseExitBtn") as Button
		if peb: peb.text = "SALIR" if es else "EXIT"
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
	play_button.visible = not for_continue
	difficulty_row.visible = not for_continue
	_update_ship_selection()
	_update_difficulty_buttons()
	if playfield:
		playfield.queue_redraw()

func _on_difficulty_selected(diff_id: int) -> void:
	if diff_id == 0:
		difficulty_level = posmod(difficulty_level - 1, 3)
	else:
		difficulty_level = posmod(difficulty_level + 1, 3)
	Haptics.pulse_light()
	RetroAudio.play_ui_click()
	_update_difficulty_buttons()

func _on_ship_select_cancel_pressed() -> void:
	if not is_ship_select:
		return
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	is_ship_select = false
	ship_select_dimmer.visible = false
	if _ship_select_for_continue:
		_ship_select_for_continue = false
		_show_continue_prompt()
	else:
		request_exit()

func _update_difficulty_buttons() -> void:
	var diff_names_es: Array[String] = ["FÁCIL", "NORMAL", "DIFÍCIL"]
	var diff_names_en: Array[String] = ["EASY", "NORMAL", "HARD"]
	if diff_escudero_btn:
		diff_escudero_btn.modulate = Color.WHITE
		diff_escudero_btn.add_theme_stylebox_override("normal", _get_selection_style(false))
		diff_escudero_btn.scale = Vector2.ONE
	if diff_caballero_btn:
		diff_caballero_btn.text = diff_names_es[difficulty_level] if _is_es() else diff_names_en[difficulty_level]
		diff_caballero_btn.modulate = Color.WHITE
		diff_caballero_btn.add_theme_stylebox_override("normal", _get_selection_style(false))
		diff_caballero_btn.scale = Vector2.ONE
	if diff_guerrero_btn:
		diff_guerrero_btn.modulate = Color.WHITE
		diff_guerrero_btn.add_theme_stylebox_override("normal", _get_selection_style(false))
		diff_guerrero_btn.scale = Vector2.ONE

func _get_selection_style(selected: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFB84C") if selected else Color("#2B193D")
	style.border_color = Color("#5CE1E6")
	style.set_border_width_all(1)
	style.border_width_bottom = 3
	style.set_corner_radius_all(6)
	return style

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

func _on_ship_selected(ship_id: int) -> void:
	if not is_ship_select:
		return
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	selected_ship = clampi(ship_id, 1, 3)
	_update_ship_selection()
	if not _ship_select_for_continue:
		return
	_start_selected_ship()

func _update_ship_selection() -> void:
	var ship_buttons: Array[Button] = [
		$HUDLayer/HUD/ShipSelectDimmer/Center/ShipSelectPanel/VBox/Ship1Row/Ship1Btn,
		$HUDLayer/HUD/ShipSelectDimmer/Center/ShipSelectPanel/VBox/Ship2Row/Ship2Btn,
		$HUDLayer/HUD/ShipSelectDimmer/Center/ShipSelectPanel/VBox/Ship3Row/Ship3Btn
	]
	for i in range(ship_buttons.size()):
		ship_buttons[i].modulate = Color.WHITE
		ship_buttons[i].add_theme_stylebox_override("normal", _get_selection_style(i + 1 == selected_ship))

func _on_play_pressed() -> void:
	if not is_ship_select or _ship_select_for_continue:
		return
	Haptics.pulse_medium()
	RetroAudio.play_insert_jingle()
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
		beam_tier = 1
		beam_timer = 0.0
		weapon_items = 0
		graze_charge = 0.0
		hyper_active_timer = 0.0
		_hyper_burst_cd = 0.0
		player_pos = Vector2((play_min.x + play_max.x) * 0.5, play_max.y - 52.0)
		_has_touch_target = false
		player_bullets.clear()
		enemy_bullets.clear()
		is_active = true
		_play_level_music(current_level)
		_update_hud()
		_show_banner(_t("¡CONTINUANDO!\n(%d RESTANTES)", "CONTINUING!\n(%d LEFT)") % continues_left, COL_PISTACHIO, 1.3, 13)
	else:
		is_active = true
		_start_level(1)

func _on_test_boss_pressed(boss_lvl: int) -> void:
	if not is_ship_select:
		return
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	is_ship_select = false
	ship_select_dimmer.visible = false
	var target_lvl: int = clampi(boss_lvl, 1, MAX_LEVELS)
	_start_level(target_lvl)
	level_intro_timer = 0.0
	level_time_left = 0.0
	boss_warning_timer = 0.0
	_spawn_boss()
	_show_banner("FINAL BOSS %d\n%s" % [target_lvl, BOSS_NAMES[target_lvl - 1]], COL_STRAWBERRY, 1.8, 18)
	_update_hud()

func _on_test_level_pressed(lvl: int) -> void:
	if not is_ship_select:
		return
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	is_ship_select = false
	ship_select_dimmer.visible = false
	is_active = true
	var target_lvl: int = clampi(lvl, 1, MAX_LEVELS)
	_start_level(target_lvl)
	_update_hud()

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
	invuln_timer = 1.0
	fire_timer = 0.0
	spawn_timer = 0.8
	elapsed_time = 0.0
	beam_tier = 1
	beam_timer = 0.0
	weapon_items = 0
	graze_charge = 0.0
	hyper_active_timer = 0.0
	_hyper_burst_cd = 0.0
	is_ship_select = false
	_ship_select_for_continue = false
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
	is_victory_flyout = false
	flyout_timer = 0.0
	is_galaxy_map = false
	galaxy_map_timer = 0.0
	is_continue_prompt = false
	player_bullets.clear()
	enemy_bullets.clear()
	enemies.clear()
	powerups.clear()
	special_prizes.clear()
	particles.clear()
	fx.reset()
	freeze_timer = 0.0
	shield_timer = 0.0
	bomb_flash_timer = 0.0
	gameover_dimmer.visible = false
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
	if event.is_action_pressed("ui_cancel") and not is_dying and not is_continue_prompt and not is_ship_select and not gameover_dimmer.visible:
		_toggle_pause(not is_paused)
		return

	if not is_active or is_paused or is_dying or is_continue_prompt or is_ship_select:
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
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
		_update_relative_touch_target(mm.position)
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed and st.position.y > 46.0:
			_has_touch_target = true
			_touch_anchor_world = _screen_to_world(st.position)
			_ship_anchor_pos = player_pos
			_target_touch_pos = player_pos
			if st.double_tap:
				if graze_charge >= 100.0 and hyper_active_timer <= 0.0:
					_activate_hyper_beam()
			else:

				_check_double_tap()
		else:

			_has_touch_target = false
	elif event is InputEventScreenDrag and _has_touch_target:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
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
		boss_death_burst_cd -= delta
		_update_particles(delta * 0.22)
		_update_stars(delta * 0.25)
		if boss != null:
			boss.flash = 1.0 if int(boss_death_timer * 20.0) % 2 == 0 else 0.0
			if boss_rig != null:
				boss_rig.position = boss.pos
				boss_rig.update_rig(delta * 0.25, player_pos, 0.0, 0.0, boss.flash)
			if boss_death_burst_cd <= 0.0:
				boss_death_burst_cd = 0.26
				var offset: Vector2 = Vector2(randf_range(-28.0, 28.0), randf_range(-18.0, 18.0))
				var cols: Array[Color] = [COL_STRAWBERRY, COL_VANILLA, COL_SKY]
				_spawn_explosion(boss.pos + offset, cols[randi() % cols.size()], 20, 185.0, 0.9, 4.5)
				_add_shake(0.35)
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
			if sec > 0:
				RetroAudio.play("continue_tick_urgent" if sec <= 3 else "continue_tick")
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
	_update_boss(enemy_delta)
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
	var dir: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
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

	if Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_SPACE):
		if graze_charge >= 100.0 and hyper_active_timer <= 0.0:
			_activate_hyper_beam()

func _clamp_player() -> void:
	player_pos.x = clampf(player_pos.x, play_min.x + 14.0, play_max.x - 14.0)
	player_pos.y = clampf(player_pos.y, play_min.y + 52.0, play_max.y - 20.0)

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
			var drop_x: float = randf_range(play_min.x + 28.0, play_max.x - 28.0)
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
		_show_banner("FINAL BOSS\n%s" % b_name, COL_STRAWBERRY, 2.5, 22)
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
		var lvl_factor: float = float(current_level - 1) / float(MAX_LEVELS - 1)
		spawn_timer = lerpf(1.15, 0.55, lvl_factor) * _get_diff_spawn_mult()
		_spawn_wave_by_role()

func _spawn_wave_by_role() -> void:
	var roll: float = randf()
	var x_min: float = play_min.x + 26.0
	var x_max: float = play_max.x - 26.0
	var y_top: float = play_min.y - 20.0
	var y_side_min: float = play_min.y + 72.0
	var y_side_max: float = play_max.y - 165.0

	# 40% de probabilidad de aparecer desde los costados (izquierda o derecha)
	if randf() < 0.40:
		var side: int = -1 if randf() < 0.5 else 1
		var spawn_x: float = (play_min.x - 16.0) if side == -1 else (play_max.x + 16.0)
		var spawn_y: float = randf_range(y_side_min, y_side_max)
		if roll < 0.35:
			# Grupo lateral de 3 naves cruzando en diagonal
			for k in range(3):
				var off: Vector2 = Vector2(float(-side * k) * 24.0, float(k) * 20.0)
				_spawn_enemy(EnemyType.SQUAD, Vector2(spawn_x, spawn_y) + off, side)
		elif roll < 0.70:
			_spawn_enemy(EnemyType.DASHER, Vector2(spawn_x, spawn_y), side)
		else:

			_spawn_enemy(EnemyType.KAMIKAZE, Vector2(spawn_x, spawn_y), side)
		return

	if roll < 0.28:
		_spawn_enemy(EnemyType.PAWN, Vector2(randf_range(x_min, x_max), y_top))
	elif roll < 0.45:
		_spawn_enemy(EnemyType.KAMIKAZE, Vector2(randf_range(x_min, x_max), y_top))
	elif roll < 0.60:
		var base_x: float = randf_range(x_min + 36.0, x_max - 36.0)
		for k in range(4):
			var offset: Vector2 = Vector2((float(k) - 1.5) * 24.0, absf(float(k) - 1.5) * -18.0)
			_spawn_enemy(EnemyType.SQUAD, Vector2(base_x, y_top) + offset)
	elif roll < 0.74:
		_spawn_enemy(EnemyType.DASHER, Vector2(randf_range(x_min + 10.0, x_max - 10.0), y_top))
	elif roll < 0.88:
		_spawn_enemy(EnemyType.SNIPER, Vector2(randf_range(x_min + 10.0, x_max - 10.0), y_top))
	else:
		var fort_count: int = 0
		for en in enemies:
			if en.type == EnemyType.FORTRESS:
				fort_count += 1
		if fort_count < 2:
			_spawn_enemy(EnemyType.FORTRESS, Vector2(randf_range(x_min + 22.0, x_max - 22.0), y_top - 4.0))
		else:

			_spawn_enemy(EnemyType.PAWN, Vector2(randf_range(x_min, x_max), y_top))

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
	e.fire_cd *= _get_diff_fire_cd_mult()
	e.fire_timer = randf_range(0.35, e.fire_cd)
	e.hyper_cd = randf_range(3.0, 6.2)
	enemies.append(e)

func _clear_boss_rig() -> void:
	if boss_rig != null and is_instance_valid(boss_rig):
		boss_rig.queue_free()
	boss_rig = null

func _spawn_boss() -> void:
	boss = BossData.new()
	boss.level = current_level
	boss.pos = Vector2((play_min.x + play_max.x) * 0.5, play_min.y - 48.0)
	boss.target_pos = Vector2((play_min.x + play_max.x) * 0.5, play_min.y + 100.0)
	# Jefes imponentes con mucha resistencia incluso contra Rayo Super
	boss.max_hp = maxi(100, int(round(float(650 + (current_level - 1) * 200) * _get_diff_hp_mult())))
	boss.hp = boss.max_hp
	boss.fire_timer = 1.0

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
		if boss.special_lock_timer > 0.0:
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

		# Jefe 3 (Crion): 3 láseres de cristal largos (cierran de 65° a 45° y se mantienen)
		if boss.level == 3:
			if boss.special_cooldown > 0.0:
				boss.special_cooldown = maxf(0.0, boss.special_cooldown - delta)
			if boss.hyper_beam_timer > 0.0:
				boss.hyper_beam_timer = maxf(0.0, boss.hyper_beam_timer - delta)
				if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and player_pos.y > boss.pos.y + 12.0:
					var origin3: Vector2 = boss.pos + Vector2(0, 18.0)
					var spread3: float = _get_boss3_beam_spread()
					for ang_off in [-spread3, 0.0, spread3]:
						var dir3 := Vector2(cos(PI * 0.5 + ang_off), sin(PI * 0.5 + ang_off))
						var to_p: Vector2 = player_pos - origin3
						var proj: float = to_p.dot(dir3)
						if proj > 0.0 and (to_p - dir3 * proj).length() <= 11.0:
							_damage_player()
							break
			elif boss.hyper_warn_timer > 0.0:
				boss.hyper_warn_timer -= delta
				if boss.hyper_warn_timer <= 0.0:
					boss.hyper_warn_timer = 0.0
					boss.hyper_beam_timer = 2.2
					RetroAudio.play_boss_beam()
					_add_shake(0.35)

		# Jefe 5 (Unit-09): 2 Súper Láseres estacionarios desde sus esferas laterales
		if boss.level == 5:
			if boss.hyper_beam_timer > 0.0:
				boss.hyper_beam_timer = maxf(0.0, boss.hyper_beam_timer - delta)
				if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and player_pos.y > boss.pos.y + 4.0:
					for sx5 in [-36.0, 36.0]:
						if absf(player_pos.x - (boss.pos.x + sx5)) <= 15.0:
							_damage_player()
							break
			elif boss.hyper_warn_timer > 0.0:
				boss.hyper_warn_timer -= delta
				if boss.hyper_warn_timer <= 0.0:
					boss.hyper_warn_timer = 0.0
					boss.hyper_beam_timer = 1.8
					RetroAudio.play_boss_beam()
					_add_shake(0.45)

		# Jefe 6 (Zoltar): Rayo Mental Dirigido + 4 bolas rebotantes laterales
		if boss.level == 6:
			var origin6: Vector2 = boss.pos + Vector2(0, 16.0)
			var dir6: Vector2 = (boss.target_pos - origin6).normalized()
			if dir6.length_squared() < 0.01:
				dir6 = Vector2.DOWN
			if boss.hyper_beam_timer > 0.0:
				boss.hyper_beam_timer = maxf(0.0, boss.hyper_beam_timer - delta)
				if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0:
					var to_p6: Vector2 = player_pos - origin6
					var proj6: float = to_p6.dot(dir6)
					if proj6 > 0.0 and (to_p6 - dir6 * proj6).length() <= 12.0:
						_damage_player()
			elif boss.hyper_warn_timer > 0.0:
				boss.hyper_warn_timer -= delta
				if boss.hyper_warn_timer <= 0.0:
					boss.hyper_warn_timer = 0.0
					boss.hyper_beam_timer = 0.75
					RetroAudio.play_boss_beam()
					_add_shake(0.35)
					for ang_off in [-0.85, -0.45, 0.45, 0.85]:
						var b_ang: float = PI * 0.5 + ang_off
						enemy_bullets.append(BulletData.new(origin6, Vector2(cos(b_ang), sin(b_ang)) * 185.0, 6.0, 3))

		# Jefe 7: 2 hyper-rayos especiales de 3s cada 30s mientras se mueven, con luz de preaviso
		if boss.level == 7:
			var b_offs: Array[float] = [-36.0, 36.0]
			if boss.level == 7:
				b_offs = [-30.0, 30.0]
			if boss.hyper_beam_timer > 0.0:
				boss.hyper_beam_timer = maxf(0.0, boss.hyper_beam_timer - delta)
				for side_x in b_offs:
					var bx: float = boss.pos.x + side_x
					if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and player_pos.y > boss.pos.y + 8.0 and absf(player_pos.x - bx) <= 13.0:
						_damage_player()
						break
			elif boss.hyper_warn_timer > 0.0:
				boss.hyper_warn_timer -= delta
				if boss.hyper_warn_timer <= 0.0:
					boss.hyper_warn_timer = 0.0
					boss.hyper_beam_timer = 3.0
					RetroAudio.play_boss_beam()
					_add_shake(0.4)
			elif boss.special_beams_left > 0:
				boss.special_cooldown -= delta
				if boss.special_cooldown <= 0.0:
					boss.special_beams_left -= 1
					boss.hyper_warn_timer = 1.25
					boss.special_cooldown = 30.0
					RetroAudio.play("boss_charge")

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
			RetroAudio.play_hit()
			boss_bar.value = boss.hp
			add_score(10)
			if boss.hp <= 0:
				_defeat_boss()
				return

	if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and boss.pos.distance_to(player_pos) <= 43.0 + PLAYER_HIT_RADIUS:
		_damage_player()

func _trigger_boss_special() -> void:
	if boss == null:
		return
	var origin: Vector2 = boss.pos + Vector2(0, 20.0)
	if boss_rig != null:
		boss_rig.trigger_recoil()
	match boss.level:
		1:
			for ang_off in [-0.85, 0.0, 0.85]:
				var b_ang: float = PI * 0.5 + ang_off
				enemy_bullets.append(BulletData.new(origin, Vector2(cos(b_ang), sin(b_ang)) * 225.0, 6.5, 4))
		2:
			for ang_off in [-0.42, 0.0, 0.42]:
				var p_ang: float = PI * 0.5 + ang_off
				enemy_bullets.append(BulletData.new(origin, Vector2(cos(p_ang), sin(p_ang)) * 135.0, 10.5))
			for hx in [-28.0, 0.0, 28.0]:
				var h_pos: Vector2 = boss.pos + Vector2(hx, 18.0)
				var h_dir: Vector2 = (player_pos - h_pos).normalized()
				enemy_bullets.append(BulletData.new(h_pos, h_dir * 145.0, 5.5, 0, 0.0, 0.0, 0.0, 3.0))
		3:
			boss.special_lock_timer = 3.05
			boss.hyper_warn_timer = 0.75
			boss.fire_timer = 3.2
			RetroAudio.play("boss_charge")
		4:
			# Jefe 4 (Vulkan): Bomba magma gigante que se fragmenta en 12 bolas de fuego
			enemy_bullets.append(BulletData.new(origin, Vector2(0, 145.0), 12.0, 0, 1.15))
			_add_shake(0.35)
		5:
			# Jefe 5 (Unit-09): Súper Láser estacionario
			boss.special_lock_timer = 2.65
			boss.hyper_warn_timer = 0.85
			boss.fire_timer = 2.8
			RetroAudio.play("boss_charge")
		6:
			# Jefe 6 (Zoltar): Rayo Mental Dirigido + 4 bolas rebotantes
			boss.special_lock_timer = 1.65
			boss.hyper_warn_timer = 0.75
			boss.fire_timer = 1.85
			boss.target_pos = player_pos
			RetroAudio.play("boss_charge")
		_:
			# Jefe 7 (Omega-Core): Juicio Omega (2 Hiper-Láseres + 4 bolas grandes rebotantes)
			boss.special_lock_timer = 2.85
			boss.hyper_warn_timer = 0.85
			boss.fire_timer = 3.0
			RetroAudio.play("boss_charge")
			for ang_off in [-0.85, -0.40, 0.40, 0.85]:
				var o_ang: float = PI * 0.5 + ang_off
				enemy_bullets.append(BulletData.new(origin, Vector2(cos(o_ang), sin(o_ang)) * 195.0, 8.5, 4))

func _fire_boss_pattern() -> void:
	if boss.hyper_warn_timer <= 0.0 and boss.hyper_beam_timer <= 0.0 and boss.special_lock_timer <= 0.0 and randf() < 0.28:
		_trigger_boss_special()
		if boss.special_lock_timer > 0.0:
			return
	var low_hp: bool = boss.hp <= int(boss.max_hp * 0.45)
	boss.pattern_step = (boss.pattern_step + 1) % 3
	var origin: Vector2 = boss.pos + Vector2(0, 20.0)
	var spd_mult: float = 1.0 + float(boss.level - 1) * 0.09
	var base_cd: float = maxf(0.58, 0.96 - float(boss.level - 1) * 0.05) * _get_diff_fire_cd_mult()
	boss.fire_timer = (base_cd * 0.72) if low_hp else base_cd
	if boss_rig != null:
		boss_rig.trigger_recoil()

	RetroAudio.play("boss_shot")
	match boss.level:
		1:
			# Jefe 1 (Zyrax): Abanico, lluvia vertical o bolas de ácido rebotantes en paredes
			if boss.pattern_step == 0:
				_spawn_fan(origin, (player_pos - origin).angle(), 3, 0.24, 165.0)
			elif boss.pattern_step == 1:
				for x_off in [-28, -10, 10, 28]:
					enemy_bullets.append(BulletData.new(boss.pos + Vector2(x_off, 18), Vector2(0, 180.0)))
			else:
				for ang_off in [-0.85, 0.0, 0.85]:
					var b_ang: float = PI * 0.5 + ang_off
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(b_ang), sin(b_ang)) * 225.0, 6.5, 4))
		2:
			# Jefe 2 (Kragor): Fuego cruzado, ráfaga en X o 2 orbes gigantes de plasma
			if boss.pattern_step == 0:
				for ang_deg in [45.0, 75.0, 105.0, 135.0]:
					var rad: float = deg_to_rad(ang_deg)
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(rad), sin(rad)) * 165.0))
			elif boss.pattern_step == 1:
				for ox in [-24, 0, 24]:
					var p: Vector2 = boss.pos + Vector2(ox, 16)
					var ang: float = (player_pos - p).angle()
					enemy_bullets.append(BulletData.new(p, Vector2(cos(ang), sin(ang)) * 190.0))
			else:
				for ang_off in [-0.42, 0.0, 0.42]:
					var p_ang: float = PI * 0.5 + ang_off
					enemy_bullets.append(BulletData.new(origin, Vector2(cos(p_ang), sin(p_ang)) * 135.0, 10.5))
		3:
			# Jefe 3 (Crion): Espiral, abanico o 3 láseres de cristal largos (con cooldown de 12s)
			if boss.pattern_step == 2 and boss.special_cooldown <= 0.0:
				boss.special_cooldown = 6.5
				boss.special_lock_timer = 3.05
				boss.hyper_warn_timer = 0.75
				boss.fire_timer = 3.2
				RetroAudio.play("boss_charge")
			elif boss.pattern_step == 1:
				_spawn_ring(origin, 10, elapsed_time * 1.8, 160.0)
			else:
				_spawn_fan(origin, (player_pos - origin).angle(), 5, 0.16, 205.0)
				for mx in [-38.0, -28.0, 28.0, 38.0]:
					var m_pos: Vector2 = boss.pos + Vector2(mx, 14.0)
					var m_ang: float = (player_pos - m_pos).angle()
					enemy_bullets.append(BulletData.new(m_pos, Vector2(cos(m_ang), sin(m_ang)) * 185.0, 5.8))
		4:
			# Jefe 4: Barrido en onda lateral + despliegue de escolta kamikaze
			var sweep_ang: float = PI * 0.5 + sin(elapsed_time * 3.0) * 0.55
			_spawn_fan(origin, sweep_ang, 5, 0.14, 160.0 * spd_mult)
			if boss.pattern_step == 0 and enemies.size() < 3:
				_spawn_enemy(EnemyType.KAMIKAZE, boss.pos + Vector2(randf_range(-26, 26), 24))
		5:
			# Jefe 5: Muro de energía con hueco móvil + anillo solar de 14 balas
			if boss.pattern_step == 1:
				_spawn_ring(origin, 14, elapsed_time * 0.9, 145.0 * spd_mult)
			else:

				var gap_idx: int = randi() % 6
				var span: float = (play_max.x - play_min.x) - 40.0
				for k in range(6):
					if k != gap_idx:
						var bx: float = play_min.x + 20.0 + (float(k) / 5.0) * span
						enemy_bullets.append(BulletData.new(Vector2(bx, boss.pos.y + 18), Vector2(0, 185.0)))
		6:
			# Jefe 6: Dificultad moderada (abanicos dobles suaves + anillo de 8)
			boss.fire_timer = (0.85 if low_hp else 1.12) * _get_diff_fire_cd_mult()
			_spawn_fan(boss.pos + Vector2(-28, 16), PI * 0.44, 2, 0.22, 165.0)
			_spawn_fan(boss.pos + Vector2(28, 16), PI * 0.56, 2, 0.22, 165.0)
			if boss.pattern_step == 0:
				_spawn_ring(origin, 8, -elapsed_time * 1.3, 135.0)
		_:
			# Jefe 7 (Omega Eclipse): Espiral de 16 balas + abanico apuntado + refuerzos
			_spawn_ring(origin, 16, elapsed_time * 2.6, 155.0 * spd_mult)
			_spawn_fan(origin, (player_pos - origin).angle(), 5 if low_hp else 4, 0.16, 215.0)
			if boss.pattern_step == 0 and enemies.size() < 2:
				_spawn_enemy(EnemyType.KAMIKAZE, Vector2(randf_range(play_min.x + 30.0, play_max.x - 30.0), play_min.y - 16.0))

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
	player_bullets.clear()
	hyper_active_timer = 0.0

	add_score(2000 * current_level)
	is_active = false
	is_boss_dying = true
	boss_death_timer = 2.2
	boss_death_burst_cd = 0.05

	_spawn_explosion(b_pos, COL_STRAWBERRY, 32, 190.0, 0.95, 4.8)
	_spawn_explosion(b_pos + Vector2(-18, -10), COL_VANILLA, 20, 160.0, 0.9, 4.2)
	_spawn_explosion(b_pos + Vector2(18, 10), COL_SKY, 20, 160.0, 0.9, 4.2)

	RetroAudio.stop_hyper()
	RetroAudio.stop_boss_beam()
	RetroAudio.play("explosion_boss")
	Haptics.pulse_heavy()
	_add_shake(0.85)
	_update_hud()

func _start_victory_flyout() -> void:
	is_victory_flyout = true
	flyout_timer = 2.0
	flyout_speed = 80.0
	_show_banner(_t("¡FELICITACIONES!\nHAS TERMINADO\nEL NIVEL %d", "CONGRATULATIONS!\nLEVEL %d\nCOMPLETE") % current_level, COL_PISTACHIO, 2.2, 14)
	RetroAudio.play("victory")

func _show_galaxy_map() -> void:
	is_galaxy_map = true
	galaxy_map_timer = 0.0
	galaxy_map_dimmer.visible = true
	if RetroAudio.hyper_player and RetroAudio.hyper_player.playing:
		RetroAudio.hyper_player.stop()
	RetroAudio.play_cartridge_music("res://assets/music/map.mp3", true)
	var next_lvl: int = current_level + 1
	map_status_label.text = _t("MISIÓN %d COMPLETADA\nRUMBO A MISIÓN %d: %s", "MISSION %d COMPLETE\nHEADING TO MISSION %d: %s") % [current_level, next_lvl, LEVEL_NAMES[next_lvl - 1]]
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

	# Coordenadas normalizadas de los 7 planetas/sectores en ruta de aventura
	var pts: Array[Vector2] = [
		Vector2(0.12, 0.80),
		Vector2(0.28, 0.58),
		Vector2(0.45, 0.72),
		Vector2(0.56, 0.42),
		Vector2(0.72, 0.56),
		Vector2(0.82, 0.28),
		Vector2(0.88, 0.14)
	]

	# Rutas entre planetas
	for i in range(MAX_LEVELS - 1):
		var p1: Vector2 = pts[i] * Vector2(w, h)
		var p2: Vector2 = pts[i + 1] * Vector2(w, h)
		var line_col: Color = Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.85) if i < current_level else Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.3)
		map_canvas.draw_line(p1, p2, line_col, 2.0)

	# Planetas (1..7)
	for i in range(MAX_LEVELS):
		var p: Vector2 = pts[i] * Vector2(w, h)
		var lvl_num: int = i + 1
		var p_col: Color = LEVEL_COLORS[i]
		if lvl_num <= current_level:
			map_canvas.draw_circle(p, 9.0, Color(COL_PISTACHIO.r, COL_PISTACHIO.g, COL_PISTACHIO.b, 0.3))
			map_canvas.draw_circle(p, 6.0, COL_PISTACHIO)
			map_canvas.draw_circle(p, 2.5, COL_VANILLA)
		elif lvl_num == current_level + 1:
			var pulse: float = 7.5 + sin(galaxy_map_timer * 8.0) * 2.0
			map_canvas.draw_circle(p, pulse, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.35))
			map_canvas.draw_circle(p, 6.0, COL_STRAWBERRY)
		else:

			map_canvas.draw_circle(p, 5.0, Color(p_col.r, p_col.g, p_col.b, 0.55))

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

func _update_enemies(delta: float) -> void:
	for i in range(enemies.size() - 1, -1, -1):
		var e: EnemyData = enemies[i]
		e.flash = maxf(0.0, e.flash - delta * 8.0)

		match e.type:
			EnemyType.PAWN:
				# Avance táctico en zigzag suave propio del soldado mecha
				e.pos.y += e.speed * delta
				e.pos.x += sin(elapsed_time * 3.2 + e.phase) * 32.0 * delta
				e.pos.x = clampf(e.pos.x, play_min.x + 16.0, play_max.x - 16.0)
			EnemyType.SQUAD:
				if e.from_side != 0:
					e.pos += e.vel * delta
				else:

					e.pos.y += e.speed * delta
					e.pos.x += sin(elapsed_time * 3.0 + e.phase) * 35.0 * delta
					e.pos.x = clampf(e.pos.x, play_min.x + 16.0, play_max.x - 16.0)
			EnemyType.KAMIKAZE:
				if e.state == 0:
					if e.from_side != 0:
						e.pos.x += float(-e.from_side) * e.speed * delta
						var enter_x: float = play_min.x + 55.0 if e.from_side == -1 else play_max.x - 55.0
						if (e.from_side == -1 and e.pos.x >= enter_x) or (e.from_side == 1 and e.pos.x <= enter_x):
							e.state = 1
							e.vel = (player_pos - e.pos).normalized() * (225.0 + float(current_level - 1) * 12.0)
					else:

						e.pos.y += e.speed * delta
						if e.pos.y >= play_min.y + 85.0:
							e.state = 1
							e.vel = (player_pos - e.pos).normalized() * (220.0 + float(current_level - 1) * 12.0)
				else:

					e.pos += e.vel * delta
			EnemyType.FORTRESS:
				var hold_y: float = play_min.y + 92.0
				if e.pos.y < hold_y:
					e.pos.y = move_toward(e.pos.y, hold_y, e.speed * delta)
				else:

					e.pos.x += sin(elapsed_time * 0.8 + e.phase) * 18.0 * delta
					e.pos.x = clampf(e.pos.x, play_min.x + 28.0, play_max.x - 28.0)
			EnemyType.DASHER:
				if e.from_side != 0:
					var mid_x: float = (play_min.x + play_max.x) * 0.5
					if e.state == 0:
						e.pos.x += float(-e.from_side) * e.speed * delta
						if (e.from_side == -1 and e.pos.x >= mid_x) or (e.from_side == 1 and e.pos.x <= mid_x):
							e.state = 1
							e.state_timer = 0.4
							_fire_enemy_pattern(e)
					elif e.state == 1:
						e.state_timer -= delta
						if e.state_timer <= 0.0:
							e.state = 2
					else:

						e.pos.x += float(-e.from_side) * e.speed * 1.15 * delta
				else:

					var dash_y: float = play_min.y + 210.0
					if e.state == 0:
						e.pos.y += e.speed * delta
						if e.pos.y >= dash_y:
							e.state = 1
							e.state_timer = 0.45
							_fire_enemy_pattern(e)
					elif e.state == 1:
						e.state_timer -= delta
						if e.state_timer <= 0.0:
							e.state = 2
					else:

						e.pos.y -= e.speed * 1.1 * delta
			EnemyType.SNIPER:
				var top_y: float = play_min.y + 62.0
				if e.pos.y < top_y:
					e.pos.y = move_toward(e.pos.y, top_y, e.speed * delta)
				else:

					e.pos.x += cos(elapsed_time * 1.6 + e.phase) * 75.0 * delta
					e.pos.x = clampf(e.pos.x, play_min.x + 20.0, play_max.x - 20.0)

		if e.type != EnemyType.KAMIKAZE and e.type != EnemyType.DASHER:
			e.fire_timer -= delta
			if e.fire_timer <= 0.0 and e.pos.y > play_min.y + 18.0 and e.pos.y < play_max.y - 120.0:
				e.fire_timer = e.fire_cd
				_fire_enemy_pattern(e)

		# Desde el nivel 4, todos los enemigos tienen ataque de hyper-rayo con aviso
		if current_level >= 4:
			if e.hyper_beam_timer > 0.0:
				e.hyper_beam_timer = maxf(0.0, e.hyper_beam_timer - delta)
				if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and player_pos.y > e.pos.y + 6.0 and absf(player_pos.x - e.pos.x) <= 8.0:
					_damage_player()
			elif e.hyper_warn_timer > 0.0:
				e.hyper_warn_timer -= delta
				if e.hyper_warn_timer <= 0.0:
					e.hyper_warn_timer = 0.0
					e.hyper_beam_timer = 1.1
					RetroAudio.play("enemy_beam")
			elif e.pos.y > play_min.y + 16.0 and e.pos.y < play_max.y - 140.0:
				e.hyper_cd -= delta
				if e.hyper_cd <= 0.0:
					e.hyper_warn_timer = 0.9
					e.hyper_cd = randf_range(5.5, 8.5)

		var hit_radius: float = 20.0 if e.type == EnemyType.FORTRESS else 12.0
		var destroyed: bool = false
		for b_idx in range(player_bullets.size() - 1, -1, -1):
			var pb: PlayerBulletData = player_bullets[b_idx]
			var r_sum: float = hit_radius + pb.hit_radius
			if pb.pos.distance_squared_to(e.pos) <= r_sum * r_sum:
				_swap_remove(player_bullets, b_idx)
				e.hp -= 1
				e.flash = 1.0
				if e.hp > 0:
					RetroAudio.play_hit()
				if e.hp <= 0:
					_destroy_enemy(i)
					destroyed = true
					break
		if destroyed:
			continue

		var contact_r: float = hit_radius + PLAYER_HIT_RADIUS
		if invuln_timer <= 0.0 and shield_timer <= 0.0 and hyper_active_timer <= 0.0 and e.pos.distance_squared_to(player_pos) <= contact_r * contact_r:
			_destroy_enemy(i)
			_damage_player()
			continue

		if e.pos.y > play_max.y + 45.0 or e.pos.y < play_min.y - 55.0 or e.pos.x < play_min.x - 65.0 or e.pos.x > play_max.x + 65.0:
			_swap_remove(enemies, i)

func _fire_enemy_pattern(e: EnemyData) -> void:
	var origin: Vector2 = e.pos + Vector2(0, 8.0)
	var spd_mult: float = 1.0 + float(current_level - 1) * 0.08
	RetroAudio.play("enemy_beam" if e.type == EnemyType.DASHER else "enemy_shot")
	match e.type:
		EnemyType.PAWN, EnemyType.SQUAD:
			enemy_bullets.append(BulletData.new(origin, Vector2(0, 165.0 * spd_mult)))
		EnemyType.FORTRESS:
			_spawn_fan(origin, (player_pos - origin).angle(), 5, 0.2, 145.0 * spd_mult)
		EnemyType.DASHER:
			_spawn_fan(origin, (player_pos - origin).angle(), 3, 0.22, 175.0 * spd_mult)
		EnemyType.SNIPER:
			var dir: Vector2 = (player_pos - origin).normalized()
			enemy_bullets.append(BulletData.new(origin, dir * 230.0 * spd_mult, 4.8))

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

	add_score(fx.kill(e.pos, pts, LEVEL_COLORS[current_level - 1]))
	_spawn_explosion(e.pos, LEVEL_COLORS[current_level - 1], 10)
	RetroAudio.play("explosion_big" if e.type == EnemyType.FORTRESS else "explosion_small", true)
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
			RetroAudio.play("freeze")
			_show_banner(_t("¡TIEMPO CONGELADO!\n(4.5s)", "TIME FREEZE!\n(4.5s)"), COL_SKY, 1.3, 14)
			_spawn_explosion(sp.pos, COL_SKY, 18)
		SpecialType.BOMB:
			bomb_flash_timer = 0.45
			_add_shake(0.75)
			RetroAudio.play("bomb")
			_show_banner(_t("¡BOMBA NOVA!", "NOVA BOMB!"), COL_STRAWBERRY, 1.2, 16)
			nova_waves.append({"pos": sp.pos, "radius": 12.0, "max_r": 480.0, "boss_hit": false})
		SpecialType.SHIELD:
			shield_timer = 5.0
			RetroAudio.play("shield")
			_show_banner(_t("¡CAMPO DE FUERZA!\n(5 SEGUNDOS)", "FORCE FIELD!\n(5 SECONDS)"), COL_PISTACHIO, 1.3, 14)
			_spawn_explosion(sp.pos, COL_PISTACHIO, 18)

	_update_hud()

func _collect_powerup(pu: PowerUpData) -> void:
	Haptics.pulse_medium()
	add_score(150)

	match pu.type:
		PowerUpType.WEAPON:
			var previous_tier: int = beam_tier
			if beam_tier < 3:
				weapon_items += 1
				if weapon_items >= 3:
					beam_tier += 1
					weapon_items = 0
					beam_timer = 20.0 if beam_tier == 1 else (16.0 if beam_tier == 2 else 12.0)
					_show_banner(_t("¡NIVEL DE ARMA %d!", "WEAPON LEVEL %d!") % beam_tier, COL_SKY if beam_tier < 3 else COL_STRAWBERRY, 1.1, 14)
				else:
					_show_banner(_t("ARMA %d (%d/3)", "WEAPON %d (%d/3)") % [beam_tier + 1, weapon_items], COL_SKY, 0.7, 11)
			else:
				beam_timer = minf(15.0, beam_timer + 3.0)
				_show_banner(_t("+3s NIVEL 3!", "+3s LEVEL 3!"), COL_STRAWBERRY, 0.7, 12)
			RetroAudio.play("weapon_up" if beam_tier > previous_tier else "powerup")
			_spawn_explosion(pu.pos, COL_STRAWBERRY, 10)
		PowerUpType.HEAL:
			RetroAudio.play("heal")
			if player_hp < MAX_HP:
				player_hp = mini(MAX_HP, player_hp + HEAL_AMOUNT)
				life_bar_timer = 3.0
				_show_banner("+%d VIDA!" % HEAL_AMOUNT, COL_PISTACHIO, 0.9, 13)
			else:

				add_score(250)
				_show_banner("MAX VIDA +250", COL_PISTACHIO, 0.8, 12)
			_spawn_explosion(pu.pos, COL_PISTACHIO, 10)
		PowerUpType.ENERGY:
			RetroAudio.play_powerup()
			graze_charge = minf(100.0, graze_charge + 35.0)
			_show_banner("+35% ENERGÍA!", COL_SKY, 0.8, 12)
			_spawn_explosion(pu.pos, COL_SKY, 10)

	_update_hud()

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
			graze_charge = minf(100.0, graze_charge + 14.0)
			_spawn_explosion(b.pos, COL_SKY, 4)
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
	if hyper_active_timer <= 0.0:
		RetroAudio.stop_hyper()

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
				boss.hp -= 2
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

func _damage_player() -> void:
	if shield_timer > 0.0 or hyper_active_timer > 0.0:
		return
	invuln_timer = 1.5
	fx.combo = 0
	life_bar_timer = 3.0
	player_hp = maxi(0, player_hp - _get_diff_damage())
	if player_hp > 0:
		RetroAudio.play("player_damage")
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
	RetroAudio.stop_boss_beam()
	RetroAudio.play("explosion_player")

	_spawn_explosion(player_pos, COL_STRAWBERRY, 28, 180.0, 0.9, 5.0)
	_spawn_explosion(player_pos, COL_SKY, 24, 140.0, 0.85, 4.0)
	_spawn_explosion(player_pos, COL_VANILLA, 18, 100.0, 0.8, 3.5)

func _on_death_explosion_finished() -> void:
	if continues_left > 0:
		_show_continue_prompt()
	else:
		_show_end_screen(false)

func _show_continue_prompt() -> void:
	is_continue_prompt = true
	continue_countdown = 10.0
	_last_countdown_sec = 10
	countdown_label.text = "10"
	continues_left_label.text = "CONTINUACIONES: %d / %d" % [continues_left, MAX_CONTINUES]
	continue_score_label.text = "SCORE: %06d" % current_score
	continue_dimmer.visible = true

func _toggle_pause(pause: bool) -> void:
	is_paused = pause
	pause_dimmer.visible = pause
	RetroAudio.set_music_ducking(pause)
	RetroAudio.play("pause")
	Haptics.pulse_light()

func _on_pause_pressed() -> void:
	if is_active and not is_dying and not is_continue_prompt:
		_toggle_pause(not is_paused)

func _on_resume_pressed() -> void:
	_toggle_pause(false)

func _on_continue_pressed() -> void:
	if not is_continue_prompt or continues_left <= 0:
		return
	Haptics.pulse_heavy()
	RetroAudio.play("continue_accept")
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

func _show_end_screen(won: bool) -> void:
	on_game_end(won)
	if won:
		minigame_completed.emit(won, current_score)

func on_game_end(won: bool) -> void:
	if not won:
		RetroAudio.play_gameover()
		gameover_title.text = _t("JUEGO TERMINADO", "GAME OVER")
		gameover_title.add_theme_color_override("font_color", COL_STRAWBERRY)
	else:
		RetroAudio.play("victory")
		gameover_title.text = _t("¡FINAL FELIZ · GALAXIA A SALVO!", "HAPPY ENDING · GALAXY SAVED!")
		gameover_title.add_theme_color_override("font_color", COL_PISTACHIO)

	boss_box.visible = false
	banner_label.visible = false
	alarm_flash.visible = false
	pause_dimmer.visible = false
	continue_dimmer.visible = false
	gameover_dimmer.visible = true
	var end_vbox: VBoxContainer = gameover_title.get_parent() as VBoxContainer
	if end_vbox != null:
		var end_img: TextureRect = end_vbox.get_node_or_null("EndingStoryImg") as TextureRect
		if won and ResourceLoader.exists("res://assets/story/astro_burst/boss_7_defeat.jpg"):
			if end_img == null:
				end_img = TextureRect.new()
				end_img.name = "EndingStoryImg"
				end_img.custom_minimum_size = Vector2(220, 120)
				end_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				end_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				end_vbox.add_child(end_img)
				end_vbox.move_child(end_img, 1)
			end_img.texture = load("res://assets/story/astro_burst/boss_7_defeat.jpg") as Texture2D
			end_img.visible = true
		elif end_img != null:
			end_img.visible = false
	var end_story: String = (STORY_DATA[6]["defeat"] if _is_es() else STORY_DATA_EN[6]["defeat"])
	var lose_msg: String = _t("Has perdido... la galaxia está perdida.", "You lost... the galaxy is lost.")
	level_reached_label.text = end_story if won else lose_msg
	level_reached_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if end_vbox != null:
		var retry_b := end_vbox.get_node_or_null("RetryBtn") as Button
		var eject_b := end_vbox.get_node_or_null("EjectBtn") as Button
		if retry_b != null:
			retry_b.visible = won
			retry_b.text = _t("VOLVER A JUGAR", "PLAY AGAIN")
		if eject_b != null:
			eject_b.text = _t("FINALIZAR", "FINISH") if won else _t("COMENZAR DE NUEVO", "START OVER")
	final_score_label.text = _t("SCORE FINAL: %06d", "FINAL SCORE: %06d") % current_score

	var prev_best: int = SaveManager.get_high_score("astro_burst")
	var is_new_record: bool = current_score > prev_best and current_score > 0
	if is_new_record:
		SaveManager.update_high_score("astro_burst", current_score)
	new_record_label.visible = is_new_record

	if not won:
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
	if beam_tier == 1:
		weapon_label.text = "RAYO %d/%d" % [weapon_items, MEDIO_REQ]
		weapon_label.add_theme_color_override("font_color", COL_SKY)
	elif beam_tier == 2:
		weapon_label.text = "RAYO II · %ds" % int(ceilf(beam_timer))
		weapon_label.add_theme_color_override("font_color", COL_VANILLA)
	else:
		weapon_label.text = "RAYO III · %ds" % int(ceilf(beam_timer))
		weapon_label.add_theme_color_override("font_color", COL_STRAWBERRY)

func _update_hud() -> void:
	if graze_charge < 100.0:
		_hyper_ready_announced = false
	elif not _hyper_ready_announced:
		_hyper_ready_announced = true
		RetroAudio.play("hyper_ready")
	if score_label:
		score_label.text = "PTS %06d" % current_score
	if health_label:
		health_label.text = "HP %d" % player_hp
		health_label.add_theme_color_override("font_color", COL_STRAWBERRY if player_hp <= 35 else COL_PISTACHIO)
	_update_weapon_label()
	if hyper_hint_label:
		hyper_hint_label.visible = (graze_charge >= 100.0 and hyper_active_timer <= 0.0)
		hyper_hint_label.tooltip_text = "Doble toque para activar Hyper"
	_update_timer_label()

func _on_retry_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	RetroAudio.set_music_ducking(false)
	reset_minigame()
	start_minigame()

func _on_exit_pressed() -> void:
	Haptics.pulse_medium()
	RetroAudio.play_ui_click()
	RetroAudio.set_music_ducking(false)
	_save_current_score()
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

	if boss != null and boss.level == 3:
		var origin3: Vector2 = boss.pos + Vector2(0, 18.0)
		var c_pal: Dictionary = _get_boss_palette(3)
		var c_prim: Color = c_pal["primary"]
		var c_comp: Color = c_pal["complement"]
		var spread3: float = _get_boss3_beam_spread()
		if boss.hyper_warn_timer > 0.0:
			var wa3: float = 0.35 + 0.45 * absf(sin(elapsed_time * 26.0))
			for ang_off in [-spread3, 0.0, spread3]:
				var dir3 := Vector2(cos(PI * 0.5 + ang_off), sin(PI * 0.5 + ang_off))
				playfield.draw_line(origin3, origin3 + dir3 * 650.0, Color(c_prim.r, c_prim.g, c_prim.b, wa3), 2.0)
		elif boss.hyper_beam_timer > 0.0:
			var bp3: float = 0.8 + 0.2 * sin(elapsed_time * 42.0)
			for ang_off in [-spread3, 0.0, spread3]:
				var dir3 := Vector2(cos(PI * 0.5 + ang_off), sin(PI * 0.5 + ang_off))
				playfield.draw_line(origin3, origin3 + dir3 * 650.0, Color(c_prim.r, c_prim.g, c_prim.b, 0.45 * bp3), 14.0)
				playfield.draw_line(origin3, origin3 + dir3 * 650.0, Color(c_comp.r, c_comp.g, c_comp.b, 0.95 * bp3), 5.0)

	if boss != null and boss.level == 5:
		var by5: float = boss.pos.y + 8.0
		var bh5: float = play_max.y - by5
		var p5: Dictionary = _get_boss_palette(5)
		var c5_prim: Color = p5["primary"]
		var c5_sec: Color = p5["secondary"]
		var c5_comp: Color = p5["complement"]
		if boss.hyper_warn_timer > 0.0:
			var wa5: float = 0.35 + 0.45 * absf(sin(elapsed_time * 26.0))
			for sx5 in [-36.0, 36.0]:
				var bx5: float = boss.pos.x + sx5
				playfield.draw_line(Vector2(bx5, by5), Vector2(bx5, play_max.y), Color(c5_comp.r, c5_comp.g, c5_comp.b, wa5), 2.5)
		elif boss.hyper_beam_timer > 0.0:
			var bp5: float = 0.8 + 0.2 * sin(elapsed_time * 42.0)
			for sx5 in [-36.0, 36.0]:
				var bx5: float = boss.pos.x + sx5
				playfield.draw_rect(Rect2(bx5 - 14.0, by5, 28.0, bh5), Color(c5_sec.r, c5_sec.g, c5_sec.b, 0.35 * bp5))
				playfield.draw_rect(Rect2(bx5 - 8.0, by5, 16.0, bh5), Color(c5_prim.r, c5_prim.g, c5_prim.b, 0.72 * bp5))
				playfield.draw_rect(Rect2(bx5 - 3.0, by5, 6.0, bh5), Color(c5_comp.r, c5_comp.g, c5_comp.b, 0.95 * bp5))

	if boss != null and boss.level == 6:
		var origin6: Vector2 = boss.pos + Vector2(0, 16.0)
		var dir6: Vector2 = (boss.target_pos - origin6).normalized()
		if dir6.length_squared() < 0.01:
			dir6 = Vector2.DOWN
		var p6: Dictionary = _get_boss_palette(6)
		var c6_prim: Color = p6["primary"]
		var c6_sec: Color = p6["secondary"]
		if boss.hyper_warn_timer > 0.0:
			var wa6: float = 0.35 + 0.45 * absf(sin(elapsed_time * 26.0))
			playfield.draw_line(origin6, origin6 + dir6 * 650.0, Color(c6_prim.r, c6_prim.g, c6_prim.b, wa6), 2.5)
		elif boss.hyper_beam_timer > 0.0:
			var bp6: float = 0.8 + 0.2 * sin(elapsed_time * 42.0)
			playfield.draw_line(origin6, origin6 + dir6 * 650.0, Color(c6_prim.r, c6_prim.g, c6_prim.b, 0.45 * bp6), 16.0)
			playfield.draw_line(origin6, origin6 + dir6 * 650.0, Color(c6_sec.r, c6_sec.g, c6_sec.b, 0.95 * bp6), 6.0)

	if boss != null and boss.level == 7:
		var b_offs: Array[float] = [-36.0, 36.0]
		var b_y_off: float = 12.0
		if boss.level == 7:
			b_offs = [-30.0, 30.0]
			b_y_off = 2.0
		if boss.hyper_warn_timer > 0.0:
			var warn_a: float = 0.35 + 0.45 * absf(sin(elapsed_time * 24.0))
			for sx in b_offs:
				var start_p := Vector2(boss.pos.x + sx, boss.pos.y + b_y_off)
				playfield.draw_line(start_p, Vector2(start_p.x, play_max.y), Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, warn_a), 2.0)
		elif boss.hyper_beam_timer > 0.0:
			var bpulse: float = 0.8 + 0.2 * sin(elapsed_time * 42.0)
			var hb_pal: Dictionary = _get_boss_palette(boss.level)
			var hb_sec: Color = hb_pal["secondary"]
			var hb_prim: Color = hb_pal["primary"]
			var hb_comp: Color = hb_pal["complement"]
			for sx in b_offs:
				var bx: float = boss.pos.x + sx
				var by: float = boss.pos.y + b_y_off
				var bh: float = play_max.y - by
				playfield.draw_rect(Rect2(bx - 16.0, by, 32.0, bh), Color(hb_sec.r, hb_sec.g, hb_sec.b, 0.35 * bpulse))
				playfield.draw_rect(Rect2(bx - 9.0, by, 18.0, bh), Color(hb_prim.r, hb_prim.g, hb_prim.b, 0.70 * bpulse))
				playfield.draw_rect(Rect2(bx - 4.0, by, 8.0, bh), Color(hb_comp.r, hb_comp.g, hb_comp.b, 0.95 * bpulse))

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

	var orb_pulse: float = 0.85 + 0.2 * sin(elapsed_time * 18.0)
	var b_pal: Dictionary = _get_boss_palette(boss.level if boss != null else current_level)
	var eb_prim: Color = b_pal["primary"]
	var eb_sec: Color = b_pal["secondary"]
	var eb_comp: Color = b_pal["complement"]
	var col_tail := Color(eb_sec.r, eb_sec.g, eb_sec.b, 0.45)
	var col_glow := Color(eb_sec.r, eb_sec.g, eb_sec.b, 0.28)
	for b in enemy_bullets:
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
			playfield.draw_string(bar_font, Vector2(hx, by_bot - 4.0), "HYPER BEAM", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_SKY)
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
			playfield.draw_string(bar_font, Vector2(bx, by_bot - 4.0), "WEAPON", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_STRAWBERRY)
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
	var pos: Vector2 = e.pos
	var flash: bool = e.flash > 0.2
	var core_pulse: float = 0.8 + 0.25 * sin(elapsed_time * 10.0 + e.phase)
	var firing_soon: bool = e.fire_timer < 0.20 and e.type != EnemyType.KAMIKAZE
	var flame_h: float = 4.0 + float(int(elapsed_time * 24.0) % 4)
	var lvl: int = clampi(current_level, 1, MAX_LEVELS)
	var b_pal: Dictionary = _get_boss_palette(lvl)
	var prim: Color = b_pal["primary"]
	var sec: Color = b_pal["secondary"]
	var core_base: Color = b_pal["complement"]
	var flash_col: Color = COL_VANILLA
	var fill_solid: bool = (lvl != 5)

	var c_prim: Color = flash_col if flash else prim
	var c_sec: Color = flash_col if flash else sec
	var c_core: Color = COL_VANILLA if firing_soon else core_base
	var hull_fill: Color = flash_col if flash else COL_OCEAN

	match e.type:
		EnemyType.PAWN:
			var wing_spread: float = 10.0 + sin(elapsed_time * 5.0 + e.phase) * 2.5
			playfield.draw_rect(Rect2(pos + Vector2(-2.0, -10.0 - flame_h), Vector2(4.0, flame_h)), c_sec)
			playfield.draw_rect(Rect2(pos - Vector2(wing_spread + 4.0, 4.0), Vector2(5.0, 9.0)), c_prim, fill_solid, 1.5)
			playfield.draw_rect(Rect2(pos + Vector2(wing_spread - 1.0, -4.0), Vector2(5.0, 9.0)), c_prim, fill_solid, 1.5)
			if fill_solid:
				playfield.draw_rect(Rect2(pos - Vector2(8.0, 7.0), Vector2(16.0, 14.0)), hull_fill)
			playfield.draw_rect(Rect2(pos - Vector2(6.5, 5.5), Vector2(13.0, 11.0)), c_sec, false, 1.5)
			playfield.draw_rect(Rect2(pos - Vector2(3.5 * core_pulse, 3.5 * core_pulse), Vector2(7.0 * core_pulse, 7.0 * core_pulse)), c_core)
		EnemyType.KAMIKAZE:
			# Nave interceptor con alas escalonadas, cabina circular, doble propulsor y aro giratorio
			var blink_white: bool = flash or (e.state == 1 and int(elapsed_time * 24.0) % 2 == 0)
			var k_col: Color = COL_VANILLA if blink_white else prim
			var k_trim: Color = COL_VANILLA if blink_white else sec
			var rot: float = elapsed_time * (7.0 if e.state == 1 else 3.0) + e.phase
			var thr_h: float = flame_h + (3.0 if e.state == 1 else 0.0)
			playfield.draw_rect(Rect2(pos + Vector2(-6.5, -11.0 - thr_h), Vector2(3.0, thr_h)), COL_STRAWBERRY)
			playfield.draw_rect(Rect2(pos + Vector2(3.5, -11.0 - thr_h), Vector2(3.0, thr_h)), COL_STRAWBERRY)
			playfield.draw_rect(Rect2(pos - Vector2(13.0, 8.0), Vector2(26.0, 5.0)), k_col, fill_solid, 1.5)
			playfield.draw_rect(Rect2(pos - Vector2(9.0, 3.0), Vector2(18.0, 6.0)), k_col, fill_solid, 1.5)
			if fill_solid:
				playfield.draw_rect(Rect2(pos - Vector2(4.0, 11.0), Vector2(8.0, 22.0)), hull_fill)
			playfield.draw_rect(Rect2(pos - Vector2(4.0, 11.0), Vector2(8.0, 22.0)), k_trim, false, 1.4)
			playfield.draw_rect(Rect2(pos - Vector2(2.0, -8.0), Vector2(4.0, 6.0)), COL_APRICOT)
			if int(elapsed_time * 10.0 + e.phase) % 2 == 0:
				playfield.draw_circle(pos + Vector2(-13.0, -5.5), 2.0, COL_VANILLA)
				playfield.draw_circle(pos + Vector2(13.0, -5.5), 2.0, COL_VANILLA)
			playfield.draw_circle(pos, 3.0, COL_VANILLA)
		EnemyType.SQUAD:
			var tip_on: bool = int(elapsed_time * 8.0 + e.phase) % 2 == 0
			playfield.draw_rect(Rect2(pos - Vector2(12.0, 1.0), Vector2(24.0, 4.0)), c_prim, fill_solid, 1.5)
			if fill_solid:
				playfield.draw_rect(Rect2(pos - Vector2(7.0, 6.0), Vector2(14.0, 10.0)), hull_fill)
			playfield.draw_rect(Rect2(pos - Vector2(5.5, 4.5), Vector2(11.0, 7.0)), c_sec, false, 1.5)
			playfield.draw_rect(Rect2(pos - Vector2(2.5, 2.5), Vector2(5.0, 5.0)), c_core)
			if tip_on:
				playfield.draw_rect(Rect2(pos + Vector2(-13.0, -2.0), Vector2(3.0, 3.0)), c_sec)
				playfield.draw_rect(Rect2(pos + Vector2(10.0, -2.0), Vector2(3.0, 3.0)), c_sec)
		EnemyType.DASHER:
			playfield.draw_rect(Rect2(pos + Vector2(-10.0, -8.0 - flame_h), Vector2(3.5, flame_h)), COL_STRAWBERRY)
			playfield.draw_rect(Rect2(pos + Vector2(6.5, -8.0 - flame_h), Vector2(3.5, flame_h)), COL_STRAWBERRY)
			playfield.draw_rect(Rect2(pos - Vector2(11.0, 6.0), Vector2(5.0, 14.0)), c_sec, fill_solid, 1.5)
			playfield.draw_rect(Rect2(pos + Vector2(6.0, -6.0), Vector2(5.0, 14.0)), c_sec, fill_solid, 1.5)
			playfield.draw_rect(Rect2(pos - Vector2(5.0, 10.0), Vector2(10.0, 20.0)), c_prim, fill_solid, 1.5)
			playfield.draw_rect(Rect2(pos - Vector2(2.0, 3.0), Vector2(4.0, 8.0)), COL_VANILLA)
		EnemyType.SNIPER:
			# Nave railgun con alas estabilizadoras oscilantes, mira rotatoria y bobinas de energía
			var ring_rot: float = elapsed_time * 2.5 + e.phase
			var wing_osc: float = sin(elapsed_time * 4.5 + e.phase) * 1.8
			playfield.draw_rect(Rect2(pos + Vector2(-15.0 - wing_osc, -7.0), Vector2(6.0, 15.0)), c_prim, fill_solid, 1.5)
			playfield.draw_rect(Rect2(pos + Vector2(9.0 + wing_osc, -7.0), Vector2(6.0, 15.0)), c_prim, fill_solid, 1.5)
			playfield.draw_rect(Rect2(pos + Vector2(-17.0 - wing_osc, -3.0), Vector2(3.0, 7.0)), c_sec)
			playfield.draw_rect(Rect2(pos + Vector2(14.0 + wing_osc, -3.0), Vector2(3.0, 7.0)), c_sec)
			if fill_solid:
				playfield.draw_rect(Rect2(pos - Vector2(7.0, 9.0), Vector2(14.0, 14.0)), hull_fill)
			playfield.draw_rect(Rect2(pos - Vector2(7.0, 9.0), Vector2(14.0, 14.0)), c_sec, false, 1.5)
			playfield.draw_rect(Rect2(pos + Vector2(-2.5, 5.0), Vector2(5.0, 15.0)), c_core)
			var coil_col: Color = COL_VANILLA if firing_soon else COL_APRICOT
			playfield.draw_rect(Rect2(pos + Vector2(-5.0, 9.0), Vector2(10.0, 2.5)), coil_col)
			playfield.draw_rect(Rect2(pos + Vector2(-5.0, 14.0), Vector2(10.0, 2.5)), coil_col)
			playfield.draw_circle(pos - Vector2(0.0, 2.0), 2.8, COL_VANILLA)
			playfield.draw_circle(pos + Vector2(0.0, 20.5), 3.2 if firing_soon else 2.0, COL_VANILLA)
		EnemyType.FORTRESS:
			# Acorazado pesado con puente, proa, 4 cañones frontales y escudo orbital
			var sh_rot: float = -elapsed_time * 2.2 + e.phase
			var muzzle_r: float = 2.8 if firing_soon else 1.8
			playfield.draw_rect(Rect2(pos + Vector2(-18.0, 6.0), Vector2(3.5, 11.0)), c_core)
			playfield.draw_rect(Rect2(pos + Vector2(-8.5, 8.0), Vector2(3.5, 13.0)), c_sec)
			playfield.draw_rect(Rect2(pos + Vector2(5.0, 8.0), Vector2(3.5, 13.0)), c_sec)
			playfield.draw_rect(Rect2(pos + Vector2(14.5, 6.0), Vector2(3.5, 11.0)), c_core)
			playfield.draw_circle(pos + Vector2(-16.25, 17.5), muzzle_r * 0.9, COL_APRICOT)
			playfield.draw_circle(pos + Vector2(-6.75, 21.5), muzzle_r, COL_VANILLA if firing_soon else COL_STRAWBERRY)
			playfield.draw_circle(pos + Vector2(6.75, 21.5), muzzle_r, COL_VANILLA if firing_soon else COL_STRAWBERRY)
			playfield.draw_circle(pos + Vector2(16.25, 17.5), muzzle_r * 0.9, COL_APRICOT)
			playfield.draw_rect(Rect2(pos - Vector2(21.0, 8.0), Vector2(42.0, 16.0)), c_prim, fill_solid, 1.6)
			if fill_solid:
				playfield.draw_rect(Rect2(pos - Vector2(14.0, 14.0), Vector2(28.0, 24.0)), hull_fill)
			playfield.draw_rect(Rect2(pos - Vector2(14.0, 14.0), Vector2(28.0, 24.0)), c_sec, false, 1.6)
			playfield.draw_rect(Rect2(pos - Vector2(7.0, 17.0), Vector2(14.0, 5.0)), COL_APRICOT)
			playfield.draw_rect(Rect2(pos - Vector2(5.0, -8.0), Vector2(10.0, 5.0)), c_prim)
			for px in [-6.5, 6.5]:
				playfield.draw_circle(pos + Vector2(px, -2.0), 3.2 * core_pulse, c_core)

	# Motivo geométrico distintivo por sector (Niveles 2..7)
	var span: float = 22.0 if e.type == EnemyType.FORTRESS else 12.0
	match lvl:
		2: # Antenas tóxicas superiores
			playfield.draw_rect(Rect2(pos + Vector2(-span * 0.65, -12.0), Vector2(3.0, 5.0)), c_prim)
			playfield.draw_rect(Rect2(pos + Vector2(span * 0.65 - 3.0, -12.0), Vector2(3.0, 5.0)), c_prim)
		3: # Aletas solares laterales anchas
			playfield.draw_rect(Rect2(pos + Vector2(-span - 4.0, -2.0), Vector2(4.0, 6.0)), c_prim)
			playfield.draw_rect(Rect2(pos + Vector2(span, -2.0), Vector2(4.0, 6.0)), c_prim)
		4: # Cristales de escarcha en las esquinas
			playfield.draw_circle(pos + Vector2(-span, -6.0), 2.5, COL_VANILLA)
			playfield.draw_circle(pos + Vector2(span, -6.0), 2.5, COL_VANILLA)
		5: # Aura espectral hueca rotatoria
			var g_rot: float = elapsed_time * 3.5 + e.phase
			playfield.draw_arc(pos, span + 4.0, g_rot, g_rot + PI * 0.85, 12, Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.55), 1.4)
		6: # Cuernos carmesí de ataque hacia abajo
			playfield.draw_rect(Rect2(pos + Vector2(-span * 0.75, 4.0), Vector2(3.0, 8.0)), COL_STRAWBERRY)
			playfield.draw_rect(Rect2(pos + Vector2(span * 0.75 - 3.0, 4.0), Vector2(3.0, 8.0)), COL_STRAWBERRY)
		7: # Doble anillo orbital del Abismo Final
			var a_rot: float = -elapsed_time * 3.8 + e.phase
			playfield.draw_arc(pos, span + 5.0, a_rot, a_rot + PI * 1.2, 16, Color(COL_SKY.r, COL_SKY.g, COL_SKY.b, 0.8), 1.6)

	# Aviso y hyper-rayo enemigo a partir del nivel 4
	if e.hyper_warn_timer > 0.0:
		var wa: float = 0.35 + 0.45 * absf(sin(elapsed_time * 26.0))
		playfield.draw_circle(pos + Vector2(0.0, 10.0), 5.0, Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, wa))
		playfield.draw_line(pos + Vector2(0.0, 10.0), Vector2(pos.x, play_max.y), Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, wa), 1.5)
	elif e.hyper_beam_timer > 0.0:
		var ep: float = 0.8 + 0.2 * sin(elapsed_time * 40.0)
		var ey: float = pos.y + 10.0
		var eh: float = play_max.y - ey
		playfield.draw_rect(Rect2(pos.x - 8.0, ey, 16.0, eh), Color(COL_STRAWBERRY.r, COL_STRAWBERRY.g, COL_STRAWBERRY.b, 0.35 * ep))
		playfield.draw_rect(Rect2(pos.x - 4.0, ey, 8.0, eh), Color(COL_APRICOT.r, COL_APRICOT.g, COL_APRICOT.b, 0.7 * ep))
		playfield.draw_rect(Rect2(pos.x - 2.0, ey, 4.0, eh), Color(COL_VANILLA.r, COL_VANILLA.g, COL_VANILLA.b, 0.95 * ep))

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
	_story_dimmer.color = Color(0.05, 0.03, 0.12, 0.96)
	_story_dimmer.visible = false
	_story_dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_root.add_child(_story_dimmer)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_story_dimmer.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(288.0, 0.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	_story_title_label = Label.new()
	_story_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_title_label.add_theme_font_size_override("font_size", 13)
	_story_title_label.add_theme_color_override("font_color", COL_APRICOT)
	vbox.add_child(_story_title_label)

	var portrait_frame := PanelContainer.new()
	portrait_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var portrait_style := StyleBoxFlat.new()
	portrait_style.bg_color = Color(0.0, 0.0, 0.0, 1.0)
	portrait_style.border_color = COL_SKY
	portrait_style.set_border_width_all(2)
	portrait_style.set_content_margin_all(2)
	portrait_frame.add_theme_stylebox_override("panel", portrait_style)
	vbox.add_child(portrait_frame)

	_story_portrait = TextureRect.new()
	_story_portrait.custom_minimum_size = Vector2(248.0, 152.0)
	_story_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_story_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_story_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait_frame.add_child(_story_portrait)

	_story_text_label = Label.new()
	_story_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_text_label.add_theme_font_size_override("font_size", 11)
	_story_text_label.add_theme_color_override("font_color", COL_VANILLA)
	vbox.add_child(_story_text_label)

	_story_continue_btn = Button.new()
	_story_continue_btn.text = _t("CONTINUAR", "CONTINUE")
	_story_continue_btn.custom_minimum_size = Vector2(160.0, 32.0)
	_story_continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_story_continue_btn.pressed.connect(_on_story_continue_pressed)
	vbox.add_child(_story_continue_btn)

func _show_story_card(lvl: int, is_intro: bool) -> void:
	if not _story_dimmer:
		return
	is_story_card = true
	_story_is_intro = is_intro
	var idx: int = clampi(lvl - 1, 0, STORY_DATA.size() - 1)
	var data: Dictionary = STORY_DATA[idx] if _is_es() else STORY_DATA_EN[idx]
	var prefix: String = _t("AMENAZA DETECTADA", "THREAT DETECTED") if is_intro else _t("VILLANO DERROTADO", "VILLAIN DEFEATED")
	if _story_continue_btn:
		_story_continue_btn.text = _t("CONTINUAR", "CONTINUE")
	_story_title_label.text = "%s\n%s" % [prefix, String(data.get("villain", ""))]
	_story_title_label.add_theme_color_override("font_color", COL_STRAWBERRY if is_intro else COL_PISTACHIO)
	_story_text_label.text = String(data.get("intro" if is_intro else "defeat", ""))

	var suffix: String = "intro" if is_intro else "defeat"
	var img_path: String = "res://assets/story/astro_burst/boss_%d_%s.jpg" % [lvl, suffix]
	var portrait_frame: Control = _story_portrait.get_parent() as Control
	if ResourceLoader.exists(img_path):
		_story_portrait.texture = load(img_path)
		_story_portrait.visible = true
		if portrait_frame:
			portrait_frame.visible = true
	else:
		_story_portrait.texture = null
		_story_portrait.visible = false
		if portrait_frame:
			portrait_frame.visible = false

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
		var sec_name: String = LEVEL_NAMES[current_level - 1]
		_show_banner("MISIÓN %d:\n%s" % [current_level, sec_name], COL_SKY, 1.8, 16)
		_play_level_music(current_level)
	else:
		if current_level >= MAX_LEVELS:
			_show_end_screen(true)
		else:
			_start_victory_flyout()
