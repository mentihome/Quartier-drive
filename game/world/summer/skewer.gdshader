shader_type spatial;
render_mode cull_disabled;

uniform float first = 0.0;
uniform float second = 0.0;
varying vec3 local;
varying float side;

void vertex() {
	local = VERTEX;
	side = NORMAL.y;
}

void fragment() {
	float heat = mix(first, second, smoothstep(-0.75, 0.75, side));
	vec3 tint = COLOR.rgb;
	float herbs = fract(sin(dot(floor(local * 310.0), vec3(13.61, 81.45, 27.96))) * 3278.5);
	float streak = smoothstep(0.77, 0.98, sin(local.z * 177.0 + local.x * 42.0));
	// Wooden handles extend outside the cooking zone.
	if (abs(local.z) < 0.275 && length(local.xy) > 0.012) {
		tint = mix(tint, vec3(0.72,0.24,0.027), 0.45 * min(1.0,heat));
		tint *= 1.0 - (0.7 * streak + 0.1) * smoothstep(0.45, 1.0, heat);
		tint *= 1.0 - 0.52 * smoothstep(1.12, 1.8, heat);
		tint *= 0.84 + 0.28 * herbs;
		if (herbs > 0.965) tint *= vec3(0.13,0.27,0.06);
	}
	ALBEDO = tint;
	ROUGHNESS = 0.44;
}
