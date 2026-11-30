shader_type canvas_item;

uniform float scanline_strength = 0.08;
uniform float noise_strength = 0.022;
uniform float vignette_strength = 0.30;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	float scan = 0.5 + 0.5 * sin(FRAGCOORD.y * 3.14159265);
	float noise = hash12(FRAGCOORD.xy + vec2(TIME * 13.0, TIME * 29.0));
	float vig = smoothstep(0.95, 0.25, distance(SCREEN_UV, vec2(0.5)));
	float alpha = scanline_strength * scan + noise_strength * noise + (1.0 - vig) * vignette_strength;
	COLOR = vec4(0.0, 0.0, 0.0, alpha);
}
