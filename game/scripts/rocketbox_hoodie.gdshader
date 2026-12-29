shader_type spatial;
render_mode diffuse_burley;

// Male Adult 20 atlas. The middle column holds the hoodie and hood.
// Sleeves occupy the two islands between the jeans and hands.
uniform sampler2D diffuse_map : source_color, filter_linear_mipmap;
uniform sampler2D bump_map : hint_normal, filter_linear_mipmap;
uniform sampler2D surface_map : hint_default_white, filter_linear_mipmap;
uniform vec4 team_tint : source_color = vec4(0.0);
uniform float strength = 0.7;

void fragment() {
	vec3 base = texture(diffuse_map, UV).rgb;
	float side = abs(UV.x - 0.5);
	bool hoodie = (side < 0.18 && UV.y < 0.77) ||
		(side < 0.114 && UV.y >= 0.77 && UV.y < 0.945) ||
		(side >= 0.18 && UV.y > 0.445 && UV.y < 0.702);
	float folds = clamp(dot(base, vec3(0.26, 0.65, 0.09)) * (OUTPUT_IS_SRGB ? 4.0 : 17.0), 0.2, 1.4);
	ALBEDO = mix(base, team_tint.rgb * folds, hoodie ? team_tint.a : 0.0);
	NORMAL_MAP = texture(bump_map, UV).rgb;
	NORMAL_MAP_DEPTH = strength;
	ROUGHNESS = texture(surface_map, UV).g;
}
