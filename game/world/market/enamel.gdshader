shader_type spatial;
render_mode cull_disabled;
uniform vec3 paint : source_color;
varying float height;
void vertex(){ height=VERTEX.y; }
void fragment(){
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	float side=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),4.);
	float sky=smoothstep(-.07,.28,ray.y);
	float fade=smoothstep(.21,1.17,height);
	ALBEDO=paint*mix(.46,.85,fade)*mix(.71,1.,sky);
	ROUGHNESS=.25;
	METALLIC=.28;
	SPECULAR=.42;
	CLEARCOAT=.54+.35*side;
	CLEARCOAT_ROUGHNESS=.22;
}
