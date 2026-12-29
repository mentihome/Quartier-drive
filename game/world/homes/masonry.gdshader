shader_type spatial;
render_mode cull_disabled;

uniform sampler2D quartz : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 local;
varying vec3 face;
void vertex(){
	local=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=NORMAL;
}
void fragment(){
	bool end=abs(face.x)>abs(face.z);
	vec2 p=vec2(end?local.z:local.x,local.y);
	vec2 grid=p/vec2(.64,.265);
	grid.x+=mod(floor(grid.y),2.)*.5;
	vec2 delta=fract(grid)-.5;
	vec2 edge=(.5-abs(delta))*vec2(.64,.265);
	float distance_m=min(edge.x,edge.y);
	float aa=max(.0001,max(fwidth(p.x),fwidth(p.y)));
	float near=1.-smoothstep(.018,.062,aa);
	float mortar=(1.-smoothstep(.004-aa*.5,.009+aa*.5,distance_m))*near;
	vec2 tile=floor(grid);
	float seed=fract(sin(dot(tile,vec2(5.73,91.21)))*437.87);
	vec2 uv=p*.71;
	vec4 stone=texture(quartz,uv);
	vec4 detail=texture(relief,uv);
	vec3 limestone=mix(OUTPUT_IS_SRGB?vec3(.67,.64,.59):vec3(.41,.37,.31),stone.rgb,.48);
	ALBEDO=mix(limestone*(.87+.22*seed),vec3(OUTPUT_IS_SRGB?.34:.09),mortar);
	ALBEDO*=mix(vec3(.43,.48,.38),vec3(.22,.32,.11),smoothstep(.32,.68,stone.g));
	ROUGHNESS=mix(max(.62,detail.a),.93,mortar);
	vec2 bevel=edge.x<edge.y?vec2(sign(delta.x),0.):vec2(0.,sign(delta.y));
	vec2 bump=(detail.xy-.5)*.47+bevel*near*(1.-smoothstep(.006,.016,distance_m))*.33;
	vec3 slope=end?vec3(0.,bump.y,bump.x):vec3(bump,0.);
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX*MODEL_MATRIX)*slope);
}
