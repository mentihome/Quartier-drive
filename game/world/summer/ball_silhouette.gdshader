shader_type spatial;
render_mode unshaded, depth_draw_never, depth_test_inverted, cull_back, fog_disabled;
// Pull the overlay slightly forward to exclude the ball's own surface.
void vertex() {
	vec4 eye = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	eye.xyz *= 0.9997;
	POSITION = PROJECTION_MATRIX * eye;
}
void fragment() {
	float rim = 1.0 - smoothstep(0.25,0.65,abs(dot(normalize(NORMAL), normalize(VIEW))));
	ALBEDO = vec3(1.,0.86,0.44);
	ALPHA = 0.24+0.68*rim;
}
