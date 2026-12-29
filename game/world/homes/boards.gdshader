shader_type spatial;
render_mode cull_disabled;
uniform sampler2D wood : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D relief : repeat_enable,filter_linear_mipmap_anisotropic;
uniform bool garage=false;
varying vec3 local;
varying vec3 local_normal;
void vertex(){
	local=garage?(MODEL_MATRIX*vec4(VERTEX,1.)).xyz:VERTEX;
	local_normal=NORMAL;
}
void fragment(){
	bool end=abs(local_normal.x)>abs(local_normal.z);
	vec2 uv=vec2(end?local.z:local.x,-local.y)/vec2(1.28,2.56);
	if(abs(local_normal.y)>.66) uv=local.xz/vec2(1.28,2.56);
	vec4 grain=texture(relief,uv);
	vec3 lumber=texture(wood,uv).rgb;
	float base=smoothstep(.12,.75,local.y);
	ALBEDO=lumber*mix(.38,.68,base);
	vec3 across=end?vec3(0.,0.,1.):vec3(1.,0.,0.);
	vec3 bump=across*(grain.x*2.-1.)+vec3(0.,grain.y*2.-1.,0.);
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX*MODEL_MATRIX)*bump*.82);
	if(garage){
		float age=.52+.17*sin(local.z*3.2)+.15*(1.-base);
		vec3 silver=vec3(dot(lumber,vec3(.38,.45,.17)))*vec3(.93,.98,1.);
		ALBEDO=mix(lumber,silver,age)*(.57+.48*COLOR.rgb)*mix(.53,1.,base);
	}
	ROUGHNESS=grain.a;
	SPECULAR=.17;
}
