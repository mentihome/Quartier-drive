shader_type spatial;
render_mode cull_disabled;

void vertex(){
	float free_edge=clamp(-VERTEX.y,0.,1.);
	float phase=TIME*1.34+MODEL_MATRIX[3].x*.73+MODEL_MATRIX[3].z*.56;
	VERTEX.z+=free_edge*free_edge*(.31*sin(phase)+.18*sin(phase*1.66+VERTEX.x));
	VERTEX.x+=free_edge*.08*sin(phase+.6);
}
void fragment(){
	float hem=1.-smoothstep(.015,.044,UV.y);
	vec3 dye=COLOR.rgb*(1.-.35*hem);
	ALBEDO=OUTPUT_IS_SRGB?sqrt(dye):dye;
	BACKLIGHT=ALBEDO*.52;
	ROUGHNESS=.97;
	SPECULAR=.09;
}
