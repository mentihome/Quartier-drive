shader_type spatial;
render_mode cull_disabled;

// Cold coated glass. Environment specular supplies the actual sky colour.
void fragment(){
	vec3 ray = mat3(INV_VIEW_MATRIX) * reflect(-VIEW,NORMAL);
	float horizon = smoothstep(-.04,.28,ray.y);
	float edge = pow(1.-abs(dot(VIEW,NORMAL)),3.);
	ALBEDO = mix(vec3(.023,.033,.041),vec3(.094,.155,.209),horizon);
	ROUGHNESS = .105;
	SPECULAR = .66;
	METALLIC = .28+.29*edge;
}
