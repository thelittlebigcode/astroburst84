// Luz que recorre la nave siguiendo los detalles luminosos del propio pixel art
shader_type canvas_item;

uniform vec2 origin;               // centro de la nave
uniform float u;                   // avance del ciclo (0..1)
uniform float charge;
uniform vec3 glow_color : source_color = vec3(1.0);

varying vec2 ship_pos;

void vertex() {
	ship_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy - origin;
}

void fragment() {
	float hi = max(COLOR.r, max(COLOR.g, COLOR.b));
	float lo = min(COLOR.r, min(COLOR.g, COLOR.b));
	// píxeles de energía: claros y saturados
	float energy = smoothstep(0.55, 0.85, hi) * smoothstep(0.3, 0.6, hi - lo);
	vec2 p = floor(ship_pos);
	// pulsos que viajan del núcleo hacia las puntas
	float d = length(p * vec2(1.0, 0.8));
	float pulse = pow(max(0.0, sin((d / 34.0 - u * 6.0) * TAU)), 6.0);
	// barrido diagonal que cruza todo el casco (2 veces por ciclo)
	float sweep_y = mix(-130.0, 130.0, fract(u * 2.0));
	float sweep = 1.0 - smoothstep(1.0, 6.0, abs(p.y + abs(p.x) * 0.35 - sweep_y));
	COLOR.rgb += glow_color * energy * pulse * (0.75 + charge * 0.6);
	COLOR.rgb += mix(glow_color, vec3(1.0), 0.5) * sweep * (0.18 + energy * 0.55);
}
