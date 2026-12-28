shader_type spatial;
render_mode cull_disabled;
// Coated display glass. Preserve the gelato at normal incidence.
void fragment(){
	float mu=clamp(abs(dot(NORMAL,VIEW)),0.,1.);
	float fresnel=.043+.957*pow(1.-mu,5.);
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	float sky=smoothstep(-.06,.38,ray.y);
	ALBEDO=mix(vec3(.045,.067,.063),vec3(.31,.48,.59),sky);
	ALPHA=.105+.61*fresnel+.11*sky;
	METALLIC=0.;
	SPECULAR=.52;
	ROUGHNESS=.105;
}
