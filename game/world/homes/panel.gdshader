shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 p;
varying vec3 face;

void vertex(){
	p = VERTEX;
	face = NORMAL;
}
void fragment(){
	bool side = abs(face.x)>abs(face.z);
	vec2 uv = vec2(side?p.z:p.x,p.y);
	vec4 dust = texture(grain,uv*.46);
	float streak = texture(grain,uv*vec2(1.8,.17)).b;
	float cell = (uv.x+.09)*(side?1.058:.8765);
	float seam = floor(cell);
	float pixel = max(fwidth(cell),.002);
	float joint = (1.-smoothstep(.001,.006+.56*pixel,abs(fract(cell+.5)-.5)))*min(1.,.014/pixel);
	float shade = .984+.024*cos(seam*2.7)+.055*(streak-.5)+.12*(dust.b-.5);
	float edge = smoothstep(3.25,3.38,p.y)*(1.-smoothstep(5.94,6.14,p.y));
	vec3 coat = side?vec3(.36,.39,.46):vec3(.306,.342,.415);
	ALBEDO = (OUTPUT_IS_SRGB?coat:pow(coat,vec3(2.2)))*shade*mix(.67,1.,edge)*(1.-.24*joint);
	ROUGHNESS = .64+.15*dust.a;
	METALLIC = .08;
	SPECULAR = .28;
}
