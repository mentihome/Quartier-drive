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
	float cut=plate ? sin(radius*1370.)*(1.-smoothstep(.001,.005,fwidth(radius))) : 0.;
	vec3 finish=plate?vec3(.076,.067,.058):vec3(.11,.061,.037);
	ALBEDO=finish*(.58+oil*.7+cut*.06);
	ROUGHNESS=mix(.81,.48,oil);
	METALLIC=.43;
	SPECULAR=.27;
	EMISSION=vec3(.19,.034,.005)*(1.-smoothstep(.3,.39,radius))*smoothstep(.34,.46,pos.y);
}
