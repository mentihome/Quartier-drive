shader_type spatial;
render_mode unshaded;

// A warm paper shade with folded ridges and repeating diamond hems.
// The broad identification bands are separate physical rings.
uniform bool secured = false;
varying float pole;

void vertex() {
	pole = VERTEX.y / 0.322;
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float ribs = pole * 16.0;
	float fold = 0.5 + 0.5 * cos(TAU * ribs);
	float filter_width = fwidth(ribs);
	float seams = (1.0 - smoothstep(0.05, 0.20, filter_width))
		* pow(0.5 + 0.5 * cos(UV.x * TAU * 12.0), 30.0);
	float fibre = sin(UV.y * 620.0 + sin(UV.x * 64.0)) * sin(UV.x * 490.0);
	float light = pow(facing, 0.54) * (1.0 - 0.63 * pole * pole);
	light *= 1.0 - (0.04 * fold + 0.125 * fold * fold * fold - 0.03 * fibre)
		* (1.0 - smoothstep(0.1, 0.58, filter_width)) - 0.09 * seams;
	vec3 edge = secured ? vec3(0.025, 0.27, 0.25) : vec3(0.61, 0.105, 0.037);
	vec3 core = secured ? vec3(0.65, 1.0, 0.72) : vec3(1.0, 0.975, 0.685);
	vec3 colour = mix(edge, core, light) + vec3(0.15, 0.024, 0.0) * (1.0 - facing);
	vec2 border = vec2(fract(16.0 * UV.x) - 0.5, (abs(pole) - 0.625) * 3.35);
	float diamond = abs(border.x) + abs(border.y);
	float line = abs(diamond - 0.32);
	float aa = max(0.012, fwidth(diamond));
	float trim = 1.0 - smoothstep(0.025, 0.025 + aa, line);
	colour *= 1.0 - 0.44 * trim * (1.0 - smoothstep(0.1, 0.5, filter_width));
	ALBEDO = OUTPUT_IS_SRGB ? colour : pow(colour, vec3(2.2));
}
