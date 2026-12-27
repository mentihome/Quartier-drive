shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform sampler2D weave : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D twill : hint_normal, repeat_enable, filter_linear_mipmap;
uniform bool detail = true;

void vertex() {
	// glTF COLOR_0 is linear. Compatibility shades in display space.
	if (OUTPUT_IS_SRGB) {
		vec3 c = max(COLOR.rgb, vec3(0.0));
		COLOR.rgb = mix(12.92 * c, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
	}
}

void fragment() {
	ALBEDO = COLOR.rgb * texture(weave, UV).rgb;
	ROUGHNESS = 0.78;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	if (detail) {
		NORMAL_MAP = texture(twill, UV).rgb;
	} else {
		NORMAL_MAP = vec3(0.5, 0.5, 1.0);
	}
}
