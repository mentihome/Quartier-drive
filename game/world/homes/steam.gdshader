shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	float d=length(UV-.5);
	ALBEDO=vec3(.82,.89,1.);
	ALPHA=(1.-smoothstep(.015,.48,d))*COLOR.a;
}
