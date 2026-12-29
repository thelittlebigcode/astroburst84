extends RefCounted

## Perfiles tácticos de escuadrones e IA enemiga para los 11 niveles de Astro Burst.
## La dificultad escala mediante formaciones coordinadas, roles complementarios y
## comportamientos impredecibles en lugar de simple spam de naves o proyectiles.

# Coincide con enum EnemyType en minigame_astro_burst.gd
const TYPE_PAWN: int = 0
const TYPE_KAMIKAZE: int = 1
const TYPE_FORTRESS: int = 2
const TYPE_SQUAD: int = 3
const TYPE_DASHER: int = 4
const TYPE_SNIPER: int = 5

# Banderas de comportamiento táctico (bitmask)
const AI_NONE: int = 0
const AI_LEAD_AIM: int = 1 << 0          # Puntería predictiva según movimiento del jugador
const AI_BOUNCE_SHOTS: int = 1 << 1      # Proyectiles con 1 rebote en bordes laterales
const AI_WAVE_BULLETS: int = 1 << 2      # Proyectiles con ondulación senoidal ácida
const AI_FEINT_SHIFT: int = 1 << 3       # Cambio rápido de carril antes de disparar
const AI_FREEZE_BULLETS: int = 1 << 4    # Balas psíquicas que pausan brevemente en el aire
const AI_SNIPER_DART_BURST: int = 1 << 5 # Ráfaga de dardos de precisión en Snipers
const AI_DOUBLE_DASH: int = 1 << 6       # Dashers realizan una segunda pasada diagonal
const AI_SYNCED_SALVO: int = 1 << 7      # Escuadrón sincroniza su cadencia de fuego
const AI_KAMIKAZE_FEINT: int = 1 << 8    # Kamikaze hace pausa telegrafiada antes de embestir
const AI_PRISM_LASER: int = 1 << 9       # Haz prismático estrecho en Snipers/Fortress de élite
const AI_SWARM_ENRAGED: int = 1 << 10    # Escolta acelera brevemente al caer un líder/Fortress

enum FormationType {
	SOLO_SCOUT,
	V_WEDGE,
	ARROW_ASSAULT,
	SIDE_DIAGONAL,
	PINCER_FLANK,
	SNIPER_LINE,
	PHALANX_SHIELD,
	DIAMOND_SQUAD,
	CROSSFIRE_CORRIDOR,
	CORSAIR_BROADSIDE,
	PHOENIX_SWOOP,
	SWARM_SURROUND,
	PRISM_TRIANGLE,
	PHASE_AMBUSH,
	OMEGA_GAUNTLET,
}

static var _next_formation_id: int = 1


