shader_type spatial;
uniform sampler2D bark : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D rough : repeat_enable,filter_linear_mipmap;
uniform sampler2D cavities : repeat_enable,filter_linear_mipmap;
uniform sampler2D moss : repeat_enable,filter_linear_mipmap;
varying vec3 local;
varying vec3 face;
void vertex(){
	local=VERTEX;
	face=NORMAL;
}
void fragment(){
	vec2 uv=UV*vec2(1.45,.47);
	float ao=texture(cavities,uv).r;
	vec3 oak=texture(bark,uv).rgb;
	vec2 plane=vec2(local.x+.54*local.z,local.y+.62*local.z);
	float patch=texture(moss,plane*.48).b;
	float fleck=texture(moss,plane*2.18).b;
	float damp=.22*max(face.y,0.)+.16*(1.-smoothstep(.2,2.3,local.y))+.09*face.z;
	float growth=smoothstep(.67,.86,patch+.37*fleck+damp-.14*ao);
	vec3 green=OUTPUT_IS_SRGB?vec3(.37,.42,.145):vec3(.112,.147,.019);
	ALBEDO=mix(oak,green*(.46+fleck)*(.58+.42*ao),growth*.85);
	NORMAL_MAP=texture(normal_tex,uv).rgb;
	NORMAL_MAP_DEPTH=mix(1.28,.85,growth);
	AO=ao;
	ROUGHNESS=mix(texture(rough,uv).r,.94,growth);
}
