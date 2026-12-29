shader_type spatial;
render_mode cull_disabled;

varying float light_access;
void vertex(){
	vec3 anchor=MODEL_MATRIX[3].xyz;
	float wave=sin(TIME*1.38+dot(anchor.xz,vec2(.74,1.23)));
	VERTEX.x+=.032*wave*max(0.,VERTEX.y+.21);
	light_access=clamp(.61+2.8*VERTEX.y+.11*sin(72.*VERTEX.z+anchor.x),.28,1.);
	NORMAL=normalize(NORMAL+vec3(0.,.64,0.));
}

void fragment(){
	float t=1.-UV.y;
	vec3 dye;
	if(UV.x<1.5){
		float x=abs(UV.x-.5);
		float vein=1.-smoothstep(.005,.049,x);
		float ribs=pow(.5+.5*cos((t-.53*x)*38.),9.);
		dye=mix(vec3(.034,.092,.023),vec3(.16,.26,.057),t)*(.9+.38*vein+.13*ribs);
	}else if(UV.x<3.5){
		float edge=smoothstep(.55,1.,t);
		dye=mix(COLOR.rgb,vec3(1.,.85,.76),.09+.27*edge);
		dye*=.69+.31*t;
	}else{
		dye=vec3(.95,.71,.35);
	}
	ALBEDO=dye*light_access;
	if(OUTPUT_IS_SRGB) ALBEDO=sqrt(ALBEDO);
	BACKLIGHT=ALBEDO*vec3(.59,.45,.35);
	ROUGHNESS=.78;
	SPECULAR=.16;
}
