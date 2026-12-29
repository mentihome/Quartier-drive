shader_type spatial;
render_mode cull_disabled;
varying float light_access;

void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float gust=sin(p.x*.62+TIME*1.28)+.42*sin(p.z*1.5+TIME*2.7);
	// Blender's leaf tips export at V=0. Stems stay pinned to the twig.
	VERTEX.x+=.031*gust*(1.-UV.y);
	VERTEX.y+=.018*sin(TIME*3.1+p.z+VERTEX.x)*(1.-UV.y);
	// Lift the shaded side and retain warm translucent edges in backlight.
	NORMAL=normalize(NORMAL+vec3(0.,1.28,0.));
	light_access=.5+.25*sin(p.x*3.2+p.z)+.25*cos(1.9*p.y-3.*p.z);
}

void fragment(){
	float vein=1.-smoothstep(.0,.036,abs(UV.x-.5));
	float edge=smoothstep(.31,.49,abs(UV.x-.5));
	vec3 leaf=mix(vec3(.052,.106,.019),vec3(.234,.366,.064),light_access);
	ALBEDO=leaf*(1.+.48*vein+.21*edge)*(OUTPUT_IS_SRGB?1.65:1.);
	BACKLIGHT=leaf*vec3(1.42,1.17,.52);
	ROUGHNESS=.63;
	SPECULAR=.21;
}
