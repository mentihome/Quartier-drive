shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

void fragment() {
	vec2 radius = 2.0 * UV - 1.0;
	float falloff = max(0.0, 1.0 - dot(radius, radius));
	ALBEDO = vec3(0.018, 0.026, 0.021);
	ALPHA = COLOR.a * falloff * falloff;
}
