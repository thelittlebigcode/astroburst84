---
name: retro-boss-animation
description: Use this skill when designing, animating, or polishing final bosses in Godot 4: boss state machines (FSM), procedural Tween/sine animations, multi-part secondary motion, attack telegraphing, and phase transitions.
---

# Retro Boss Animation & Movement (Godot 4)

Guide for giving retro 2D bosses fluid, readable, and distinct animations using **procedural motion (`Tween` + math)** combined with **pixel-art keyframes** and **state-driven choreography** (strictly typed GDScript, `360x640` vertical viewport).

---

## 1. Boss Finite State Machine (FSM)

Structure every boss around explicit states so animations and hitboxes stay synchronized:

- `INTRO`: Dramatic entrance (drop-in, screen shake, title/roar) before enabling hurtboxes.
- `IDLE / PATROL`: Organic floating/breathing or pacing while waiting between patterns.
- `TELEGRAPH`: Clear visual + audio warning before an attack (squash, glow/flash, aim line, charge SFX). **Never** deal sudden un-telegraphed contact/projectile damage.
- `ATTACK`: Active execution (dash, barrage, slam) with distinct silhouette and trail/particles.
- `RECOVERY`: Brief vulnerable window after a heavy attack (panting/cooling down, slight squash).
- `PHASE_TRANSITION`: Invulnerable burst at HP thresholds (e.g., 50% HP) with hit-stop, palette/eye shift, and faster cadence.
- `DEFEAT`: Multi-step explosion sequence with hit-stop, slow-mo/shake, and final burst.

```gdscript
enum BossState {
	INTRO,
	IDLE,
	TELEGRAPH,
	ATTACK,
	RECOVERY,
	PHASE_TRANSITION,
	DEFEAT,
}
```

---

## 2. Procedural Animation (`Tween` + `sin()`)

Use `Tween` and trigonometric motion on a visual container node (`Visuals: Node2D`)—**never** scale or rotate the root `CollisionShape2D` directly unless intended.

### Organic Hover & Tilt
```gdscript
var _hover_time: float = 0.0
@export var hover_amplitude: float = 4.0
@export var hover_speed: float = 3.2
@export var max_tilt_rad: float = 0.12

func _update_procedural_motion(delta: float, velocity_x: float, max_speed: float) -> void:
	_hover_time += delta * hover_speed
	visuals.position.y = sin(_hover_time) * hover_amplitude
	var target_rot: float = clampf(velocity_x / maxf(max_speed, 1.0), -1.0, 1.0) * max_tilt_rad
	visuals.rotation = lerpf(visuals.rotation, target_rot, 10.0 * delta)
```

### Squash & Stretch with `Tween`
Use `Tween.TRANS_BACK` or `Tween.TRANS_ELASTIC` for snappy arcade feel:
```gdscript
func _play_squash_stretch(target_scale: Vector2, duration: float = 0.16) -> void:
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(visuals, "scale", target_scale, duration * 0.4)
	tween.tween_property(visuals, "scale", Vector2.ONE, duration * 0.6)
```

---

## 3. Telegraphing & Anticipation

Before any dash, slam, or laser:
1. **Pull back** opposite to the attack direction (`position` offset or `scale = Vector2(1.2, 0.8)`).
2. **Flash or tint** (`modulate` pulse or shader flash) for `0.25s–0.45s`.
3. **Trigger audio cue** via `SoundManager` + subtle `Haptics`.

---

## 4. Multi-Part Secondary Motion

For bosses with separate limbs, turrets, wings, or shields:
- Parent parts under `Visuals` so they inherit squash/hover, then add **local recoil** (e.g., turret kicks back `-4px` on fire and lerps back to `0`).
- Offset each part's sine phase (`_hover_time + 0.8`) so wings/drones feel alive rather than rigid.

---

## 5. Integration with Project Skills

- Pair with **`retro-game-juice`** for `HitStop`, `ScreenShake`, and `HitFlash` on phase changes and weak-point hits.
- Pair with **`retro-pixel-art-characters`** to keep sprite outlines, 2–4 frame attack/telegraph poses, and `Nearest` pixel alignment crisp.
