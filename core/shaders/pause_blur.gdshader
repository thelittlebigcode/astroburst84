shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float blur_radius : hint_range(0.0, 8.0) = 3.2;
uniform vec4 tint_color : source_color = vec4(0.1686, 0.0980, 0.2392, 0.68);

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * blur_radius;
	vec3 col = texture(screen_texture, SCREEN_UV).rgb * 0.20;
	col += texture(screen_texture, SCREEN_UV + vec2(px.x, 0.0)).rgb * 0.12;
	col += texture(screen_texture, SCREEN_UV - vec2(px.x, 0.0)).rgb * 0.12;
	col += texture(screen_texture, SCREEN_UV + vec2(0.0, px.y)).rgb * 0.12;
	col += texture(screen_texture, SCREEN_UV - vec2(0.0, px.y)).rgb * 0.12;
	col += texture(screen_texture, SCREEN_UV + vec2(px.x, px.y)).rgb * 0.08;
	col += texture(screen_texture, SCREEN_UV + vec2(-px.x, px.y)).rgb * 0.08;
	col += texture(screen_texture, SCREEN_UV + vec2(px.x, -px.y)).rgb * 0.08;
	col += texture(screen_texture, SCREEN_UV + vec2(-px.x, -px.y)).rgb * 0.08;
	COLOR = vec4(mix(col, tint_color.rgb, tint_color.a), 1.0);
}
