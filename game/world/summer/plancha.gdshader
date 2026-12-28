shader_type spatial;
render_mode cull_disabled;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool plate;
varying vec3 pos;
void vertex(){
	pos=VERTEX;
}

void fragment(){
	float radius=length(pos.xz);
	vec4 patina=texture(grain,pos.xz*2.6+pos.y);
	float oil=smoothstep(.32,.69,patina.b);
	// Keep the rolled edges smooth but the machined cooking surface flat.
	// The two fine lips and the vent rods share the plate material.
	float top=plate && abs(pos.y-.517)<.0002 ? smoothstep(.308,.321,radius)*(1.-smoothstep(.549,.558,radius)) : 0.;
	vec2 brush=patina.rg-.5;
	vec3 flat_face=mat3(VIEW_MATRIX)*normalize(vec3(.055*brush.x,1.,.055*brush.y));
	NORMAL=normalize(mix(NORMAL,flat_face,top));
	float cut=plate ? sin(radius*1370.)*(1.-smoothstep(.001,.005,fwidth(radius))) : 0.;
	vec3 finish=plate?vec3(.076,.067,.058):vec3(.11,.061,.037);
	float heat_mark=smoothstep(.31,.48,radius);
	ALBEDO=finish*(.63+oil*.7+cut*.06)*mix(1.,.68+.52*heat_mark,top);
	ROUGHNESS=mix(.86,.59,oil);
	METALLIC=.43;
	SPECULAR=.27;
	EMISSION=vec3(.19,.034,.005)*(1.-smoothstep(.3,.39,radius))*smoothstep(.34,.46,pos.y);
}
