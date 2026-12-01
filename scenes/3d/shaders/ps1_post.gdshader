shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform vec2 virtual_resolution = vec2(640.0, 360.0);
uniform float color_levels = 20.0;
uniform float dither_strength = 0.42;
uniform float scanline_strength = 0.08;
uniform float noise_strength = 0.020;
uniform float vignette_strength = 0.26;
uniform float aberration = 0.0011;
uniform float bloom_strength = 0.28;
uniform float grade_strength = 0.12;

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

	vec3 glow = vec3(0.0);
	glow += texture(screen_texture, uv + vec2(0.0026, 0.0018)).rgb;
	glow += texture(screen_texture, uv + vec2(-0.0026, 0.0018)).rgb;
	glow += texture(screen_texture, uv + vec2(0.0026, -0.0018)).rgb;
	glow += texture(screen_texture, uv - vec2(0.0026, 0.0018)).rgb;
	glow = max(glow * 0.25 - vec3(0.48), vec3(0.0));
	col += glow * bloom_strength;

	col = mix(col, col * vec3(0.96, 1.0, 0.97), grade_strength);
	col *= 0.98;

	float dither = hash12(floor(FRAGCOORD.xy));
	col += (dither - 0.5) * dither_strength / color_levels;
	col = floor(col * color_levels + 0.5) / color_levels;

	float scan = 0.5 + 0.5 * sin(FRAGCOORD.y * 3.14159265);
	col *= 1.0 - scanline_strength * scan;
	col += (hash12(FRAGCOORD.xy + vec2(TIME * 17.0, TIME * 31.0)) - 0.5) * noise_strength;

	float vig = smoothstep(0.94, 0.20, distance(SCREEN_UV, vec2(0.5)));
	col *= mix(1.0, vig, vignette_strength);
	COLOR = vec4(col, 1.0);
}
