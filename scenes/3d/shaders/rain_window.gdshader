shader_type spatial;

render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 rain_color : source_color = vec4(0.38, 0.55, 0.78, 1.0);
uniform float speed = 0.7;
uniform float density = 80.0;
uniform float glow = 0.55;

float hash11(float value) {
	return fract(sin(value * 127.1) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	float column = floor(uv.x * density);
	float offset = hash11(column) * 37.0;
	float local_speed = 0.55 + hash11(column + 4.7) * 1.25;
	float streak = fract(uv.y * 1.7 + TIME * speed * local_speed + offset);
	float head = smoothstep(0.90, 0.995, streak);
	float tail = smoothstep(0.55, 0.90, streak) * 0.20;
	float width = 0.55 + hash11(column + 9.1) * 0.45;
	float warm = smoothstep(0.60, 0.90, uv.y) * 0.025;
	vec3 night = vec3(0.020, 0.035, 0.060) + vec3(0.015, 0.030, 0.035) * (1.0 - uv.y);
	vec3 drops = rain_color.rgb * (head + tail) * glow * width;
	ALBEDO = night + drops + rain_color.rgb * warm;
	EMISSION = drops * 1.6 + vec3(0.01, 0.02, 0.035);
	ALPHA = 0.82;
}
