shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform vec2 virtual_resolution = vec2(640.0, 360.0);
uniform float color_levels = 16.0;
uniform float dither_strength = 0.55;
uniform float scanline_strength = 0.10;
uniform float noise_strength = 0.025;
uniform float vignette_strength = 0.38;
uniform float aberration = 0.0012;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = (floor(SCREEN_UV * virtual_resolution) + 0.5) / virtual_resolution;
	vec3 col;
	col.r = texture(screen_texture, uv + vec2(aberration, 0.0)).r;
	col.g = texture(screen_texture, uv).g;
	col.b = texture(screen_texture, uv - vec2(aberration, 0.0)).b;

	float dither = hash12(floor(FRAGCOORD.xy));
	col += (dither - 0.5) * dither_strength / color_levels;
	col = floor(col * color_levels + 0.5) / color_levels;

	float scan = 0.5 + 0.5 * sin(FRAGCOORD.y * 3.14159265);
	col *= 1.0 - scanline_strength * scan;
	col += (hash12(FRAGCOORD.xy + vec2(TIME * 17.0, TIME * 31.0)) - 0.5) * noise_strength;

	float vig = smoothstep(0.92, 0.22, distance(SCREEN_UV, vec2(0.5)));
	col *= mix(1.0, vig, vignette_strength);
	col *= 1.10;
	COLOR = vec4(col, 1.0);
}
