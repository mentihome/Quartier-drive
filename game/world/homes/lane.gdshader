shader_type spatial;
render_mode cull_disabled;

uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D contacts : hint_default_black, repeat_disable, filter_linear_mipmap;
uniform vec4 contact_transform;
uniform float wet;
varying vec3 p;
varying float across;

void vertex(){
	p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	across = VERTEX.x;
}

void fragment(){
	// Keep the chips in world space across every segment. Only the narrow
	// band of washed gravel follows the original edges of the lane.
	vec4 chips = texture(aggregate,p.xz*.56);
	vec4 patches = texture(aggregate,p.xz*.041);
	float wear = smoothstep(.42,.66,patches.b);
	float verge = smoothstep(.39,.504,abs(across)+.08*(patches.b-.54));
	vec3 binder = mix(vec3(.108,.108,.113),vec3(.165,.157,.142),wear);
	// Smooth tyre tracks leave the centre and shoulders more granular.
	float tracks = 1.-smoothstep(.04,.135,abs(abs(across)-.27+.024*(patches.r-.5)));
	binder *= (1.-.16*tracks)*(.89+.19*patches.b);
	chips.a *= 1.-.14*tracks;
	float dust=smoothstep(.31,.53,abs(across)+.14*(chips.b-.5));
	binder=mix(binder,vec3(.22,.195,.164),dust*.46);
	vec3 gravel = mix(binder,vec3(.265,.231,.183),verge);
	vec2 uv = (p.xz-contact_transform.xy)*contact_transform.zw;
	float shade = 1.-.49*texture(contacts,uv).r;
	float rain = wet*(.45+.55*wear);
	vec3 base = gravel*(.42+.84*chips.b)*shade*(1.-.49*rain);
	ALBEDO = OUTPUT_IS_SRGB ? sqrt(base) : base;
	ROUGHNESS = mix(chips.a,.09,rain);
	SPECULAR = .19+.36*rain;
	vec2 delta = (chips.rg-.5)*.85+(patches.rg-.5)*.19;
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*vec3(delta.x,0.,delta.y)*(1.-rain));
}
