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
	// Preserve the scanned veins when tinting the copper-leaved tree.
	if(COLOR.r > 1.65*COLOR.g){
		leaf.rgb = vec3(dot(leaf.rgb,vec3(.3,.6,.1))) * vec3(.91,.49,.74);
	}
	ALBEDO = leaf.rgb * COLOR.rgb * light_access;
	ROUGHNESS = .78;
	SPECULAR = .18;
	BACKLIGHT = ALBEDO*vec3(.69,.66,.28);
}
