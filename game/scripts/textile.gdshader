shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform sampler2D weave : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D twill : hint_normal, repeat_enable, filter_linear_mipmap;
uniform bool detail = true;
uniform vec4 team_tint : source_color = vec4(0.0);

varying float surface_id;

void vertex() {
	surface_id = UV.x < -3.0 ? floor(-UV.x + 0.5) : 0.0;
	// glTF COLOR_0 is linear. Compatibility shades in display space.
	if (OUTPUT_IS_SRGB) {
		vec3 c = max(COLOR.rgb, vec3(0.0));
		COLOR.rgb = mix(12.92 * c, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
	}
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	ALBEDO = COLOR.rgb;
	SPECULAR = 0.25;
	ROUGHNESS = 0.72;
	NORMAL_MAP = vec3(0.5, 0.5, 1.0);
	if (surface_id < 1.0) {
		// Preserve legacy GLBs with the original flat patch at U=0.02.
		ALBEDO = mix(ALBEDO, team_tint.rgb, team_tint.a);
		ALBEDO *= texture(weave, UV).rgb;
		ROUGHNESS = 0.84;
		if (detail) {
			NORMAL_MAP = texture(twill, UV).rgb;
			NORMAL_MAP_DEPTH = 0.36;
		}
	} else if (surface_id < 6.0) {
		ALBEDO *= vec3(0.91, 0.93, 0.96);
		// Sample in rest-space UVs so shading detail follows the pose.
		if (detail) {
			float grain = texture(weave, UV * 13.0).r;
			ALBEDO *= 1.0 + 0.34 * (grain - 0.91);
			ROUGHNESS = clamp(0.59 + (grain - 0.91) * 1.25, 0.5, 0.72);
		} else {
			ROUGHNESS = 0.59;
		}
		SPECULAR = 0.31;
	} else if (surface_id < 9.0) {
		ROUGHNESS = 0.48;
		SPECULAR = 0.34;
	} else if (surface_id < 11.0) {
		ROUGHNESS = 0.32;
		SPECULAR = 0.48;
	} else {
		ROUGHNESS = 0.59;
	}
}

void light() {
	// Broaden the terminator on skin, keeping the warm tint out of the eyes.
	float ndl = dot(NORMAL, LIGHT);
	float skin = float(surface_id > 3.0 && surface_id < 6.0);
	vec3 width = mix(vec3(0.04), vec3(0.29, 0.21, 0.17), skin);
	vec3 irradiance = max(vec3(0.0), (ndl + width) / (1.0 + width));
	vec3 radiance = LIGHT_COLOR * ATTENUATION / PI;
	DIFFUSE_LIGHT += irradiance * radiance * mix(0.84, 0.65, skin);
	if (detail && ndl > 0.0) {
		float gloss = 1.0 - ROUGHNESS;
		float power = mix(12.0, 170.0, gloss * gloss);
		float highlight = pow(max(dot(NORMAL, normalize(VIEW + LIGHT)), 0.0), power);
		SPECULAR_LIGHT += radiance * ndl * highlight * gloss * gloss * 0.30;
	}
}
