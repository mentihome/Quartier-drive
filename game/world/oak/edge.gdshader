shader_type spatial;
render_mode cull_disabled;
uniform sampler2D silhouette : source_color, filter_linear_mipmap;
void fragment() {
	vec4 tree = texture(silhouette,UV);
	ALPHA = tree.a;
	ALPHA_SCISSOR_THRESHOLD = .34;
	ALBEDO = tree.rgb*COLOR.rgb*(OUTPUT_IS_SRGB?1.13:1.55);
	NORMAL = VIEW_MATRIX[1].xyz;
	ROUGHNESS = .92;
	SPECULAR = .06;
}
