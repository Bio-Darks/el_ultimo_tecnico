shader_type spatial;

render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_texture : source_color, filter_nearest;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform vec4 emission_color : source_color = vec4(0.0);
uniform float emission_energy = 0.0;
uniform float snap_resolution = 180.0;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (clip.w > 0.0) {
		clip.xy = floor((clip.xy / clip.w) * snap_resolution + 0.5) / snap_resolution * clip.w;
	}
	POSITION = clip;
}

void fragment() {
	ALBEDO = texture(albedo_texture, UV * uv_scale).rgb * albedo_color.rgb;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.08;
	EMISSION = emission_color.rgb * emission_energy;
}
