shader_type spatial;
render_mode cull_disabled;
uniform sampler2D leaves : source_color, filter_linear_mipmap_anisotropic;
varying float light_access;

void vertex(){
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float exposure = smoothstep(2.4,9.,VERTEX.y);
	float gust = sin(p.x*.62 + TIME*1.28) + .42*sin(p.z*1.5 + TIME*2.7);
	VERTEX.x += gust * (.018 + .038*exposure);
	VERTEX.y += .016*sin(TIME*3.1+p.z+VERTEX.x)*UV.y;
	light_access = .60 + .36*exposure + .14*sin(p.x*3.2+p.z);
	NORMAL = normalize(vec3(VERTEX.x,.9+VERTEX.y*.52,VERTEX.z));
}
void fragment(){
	vec4 leaf = texture(leaves,UV);
	ALPHA = leaf.a;
	ALPHA_SCISSOR_THRESHOLD = .32;
	ALBEDO = leaf.rgb * COLOR.rgb * light_access;
	ROUGHNESS = .78;
	SPECULAR = .18;
	BACKLIGHT = ALBEDO*vec3(.69,.66,.28);
}
