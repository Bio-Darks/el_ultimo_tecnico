shader_type spatial;

render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 target_color : source_color = vec4(1.0, 0.09, 0.03, 1.0);
uniform float pulse_speed = 3.4;
uniform float scan_density = 26.0;

void fragment() {
	float pulse = 0.55 + 0.45 * sin(TIME * pulse_speed);
	float scan = step(0.5, fract(UV.y * scan_density - TIME * 2.0));
	float border = smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x);
	border *= smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.92, UV.y);
	float glow = mix(0.35, 1.0, border);
	ALBEDO = target_color.rgb * (0.35 + 0.45 * pulse);
	EMISSION = target_color.rgb * (0.55 + 0.8 * pulse) * (0.4 + 0.6 * scan) * glow;
	ALPHA = target_color.a * (0.05 + 0.14 * scan) * pulse * mix(0.35, 1.0, border);
}
