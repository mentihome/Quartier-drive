shader_type spatial;
render_mode cull_disabled;
uniform sampler2D pores : repeat_enable;
varying vec3 p;
void vertex(){ p=VERTEX; }
void fragment(){
	vec3 noise=texture(pores,UV*vec2(2.,1.)).rgb;
	float blush=smoothstep(.022,.057,p.y+.002*sin(UV.x*32.)+.014*(noise.g-.5));
	vec3 skin=mix(COLOR.rgb,vec3(.86,.46,.046),blush);
	ALBEDO=skin*(.72+.36*noise.r)+.086*smoothstep(.72,.84,noise.b);
	ROUGHNESS=.36+.15*noise.g;
	SPECULAR=.28;
}