static func get_level_profile(level: int) -> Dictionary:
	var lvl: int = clampi(level, 1, 11)
	match lvl:
		1:
			# Nivel 1 — Zyrax: Fundamentos legibles, cuñas en V y entradas suaves
			return {
				"ai_flags": AI_SYNCED_SALVO,
				"wave_cd_mult": 1.10,
				"formations": [
					{"id": FormationType.SOLO_SCOUT, "w": 22},
					{"id": FormationType.V_WEDGE, "w": 36},
					{"id": FormationType.SIDE_DIAGONAL, "w": 24},
					{"id": FormationType.ARROW_ASSAULT, "w": 18},
				],
			}
		2:
			# Nivel 2 — Kragor: Presión frontal, flechas agresivas y kamikazes con finta
			return {
				"ai_flags": AI_KAMIKAZE_FEINT | AI_SYNCED_SALVO,
				"wave_cd_mult": 1.05,
				"formations": [
					{"id": FormationType.ARROW_ASSAULT, "w": 32},
					{"id": FormationType.V_WEDGE, "w": 22},
					{"id": FormationType.SIDE_DIAGONAL, "w": 24},
					{"id": FormationType.SNIPER_LINE, "w": 12},
					{"id": FormationType.PHALANX_SHIELD, "w": 10},
				],
			}
		3:
			# Nivel 3 — Crion: Pinzas criogénicas laterales y líneas de Snipers
			return {
				"ai_flags": AI_SYNCED_SALVO | AI_SNIPER_DART_BURST,
				"wave_cd_mult": 1.02,
				"formations": [
					{"id": FormationType.PINCER_FLANK, "w": 32},
					{"id": FormationType.SNIPER_LINE, "w": 26},
					{"id": FormationType.V_WEDGE, "w": 20},
					{"id": FormationType.PHALANX_SHIELD, "w": 12},
					{"id": FormationType.SIDE_DIAGONAL, "w": 10},
				],
			}
		4:
			# Nivel 4 — Vulkan: Falanges blindadas (Fortress + escolta) y asedio pesado
			return {
				"ai_flags": AI_KAMIKAZE_FEINT | AI_SYNCED_SALVO,
				"wave_cd_mult": 1.32,
				"formations": [
					{"id": FormationType.PHALANX_SHIELD, "w": 34},
					{"id": FormationType.ARROW_ASSAULT, "w": 22},
					{"id": FormationType.PINCER_FLANK, "w": 22},
					{"id": FormationType.SNIPER_LINE, "w": 22},
				],
			}
		5:
			# Nivel 5 — Unit-09: Precisión algorítmica, diamantes y corredores de fuego cruzado
			return {
				"ai_flags": AI_LEAD_AIM | AI_SYNCED_SALVO | AI_SNIPER_DART_BURST,
				"wave_cd_mult": 1.29,
				"formations": [
					{"id": FormationType.DIAMOND_SQUAD, "w": 30},
					{"id": FormationType.CROSSFIRE_CORRIDOR, "w": 30},
					{"id": FormationType.SNIPER_LINE, "w": 20},
					{"id": FormationType.PHALANX_SHIELD, "w": 20},
				],
			}
		6:
			# Nivel 6 — Drakor: Andanadas corsarias con disparos rebotantes en paredes
			return {
				"ai_flags": AI_BOUNCE_SHOTS | AI_SYNCED_SALVO,
				"wave_cd_mult": 1.26,
				"formations": [
					{"id": FormationType.CORSAIR_BROADSIDE, "w": 34},
					{"id": FormationType.PHALANX_SHIELD, "w": 24},
					{"id": FormationType.PINCER_FLANK, "w": 22},
					{"id": FormationType.CROSSFIRE_CORRIDOR, "w": 20},
				],
			}
		7:
			# Nivel 7 — Taron: Alas en picada, Dashers con doble pasada y fintas ágiles
			return {
				"ai_flags": AI_DOUBLE_DASH | AI_KAMIKAZE_FEINT | AI_LEAD_AIM,
				"wave_cd_mult": 1.24,
				"formations": [
					{"id": FormationType.PHOENIX_SWOOP, "w": 34},
					{"id": FormationType.CROSSFIRE_CORRIDOR, "w": 24},
					{"id": FormationType.PINCER_FLANK, "w": 22},
					{"id": FormationType.DIAMOND_SQUAD, "w": 20},
				],
			}
		8:
			# Nivel 8 — Vylan: Enjambre envolvente, balas ácidas ondulantes y rabia de colmena
			return {
				"ai_flags": AI_WAVE_BULLETS | AI_SWARM_ENRAGED | AI_KAMIKAZE_FEINT,
				"wave_cd_mult": 1.21,
				"formations": [
					{"id": FormationType.SWARM_SURROUND, "w": 34},
					{"id": FormationType.PINCER_FLANK, "w": 24},
					{"id": FormationType.PHALANX_SHIELD, "w": 22},
					{"id": FormationType.PHOENIX_SWOOP, "w": 20},
				],
			}
		9:
			# Nivel 9 — Krysthal: Triángulos prismáticos, haces precisos y puntería predictiva
			return {
				"ai_flags": AI_LEAD_AIM | AI_PRISM_LASER | AI_SYNCED_SALVO | AI_SNIPER_DART_BURST,
				"wave_cd_mult": 1.19,
				"formations": [
					{"id": FormationType.PRISM_TRIANGLE, "w": 34},
					{"id": FormationType.DIAMOND_SQUAD, "w": 24},
					{"id": FormationType.CROSSFIRE_CORRIDOR, "w": 22},
					{"id": FormationType.SNIPER_LINE, "w": 20},
				],
			}
		10:
			# Nivel 10 — Zoltar: Emboscadas de fase, fintas de carril y balas psíquicas congeladas
			return {
				"ai_flags": AI_FEINT_SHIFT | AI_FREEZE_BULLETS | AI_BOUNCE_SHOTS | AI_LEAD_AIM,
				"wave_cd_mult": 1.16,
				"formations": [
					{"id": FormationType.PHASE_AMBUSH, "w": 34},
					{"id": FormationType.PRISM_TRIANGLE, "w": 22},
					{"id": FormationType.CORSAIR_BROADSIDE, "w": 22},
					{"id": FormationType.SWARM_SURROUND, "w": 22},
				],
			}
		_:
			# Nivel 11 — Eclipse Omega: Guantelete imperial de élite combinando tácticas maestras
			return {
				"ai_flags": AI_LEAD_AIM | AI_FEINT_SHIFT | AI_DOUBLE_DASH | AI_BOUNCE_SHOTS | AI_PRISM_LASER | AI_SYNCED_SALVO,
				"wave_cd_mult": 1.14,
				"formations": [
					{"id": FormationType.OMEGA_GAUNTLET, "w": 32},
					{"id": FormationType.PRISM_TRIANGLE, "w": 20},
					{"id": FormationType.PHASE_AMBUSH, "w": 18},
					{"id": FormationType.CROSSFIRE_CORRIDOR, "w": 16},
					{"id": FormationType.PHALANX_SHIELD, "w": 14},
				],
			}


