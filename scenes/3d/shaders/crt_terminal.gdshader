shader_type spatial;

render_mode unshaded, cull_back, shadows_disabled;

uniform sampler2D terminal_texture : source_color, filter_nearest;
uniform vec3 phosphor_tint : source_color = vec3(0.72, 1.0, 0.78);
uniform float scanline_strength = 0.30;
uniform float flicker : hint_range(0.0, 1.0) = 0.0;
uniform float glitch : hint_range(0.0, 1.0) = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = UV;
	vec2 centered = uv - 0.5;
	uv = 0.5 + centered * (1.0 + dot(centered, centered) * 0.12);
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		ALBEDO = vec3(0.0);
		EMISSION = vec3(0.0);
	} else {
		float tear = floor(uv.y * 48.0);
		float tear_offset = (hash12(vec2(tear, floor(TIME * 18.0))) - 0.5) * 0.05 * glitch;
		uv.x += tear_offset + sin(uv.y * 180.0 + TIME * 4.0) * 0.0012;
		vec3 col = texture(terminal_texture, uv).rgb;
		col *= phosphor_tint;
		float scan = 1.0 - scanline_strength * (0.5 + 0.5 * sin(uv.y * 230.0));
		float band = smoothstep(0.94, 1.0, fract(uv.y * 5.0 - TIME * 0.09));
		float vignette = smoothstep(1.0, 0.42, distance(uv, vec2(0.5)));
		col *= scan * mix(0.55, 1.0, vignette);
		col += band * 0.02 * phosphor_tint;
		col *= 1.0 - flicker * 0.55;
		col += (hash12(uv * 512.0 + TIME) - 0.5) * 0.018;
		ALBEDO = col;
		EMISSION = col * 2.4;
	}
}
