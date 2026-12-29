extends RefCounted

## Perfiles personalizados de movimiento, fases y Hyper-Rayos para los Jefes 1 al 10.
## El Jefe Final 11 (Emperador Omega-Core) conserva su lógica original intacta en minigame_astro_burst.gd.

const REFUGE_MARGIN: float = 62.0


static func get_profile(level: int) -> Dictionary:
	var lvl: int = clampi(level, 1, 10)
	match lvl:
		1:
			# Zyrax: Aguijón Ácido Convergente (introductorio, refugio amplio en bordes)
			return {
				"warn_dur": 0.85,
				"beam_dur": 1.45,
				"cooldown": 7.5,
				"center_on_warn": false,
				"retarget_p2": false,
			}
		2:
			# Kragor: Aliento Dracónico Abierto (2 haces que se abren desde el centro)
			return {
				"warn_dur": 0.82,
				"beam_dur": 1.75,
				"cooldown": 7.2,
				"center_on_warn": true,
				"retarget_p2": false,
			}
		3:
			# Crion: Tridente Criogénico en Pinza (3 haces que cierran de 38° a 16°)
			return {
				"warn_dur": 0.78,
				"beam_dur": 2.20,
				"cooldown": 6.8,
				"center_on_warn": false,
				"retarget_p2": false,
			}
		4:
			# Vulkan: Haz Magmático Barrido (D->I o I->D con refugio garantizado)
			return {
				"warn_dur": 0.85,
				"beam_dur": 2.40,
				"cooldown": 7.5,
				"center_on_warn": true,
				"retarget_p2": false,
			}
		5:
			# Unit-09: Corredor de Juicio Móvil (2 súper láseres que abren/cierran pasillo)
			return {
				"warn_dur": 0.85,
				"beam_dur": 2.15,
				"cooldown": 6.8,
				"center_on_warn": true,
				"retarget_p2": false,
			}
		6:
			# Drakor: Cañón del Caos (gran rayo central + salva lateral rebotante)
			return {
				"warn_dur": 0.82,
				"beam_dur": 1.65,
				"cooldown": 6.5,
				"center_on_warn": false,
				"retarget_p2": false,
			}
		7:
			# Taron: Alas de Fénix en Tijera (2 haces diagonales que se cruzan en X)
			return {
				"warn_dur": 0.80,
				"beam_dur": 2.10,
				"cooldown": 6.5,
				"center_on_warn": true,
				"retarget_p2": false,
			}
		8:
			# Vylan: Columna Corrosiva Ondulante (rayo ácido que oscila en onda senoidal)
			return {
				"warn_dur": 0.78,
				"beam_dur": 2.20,
				"cooldown": 6.2,
				"center_on_warn": true,
				"retarget_p2": false,
			}
		9:
			# Krysthal: Refracción Prismática (rayo dorado al nodo central + 4 haces giratorios)
			return {
				"warn_dur": 0.82,
				"beam_dur": 2.25,
				"cooldown": 6.2,
				"center_on_warn": true,
				"retarget_p2": false,
			}
		_:
			# 10 — Zoltar: Rayo Mental de Doble Enfoque (dirigido al jugador; re-enfoca en Fase 2)
			return {
				"warn_dur": 0.75,
				"beam_dur": 0.80,
				"cooldown": 5.8,
				"center_on_warn": false,
				"retarget_p2": true,
			}


