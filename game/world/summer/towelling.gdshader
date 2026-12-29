shader_type spatial;
render_mode cull_disabled;

uniform vec4 dye : source_color;
uniform float dry : hint_range(0.0,1.0);
uniform float offset;

void vertex(){
	float loose=clamp(.5-VERTEX.y/.66,0.,1.);
	float flutter=sin(2.7*TIME+4.1*VERTEX.x+offset+loose);
	float fold=sin(32.*VERTEX.x+offset+.6*loose);
	float bellows=.027*fold+.018*cos(48.*VERTEX.x+loose+offset);
	VERTEX.z+=loose*(bellows+(.045+.065*dry)*flutter);
	VERTEX.y+=loose*loose*(.015*fold+.013*flutter);
	NORMAL=normalize(vec3(-.8*loose*cos(32.*VERTEX.x+offset+.6*loose),flutter*.14,1.));
}
void fragment(){
	vec2 hem=min(UV,1.-UV);
	float band=1.-smoothstep(.01,.017,abs(hem.y-.065));
	band+=1.-smoothstep(.003,.007,abs(hem.y-.093));
	float woven=sin(UV.x*435.)*sin(UV.y*480.)*.023;
	float edge=smoothstep(.002,.012,min(hem.x,hem.y));
	ALBEDO=mix(dye.rgb,vec3(.96,.91,.81),.78*band)*(.81+.19*edge+woven)*mix(.64,1.,dry);
	ROUGHNESS=.56+.37*dry;
	if(!FRONT_FACING) NORMAL=-NORMAL;
}