static func pick_formation(level: int) -> int:
	var prof: Dictionary = get_level_profile(level)
	var list: Array = prof["formations"]
	var total: int = 0
	for entry in list:
		total += int(entry["w"])
	var roll: int = randi() % maxi(1, total)
	var acc: int = 0
	for entry in list:
		acc += int(entry["w"])
		if roll < acc:
			return int(entry["id"])
	return FormationType.V_WEDGE


static func _make_entry(etype: int, pos: Vector2, from_side: int, ai_flags: int, form_id: int, fire_delay: float = -1.0, target_x: float = -1.0) -> Dictionary:
	return {
		"type": etype,
		"pos": pos,
		"from_side": from_side,
		"ai_flags": ai_flags,
		"formation_id": form_id,
		"fire_delay": fire_delay,
		"target_x": target_x,
	}


static func build_formation_spawns(formation: int, play_min: Vector2, play_max: Vector2, level: int, current_fortress_count: int) -> Array[Dictionary]:
	var spawns: Array[Dictionary] = []
	var prof: Dictionary = get_level_profile(level)
	var flags: int = int(prof["ai_flags"])
	var form_id: int = _next_formation_id
	_next_formation_id += 1

	var x_min: float = play_min.x + 28.0
	var x_max: float = play_max.x - 28.0
	var mid_x: float = (play_min.x + play_max.x) * 0.5
	var y_top: float = play_min.y - 20.0
	var y_side_min: float = play_min.y + 76.0
	var y_side_max: float = play_max.y - 185.0
	var can_fortress: bool = current_fortress_count < 2

	match formation:
		FormationType.SOLO_SCOUT:
			spawns.append(_make_entry(TYPE_PAWN, Vector2(randf_range(x_min, x_max), y_top), 0, flags, form_id, 0.75))
			if level >= 2:
				spawns.append(_make_entry(TYPE_KAMIKAZE, Vector2(randf_range(x_min, x_max), y_top - 26.0), 0, flags, form_id))

		FormationType.V_WEDGE:
			var cx: float = clampf(randf_range(x_min + 42.0, x_max - 42.0), x_min + 42.0, x_max - 42.0)
			for k in range(3):
				var off_x: float = (float(k) - 1.0) * 32.0
				var off_y: float = -absf(float(k) - 1.0) * 18.0
				spawns.append(_make_entry(TYPE_PAWN, Vector2(cx + off_x, y_top + off_y), 0, flags, form_id, 0.85))

		FormationType.ARROW_ASSAULT:
			var ax: float = clampf(randf_range(x_min + 36.0, x_max - 36.0), x_min + 36.0, x_max - 36.0)
			spawns.append(_make_entry(TYPE_DASHER, Vector2(ax, y_top), 0, flags, form_id))
			spawns.append(_make_entry(TYPE_SQUAD, Vector2(ax - 32.0, y_top - 22.0), 0, flags, form_id, 0.95))
			spawns.append(_make_entry(TYPE_SQUAD, Vector2(ax + 32.0, y_top - 22.0), 0, flags, form_id, 0.95))

		FormationType.SIDE_DIAGONAL:
			var side: int = -1 if randf() < 0.5 else 1
			var sx: float = (play_min.x - 16.0) if side == -1 else (play_max.x + 16.0)
			var sy: float = randf_range(y_side_min, y_side_max)
			for k in range(3):
				var off: Vector2 = Vector2(float(-side * k) * 32.0, float(k) * 26.0)
				spawns.append(_make_entry(TYPE_SQUAD, Vector2(sx, sy) + off, side, flags, form_id, 0.70 + float(k) * 0.14))

		FormationType.PINCER_FLANK:
			# Dos escuadrones sincronizados entrando desde izquierda y derecha
			var py: float = randf_range(y_side_min, y_side_max - 30.0)
			for k in range(2):
				spawns.append(_make_entry(TYPE_SQUAD, Vector2(play_min.x - 16.0 - float(k) * 30.0, py + float(k) * 24.0), -1, flags, form_id, 0.85))
				spawns.append(_make_entry(TYPE_SQUAD, Vector2(play_max.x + 16.0 + float(k) * 30.0, py + float(k) * 24.0), 1, flags, form_id, 0.85))

		FormationType.SNIPER_LINE:
			var left_s: float = lerpf(x_min, mid_x, 0.45)
			var right_s: float = lerpf(mid_x, x_max, 0.55)
			spawns.append(_make_entry(TYPE_SNIPER, Vector2(left_s, y_top), 0, flags, form_id, 0.95))
			spawns.append(_make_entry(TYPE_SNIPER, Vector2(right_s, y_top - 10.0), 0, flags, form_id, 1.20))
			if level >= 5:
				spawns.append(_make_entry(TYPE_PAWN, Vector2(mid_x, y_top - 24.0), 0, flags, form_id, 0.85))

		FormationType.PHALANX_SHIELD:
			# Fortress al frente protegiendo escoltas en retaguardia
			var fx: float = clampf(randf_range(x_min + 46.0, x_max - 46.0), x_min + 46.0, x_max - 46.0)
			if can_fortress:
				spawns.append(_make_entry(TYPE_FORTRESS, Vector2(fx, y_top - 4.0), 0, flags, form_id, 1.05))
				spawns.append(_make_entry(TYPE_PAWN, Vector2(fx - 40.0, y_top - 26.0), 0, flags, form_id, 0.90))
				spawns.append(_make_entry(TYPE_PAWN, Vector2(fx + 40.0, y_top - 26.0), 0, flags, form_id, 0.90))
			else:
				spawns.append(_make_entry(TYPE_SNIPER, Vector2(fx - 34.0, y_top), 0, flags, form_id, 0.90))
				spawns.append(_make_entry(TYPE_SNIPER, Vector2(fx + 34.0, y_top), 0, flags, form_id, 0.90))
				spawns.append(_make_entry(TYPE_KAMIKAZE, Vector2(fx, y_top - 22.0), 0, flags, form_id))

		FormationType.DIAMOND_SQUAD:
			var dx: float = clampf(randf_range(x_min + 48.0, x_max - 48.0), x_min + 48.0, x_max - 48.0)
			spawns.append(_make_entry(TYPE_PAWN, Vector2(dx, y_top), 0, flags, form_id, 0.85))
			spawns.append(_make_entry(TYPE_SQUAD, Vector2(dx - 34.0, y_top - 22.0), 0, flags, form_id, 0.85))
			spawns.append(_make_entry(TYPE_SQUAD, Vector2(dx + 34.0, y_top - 22.0), 0, flags, form_id, 0.85))
			spawns.append(_make_entry(TYPE_SNIPER, Vector2(dx, y_top - 44.0), 0, flags, form_id, 1.15))

		FormationType.CROSSFIRE_CORRIDOR:
			# Sniper fijando arriba mientras 2 Dashers cruzan por ambos lados
			spawns.append(_make_entry(TYPE_SNIPER, Vector2(mid_x + randf_range(-40.0, 40.0), y_top), 0, flags, form_id, 0.95))
			var cy: float = randf_range(y_side_min, y_side_max - 20.0)
			spawns.append(_make_entry(TYPE_DASHER, Vector2(play_min.x - 16.0, cy), -1, flags, form_id))
			spawns.append(_make_entry(TYPE_DASHER, Vector2(play_max.x + 16.0, cy + 36.0), 1, flags, form_id))

		FormationType.CORSAIR_BROADSIDE:
			# Escuadrón pirata en diagonal cruzada + escolta con rebote
			var by: float = randf_range(y_side_min, y_side_max - 40.0)
			spawns.append(_make_entry(TYPE_SQUAD, Vector2(play_min.x - 16.0, by), -1, flags, form_id, 0.75))
			spawns.append(_make_entry(TYPE_SQUAD, Vector2(play_min.x - 48.0, by + 28.0), -1, flags, form_id, 0.95))
			spawns.append(_make_entry(TYPE_SQUAD, Vector2(play_max.x + 16.0, by + 14.0), 1, flags, form_id, 0.75))
			spawns.append(_make_entry(TYPE_PAWN, Vector2(mid_x, y_top), 0, flags, form_id, 0.90))

		FormationType.PHOENIX_SWOOP:
			# Doble Dasher en picada + Kamikazes flanqueando
			var px: float = clampf(randf_range(x_min + 52.0, x_max - 52.0), x_min + 52.0, x_max - 52.0)
			spawns.append(_make_entry(TYPE_DASHER, Vector2(px - 36.0, y_top), 0, flags, form_id))
			spawns.append(_make_entry(TYPE_DASHER, Vector2(px + 36.0, y_top - 14.0), 0, flags, form_id))
			spawns.append(_make_entry(TYPE_KAMIKAZE, Vector2(play_min.x - 16.0, randf_range(y_side_min, y_side_max)), -1, flags, form_id))
			spawns.append(_make_entry(TYPE_KAMIKAZE, Vector2(play_max.x + 16.0, randf_range(y_side_min, y_side_max)), 1, flags, form_id))

		FormationType.SWARM_SURROUND:
			# Enjambre escalonado desde arriba y los costados
			if can_fortress:
				spawns.append(_make_entry(TYPE_FORTRESS, Vector2(mid_x, y_top - 6.0), 0, flags, form_id, 1.0))
			else:
				spawns.append(_make_entry(TYPE_SQUAD, Vector2(mid_x, y_top), 0, flags, form_id, 0.8))
			var sy2: float = randf_range(y_side_min, y_side_max - 20.0)
			spawns.append(_make_entry(TYPE_KAMIKAZE, Vector2(play_min.x - 16.0, sy2), -1, flags, form_id))
			spawns.append(_make_entry(TYPE_KAMIKAZE, Vector2(play_max.x + 16.0, sy2), 1, flags, form_id))
			spawns.append(_make_entry(TYPE_PAWN, Vector2(x_min + 22.0, y_top - 24.0), 0, flags, form_id, 0.95))
			spawns.append(_make_entry(TYPE_PAWN, Vector2(x_max - 22.0, y_top - 24.0), 0, flags, form_id, 0.95))

		FormationType.PRISM_TRIANGLE:
			# 3 naves en vértices precisos (2 Snipers + 1 Squad central) con sincronización
			var tx: float = clampf(randf_range(x_min + 54.0, x_max - 54.0), x_min + 54.0, x_max - 54.0)
			spawns.append(_make_entry(TYPE_SNIPER, Vector2(tx - 46.0, y_top), 0, flags, form_id, 0.95))
			spawns.append(_make_entry(TYPE_SNIPER, Vector2(tx + 46.0, y_top), 0, flags, form_id, 0.95))
			spawns.append(_make_entry(TYPE_SQUAD, Vector2(tx, y_top - 30.0), 0, flags, form_id, 0.95))

		FormationType.PHASE_AMBUSH:
			# Naves con finta lateral (cambian hacia target_x antes de disparar)
			var lx: float = lerpf(x_min, mid_x, 0.35)
			var rx: float = lerpf(mid_x, x_max, 0.65)
			spawns.append(_make_entry(TYPE_PAWN, Vector2(lx, y_top), 0, flags, form_id, 0.85, rx))
			spawns.append(_make_entry(TYPE_PAWN, Vector2(rx, y_top - 14.0), 0, flags, form_id, 0.85, lx))
			spawns.append(_make_entry(TYPE_SNIPER, Vector2(mid_x, y_top - 28.0), 0, flags, form_id, 1.05))
			var side_p: int = -1 if randf() < 0.5 else 1
			var dash_x: float = (play_min.x - 16.0) if side_p == -1 else (play_max.x + 16.0)
			spawns.append(_make_entry(TYPE_DASHER, Vector2(dash_x, randf_range(y_side_min, y_side_max)), side_p, flags, form_id))

		FormationType.OMEGA_GAUNTLET:
			# Nivel 11: Escuadrón imperial mixto de alta coordinación
			if can_fortress:
				spawns.append(_make_entry(TYPE_FORTRESS, Vector2(mid_x, y_top - 6.0), 0, flags, form_id, 0.95))
			else:
				spawns.append(_make_entry(TYPE_SNIPER, Vector2(mid_x, y_top), 0, flags, form_id, 0.90))
			spawns.append(_make_entry(TYPE_SNIPER, Vector2(x_min + 26.0, y_top - 22.0), 0, flags, form_id, 1.05))
			spawns.append(_make_entry(TYPE_SNIPER, Vector2(x_max - 26.0, y_top - 22.0), 0, flags, form_id, 1.05))
			var gy: float = randf_range(y_side_min, y_side_max - 20.0)
			spawns.append(_make_entry(TYPE_DASHER, Vector2(play_min.x - 16.0, gy), -1, flags, form_id))
			spawns.append(_make_entry(TYPE_DASHER, Vector2(play_max.x + 16.0, gy + 24.0), 1, flags, form_id))

	return spawns