static func pick_waypoint(level: int, current_pos: Vector2, player_pos: Vector2, play_min: Vector2, play_max: Vector2, is_phase2: bool, move_step: int) -> Dictionary:
	var lvl: int = clampi(level, 1, 10)
	var min_x: float = play_min.x + 54.0
	var max_x: float = play_max.x - 54.0
	var mid_x: float = (play_min.x + play_max.x) * 0.5
	var top_y: float = play_min.y + 78.0
	var mid_y: float = play_min.y + 118.0
	var low_y: float = play_min.y + 148.0
	var rage: float = 1.25 if is_phase2 else 1.0

	match lvl:
		1:
			# Zyrax: Saltos cortos tipo avispa entre 3 carriles
			var lanes: Array[float] = [lerpf(min_x, mid_x, 0.35), mid_x, lerpf(mid_x, max_x, 0.65)]
			var tx: float = lanes[move_step % 3]
			var ty: float = top_y + (22.0 if move_step % 2 == 0 else 4.0)
			return {"target": Vector2(tx, ty), "speed": 115.0 * rage, "timer": 1.05 / rage}
		2:
			# Kragor: Embestidas frontales siguiendo parcialmente al jugador
			var charge: bool = (move_step % 2 == 0)
			var tx2: float = clampf(player_pos.x + randf_range(-34.0, 34.0), min_x, max_x)
			var ty2: float = low_y if charge else top_y + 6.0
			return {"target": Vector2(tx2, ty2), "speed": (175.0 if charge else 95.0) * rage, "timer": (0.85 if charge else 1.0) / rage}
		3:
			# Crion: Deslizamiento glacial amplio en arco superior
			var side3: float = -1.0 if move_step % 2 == 0 else 1.0
			var tx3: float = mid_x + side3 * ((max_x - min_x) * 0.42)
			var ty3: float = top_y + 16.0
			return {"target": Vector2(tx3, ty3), "speed": 88.0 * rage, "timer": 1.35 / rage}
		4:
			# Vulkan: Anclaje pesado alternando centro y flancos cercanos
			var offsets4: Array[float] = [0.0, -52.0, 0.0, 52.0]
			var tx4: float = clampf(mid_x + offsets4[move_step % 4], min_x, max_x)
			var ty4: float = mid_y + (16.0 if move_step % 2 == 0 else -12.0)
			return {"target": Vector2(tx4, ty4), "speed": 74.0 * rage, "timer": 1.45 / rage}
		5:
			# Unit-09: Snapping preciso a nodos de cuadrícula táctica
			var grid_x: Array[float] = [min_x + 12.0, mid_x, max_x - 12.0, lerpf(min_x, mid_x, 0.5), lerpf(mid_x, max_x, 0.5)]
			var tx5: float = grid_x[move_step % grid_x.size()]
			var ty5: float = top_y + (36.0 if move_step % 3 == 0 else 8.0)
			return {"target": Vector2(tx5, ty5), "speed": 225.0 * rage, "timer": 0.78 / rage}
		6:
			# Drakor: Barrido ancho de acorazado presentando babor y estribor
			var tx6: float = min_x + 6.0 if move_step % 2 == 0 else max_x - 6.0
			var ty6: float = mid_y - 6.0
			return {"target": Vector2(tx6, ty6), "speed": 105.0 * rage, "timer": 1.40 / rage}
		7:
			# Taron: Vuelo en figura de "8" fluido de fénix
			var pts7: Array[Vector2] = [
				Vector2(min_x + 14.0, top_y + 10.0),
				Vector2(mid_x, mid_y + 18.0),
				Vector2(max_x - 14.0, top_y + 10.0),
				Vector2(mid_x, top_y + 4.0),
			]
			return {"target": pts7[move_step % 4], "speed": 165.0 * rage, "timer": 0.92 / rage}
		8:
			# Vylan: Órbita elíptica tensa alrededor del centro superior
			var ang8: float = float(move_step) * (TAU / 6.0)
			var rx8: float = (max_x - min_x) * 0.44
			var tx8: float = mid_x + cos(ang8) * rx8
			var ty8: float = mid_y - 12.0 + sin(ang8) * 28.0
			return {"target": Vector2(tx8, ty8), "speed": 135.0 * rage, "timer": 0.90 / rage}
		9:
			# Krysthal: Vértices exactos de un triángulo prismático
			var tri9: Array[Vector2] = [
				Vector2(mid_x, top_y + 4.0),
				Vector2(min_x + 18.0, mid_y + 16.0),
				Vector2(max_x - 18.0, mid_y + 16.0),
			]
			return {"target": tri9[move_step % 3], "speed": 150.0 * rage, "timer": 1.05 / rage}
		_:
			# 10 — Zoltar: Deriva errática con micro-fintas rápidas
			var far_x: float = max_x - 12.0 if current_pos.x < mid_x else min_x + 12.0
			var tx10: float = lerpf(far_x, clampf(player_pos.x, min_x, max_x), randf_range(0.15, 0.55))
			var ty10: float = randf_range(top_y + 4.0, low_y - 6.0)
			return {"target": Vector2(tx10, ty10), "speed": 210.0 * rage, "timer": 0.72 / rage}


static func _ray_to_bounds(origin: Vector2, dir: Vector2, play_min: Vector2, play_max: Vector2) -> Dictionary:
	var d: Vector2 = dir.normalized()
	if d.length_squared() < 0.001:
		d = Vector2.DOWN
	var max_len: float = 720.0
	if d.y > 0.02:
		max_len = minf(max_len, (play_max.y - origin.y) / d.y)
	elif d.y < -0.02:
		max_len = minf(max_len, (play_min.y - origin.y) / d.y)
	if d.x > 0.02:
		max_len = minf(max_len, (play_max.x - origin.x) / d.x)
	elif d.x < -0.02:
		max_len = minf(max_len, (play_min.x - origin.x) / d.x)
	max_len = maxf(12.0, max_len)
	return {
		"length": max_len,
		"impact": origin + d * max_len,
	}


