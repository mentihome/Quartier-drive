shader_type spatial;
render_mode cull_disabled;
varying vec3 world;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 grid=vec2(world.z+world.y,world.z-world.y)*9.;
	vec2 d=abs(fract(grid)-.5);
	vec2 width=max(fwidth(grid),vec2(.001));
	vec2 strand=1.-smoothstep(vec2(.018),.018+width*.5,d);
	float coverage=max(strand.x,strand.y);
	ALPHA=coverage*(1.-smoothstep(.34,1.,max(width.x,width.y)));
	ALPHA_SCISSOR_THRESHOLD=.51;
	ALBEDO=vec3(.43,.47,.43);
	METALLIC=.42;
	ROUGHNESS=.63;
}
