shader_type spatial;
render_mode cull_disabled;

// Fete.glb batches the ice trays and 48 wire spokes in CartSteel.
// The axle stays fixed. Only vertices in the two spoke discs rotate.
uniform vec2 turns;

void vertex() {
	vec2 centre = vec2(0.52, 0.414);
	vec2 radial = VERTEX.xy - centre;
	if (abs(VERTEX.z) > 0.42 && dot(radial, radial) < 0.125) {
		float a = VERTEX.z > 0.0 ? turns.x : turns.y;
		mat2 spin = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
		VERTEX.xy = centre + spin * radial;
		NORMAL.xy = spin * NORMAL.xy;
	}
}
void fragment() {
	ALBEDO = vec3(0.485, 0.456, 0.386);
	METALLIC = 0.68;
	ROUGHNESS = 0.63;
}