static func _seg(origin: Vector2, dir: Vector2, length: float, hw: float, seed_id: int, impact: Vector2, has_impact: bool = true, use_secondary: bool = false) -> Dictionary:
	return {
		"origin": origin,
		"dir": dir.normalized(),
		"length": length,
		"hw": hw,
		"seed_id": seed_id,
		"impact": impact,
		"has_impact": has_impact,
		"use_secondary": use_secondary,
	}


static func compute_hyper_segments(level: int, boss_pos: Vector2, target_pos: Vector2, play_min: Vector2, play_max: Vector2, elapsed_beam: float, total_beam: float, sweep_dir: float, is_phase2: bool, is_warning: bool) -> Array[Dictionary]:
	var segs: Array[Dictionary] = []
	var lvl: int = clampi(level, 1, 10)
	var t: float = 0.0 if is_warning else clampf(elapsed_beam / maxf(0.01, total_beam), 0.0, 1.0)

	match lvl:
		1:
			# Zyrax: Aguijón Ácido Convergente (rayo central fino + 2 cortos laterales en Fase 2)
			var o1: Vector2 = boss_pos + Vector2(0.0, 20.0)
			var r1: Dictionary = _ray_to_bounds(o1, Vector2.DOWN, play_min, play_max)
			segs.append(_seg(o1, Vector2.DOWN, float(r1["length"]), 9.5, 11, r1["impact"]))
			if is_phase2:
				for s1: float in [-1.0, 1.0]:
					var ang1: float = PI * 0.5 + s1 * deg_to_rad(28.0)
					var d1 := Vector2(cos(ang1), sin(ang1))
					var r1s: Dictionary = _ray_to_bounds(o1, d1, play_min, play_max)
					segs.append(_seg(o1, d1, float(r1s["length"]), 7.5, 12 + int(s1 * 5.0), r1s["impact"], true, true))

		2:
			# Kragor: Aliento Dracónico Abierto (2 haces que se abren desde ±7° hasta ±32°)
			var o2: Vector2 = boss_pos + Vector2(0.0, 20.0)
			var open_rad: float = deg_to_rad(7.0) if is_warning else lerpf(deg_to_rad(7.0), deg_to_rad(32.0 if not is_phase2 else 38.0), t)
			for s2: float in [-1.0, 1.0]:
				var ang2: float = PI * 0.5 + s2 * open_rad
				var d2 := Vector2(cos(ang2), sin(ang2))
				var r2: Dictionary = _ray_to_bounds(o2, d2, play_min, play_max)
				segs.append(_seg(o2, d2, float(r2["length"]), 10.5, 20 + int(s2 * 10.0), r2["impact"]))

		3:
			# Crion: Tridente Criogénico en Pinza (3 haces que cierran de 38° a 16°)
			var o3: Vector2 = boss_pos + Vector2(0.0, 18.0)
			var close_time: float = 0.50 if is_phase2 else 0.65
			var spread3: float = deg_to_rad(38.0) if is_warning else lerpf(deg_to_rad(38.0), deg_to_rad(16.0), clampf(elapsed_beam / close_time, 0.0, 1.0))
			for i3 in range(3):
				var ang3: float = PI * 0.5 + (float(i3) - 1.0) * spread3
				var d3 := Vector2(cos(ang3), sin(ang3))
				var r3: Dictionary = _ray_to_bounds(o3, d3, play_min, play_max)
				segs.append(_seg(o3, d3, float(r3["length"]), 11.0, i3 * 40, r3["impact"]))

		4:
			# Vulkan: Haz Magmático Barrido (derecha->izquierda o viceversa, con refugio en extremo)
			var o4: Vector2 = boss_pos + Vector2(0.0, 18.0)
			var left_x: float = play_min.x + 14.0
			var right_x: float = play_max.x - 14.0
			var start_x: float = right_x if sweep_dir < 0.0 else left_x
			var end_x: float = (play_min.x + REFUGE_MARGIN) if sweep_dir < 0.0 else (play_max.x - REFUGE_MARGIN)
			var cur_x: float = start_x if is_warning else lerpf(start_x, end_x, t)
			var target4 := Vector2(cur_x, play_max.y)
			var d4: Vector2 = (target4 - o4).normalized()
			var r4: Dictionary = _ray_to_bounds(o4, d4, play_min, play_max)
			segs.append(_seg(o4, d4, float(r4["length"]), 12.0, 44, target4))

		5:
			# Unit-09: Corredor de Juicio Móvil (2 súper láseres paralelos que respiran hacia adentro y afuera)
			var base_off: float = 54.0
			var osc: float = 0.0 if is_warning else sin(t * PI * (2.0 if is_phase2 else 1.5)) * 22.0
			var off5: float = clampf(base_off - osc, 28.0, 78.0)
			for s5: float in [-1.0, 1.0]:
				var o5 := Vector2(boss_pos.x + s5 * off5, boss_pos.y + 8.0)
				var r5: Dictionary = _ray_to_bounds(o5, Vector2.DOWN, play_min, play_max)
				segs.append(_seg(o5, Vector2.DOWN, float(r5["length"]), 13.0, 50 + int(s5 * 12.0), r5["impact"]))

		6:
			# Drakor: Cañón del Caos (gran rayo central pesado desde la proa)
			var o6: Vector2 = boss_pos + Vector2(0.0, 22.0)
			var hw6: float = 18.0 if is_phase2 else 15.5
			var r6: Dictionary = _ray_to_bounds(o6, Vector2.DOWN, play_min, play_max)
			segs.append(_seg(o6, Vector2.DOWN, float(r6["length"]), hw6, 66, r6["impact"]))

		7:
			# Taron: Alas de Fénix en Tijera (2 haces desde las alas que se cruzan en X)
			var start_a: float = deg_to_rad(44.0)
			var end_a: float = deg_to_rad(-24.0 if is_phase2 else -18.0)
			var cur_a: float = start_a if is_warning else lerpf(start_a, end_a, t)
			for s7: float in [-1.0, 1.0]:
				var o7: Vector2 = boss_pos + Vector2(s7 * 34.0, 16.0)
				var ang7: float = PI * 0.5 + s7 * cur_a
				var d7 := Vector2(cos(ang7), sin(ang7))
				var r7: Dictionary = _ray_to_bounds(o7, d7, play_min, play_max)
				segs.append(_seg(o7, d7, float(r7["length"]), 10.5, 70 + int(s7 * 13.0), r7["impact"]))

		8:
			# Vylan: Columna Corrosiva Ondulante (rayo ácido que oscila en onda senoidal)
			var o8: Vector2 = boss_pos + Vector2(0.0, 20.0)
			var amp8: float = deg_to_rad(26.0 if is_phase2 else 20.0)
			var wave_ang: float = 0.0 if is_warning else sin(t * TAU * (1.35 if is_phase2 else 1.0)) * amp8 * sweep_dir
			var d8 := Vector2(cos(PI * 0.5 + wave_ang), sin(PI * 0.5 + wave_ang))
			var r8: Dictionary = _ray_to_bounds(o8, d8, play_min, play_max)
			segs.append(_seg(o8, d8, float(r8["length"]), 12.0, 88, r8["impact"]))

		9:
			# Krysthal: Refracción Prismática (rayo dorado al nodo central + 4 haces cian giratorios)
			var o9: Vector2 = boss_pos + Vector2(0.0, 16.0)
			var node_y: float = minf(play_max.y - 190.0, boss_pos.y + 128.0)
			var prism_node := Vector2(boss_pos.x, node_y)
			var trunk_len: float = maxf(24.0, prism_node.y - o9.y)
			segs.append(_seg(o9, Vector2.DOWN, trunk_len, 10.0, 90, prism_node, false, false))
			var base_rot: float = deg_to_rad(45.0) + (0.0 if is_warning else t * deg_to_rad(55.0 if is_phase2 else 38.0) * sweep_dir)
			for k9 in range(4):
				var ang9: float = base_rot + float(k9) * (PI * 0.5)
				var d9 := Vector2(cos(ang9), sin(ang9))
				var r9: Dictionary = _ray_to_bounds(prism_node, d9, play_min, play_max)
				segs.append(_seg(prism_node, d9, float(r9["length"]), 9.0, 91 + k9 * 7, r9["impact"], true, true))

		_:
			# 10 — Zoltar: Rayo Mental Dirigido al objetivo fijado
			var o10: Vector2 = boss_pos + Vector2(0.0, 16.0)
			var d10: Vector2 = (target_pos - o10).normalized()
			if d10.length_squared() < 0.01:
				d10 = Vector2.DOWN
			var r10: Dictionary = _ray_to_bounds(o10, d10, play_min, play_max)
			segs.append(_seg(o10, d10, float(r10["length"]), 12.0, 100, r10["impact"]))

	return segs
