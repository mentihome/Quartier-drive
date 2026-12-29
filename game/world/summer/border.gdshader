shader_type spatial;
render_mode cull_disabled;
uniform bool wood;
uniform sampler2D boards:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D relief:repeat_enable,filter_linear_mipmap;
varying vec3 local;
varying vec3 face;
void vertex(){
	local=VERTEX;
	face=NORMAL;
	if(!wood){
		float gust=sin(TIME*1.6+MODEL_MATRIX[3].z*2.+VERTEX.x);
		VERTEX.x+=.075*VERTEX.y*gust;
		NORMAL=normalize(mix(NORMAL,vec3(0.,1.,0.),.56));
	}
}
void fragment(){
	vec3 dye=COLOR.rgb;
	if(wood){
		float axis=abs(face.x)>.7?local.z:local.x;
		vec2 q=vec2(local.y/.76,axis*.67+floor(local.y/.091)*.29);
		vec4 grain=texture(relief,q);
		ALBEDO=dye*texture(boards,q).rgb*(OUTPUT_IS_SRGB?1.46:3.);
		NORMAL_MAP=vec3(grain.y,1.-grain.x,1.);
		NORMAL_MAP_DEPTH=.4;
		ROUGHNESS=grain.a;
	}else{
		ALBEDO=dye;
		BACKLIGHT=dye*vec3(.52,.41,.29);
		ROUGHNESS=.8;
	}
	SPECULAR=.18;
}
