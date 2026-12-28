shader_type spatial;
render_mode cull_disabled, shadows_disabled;

void fragment() {
	// Resolve the individual cords up close. Integrate the mesh into a
	// translucent veil once a pixel spans several knots.
	vec2 grid=UV*vec2(158.,29.);
	vec2 cell=abs(fract(grid+.5)-.5);
	vec2 width=max(fwidth(grid),vec2(.001));
	vec2 cord=1.-smoothstep(vec2(.015),vec2(.025)+width*.52,cell);
	float mesh=mix(max(cord.x,cord.y),.115,smoothstep(.12,.68,max(width.x,width.y)));
	float seam=1.-smoothstep(.0018,.003,abs(abs(UV.x-.5)-.032));
	ALBEDO=mix(vec3(.035,.046,.057),vec3(.93,.54,.089),seam);
	ALPHA=mix(mesh*.76,.94,seam);
	ROUGHNESS=.92;
}
