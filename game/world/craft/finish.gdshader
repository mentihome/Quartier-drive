shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D relief : repeat_enable,filter_linear_mipmap;
varying vec3 local;
varying float band;
void vertex(){
	local=VERTEX;
	band=floor(UV.x*.5);
	if(band==2.){
		vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
		VERTEX.x+=.009*sin(TIME*1.48+p.z*2.+p.x)*smoothstep(.0,.45,VERTEX.y);
		NORMAL=normalize(NORMAL+vec3(0.,.52,0.));
	}
}
void fragment(){
	vec3 base=COLOR.rgb;
	float u=UV.x-band*2.;
	ROUGHNESS=.74;
	SPECULAR=.22;
	if(band<.5){
		vec2 q=vec2(local.x+.38*local.z,local.y)*vec2(1.24,.48);
		vec4 fibre=texture(relief,q);
		base*=.66+texture(grain,q).r*.72;
		ROUGHNESS=clamp(fibre.a,.48,.9);
		NORMAL_MAP=vec3(fibre.xy,1.);
		NORMAL_MAP_DEPTH=.38;
	}else if(band<1.5){
		METALLIC=.64;
		ROUGHNESS=.31+.09*sin(local.x*210.);
		SPECULAR=.46;
	}else if(band<2.5){
		base*=.62+.38*(1.-UV.y)+.11*(1.-smoothstep(.01,.06,abs(u-.5)));
		BACKLIGHT=base*vec3(.65,.48,.31);
	}else if(band<3.5){
		vec2 uv=UV*vec2(775.,400.);
		float aa=1.-smoothstep(.13,.55,length(fwidth(uv)));
		base*=.74+.10*aa*sin(uv.x*6.28)*sin(uv.y*6.28);
		base*=.93+.07*sin(56.*u+sin(30.*UV.y));
		ROUGHNESS=.9;
		RIM=.11;
		RIM_TINT=.8;
	}else{
		vec2 lattice=vec2(u+UV.y*.42,u-UV.y*.42)*18.;
		float edge=min(abs(fract(lattice.x)-.5),abs(fract(lattice.y)-.5));
		base*=.50+.41*smoothstep(.0,.15,edge);
	}
	ALBEDO=OUTPUT_IS_SRGB?sqrt(base):base;
}
