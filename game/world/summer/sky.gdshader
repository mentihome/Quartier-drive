shader_type sky;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform vec3 sun_dir;
uniform float day;
uniform float storm;
uniform float evening;

void sky(){
	vec3 ray = EYEDIR;
	float facing = max(0.,dot(ray,sun_dir));
	float y = max(.001,ray.y);
	vec3 low = mix(vec3(.08,.105,.19),vec3(.67,.79,.88),day);
	low = mix(low,vec3(1.,.42,.16),evening*(.4+.6*facing));
	vec3 high = mix(vec3(.026,.042,.10),vec3(.17,.39,.68),day);
	vec3 col = mix(low,high,smoothstep(0.,.46,y));
	vec2 uv = ray.xz/(y+.09)*.07+vec2(TIME*.0006,0.);
	float cloud = texture(noise_map,uv, 3.).b*.72+texture(noise_map,uv*1.85, 3.).b*.28;
	float cover = smoothstep(.605-storm*.085,.707,cloud)*smoothstep(.01,.13,y);
	col = mix(col,mix(vec3(.12,.14,.23),vec3(1.,.96,.9),day),cover*.83);
	col += (pow(facing,16.)*.18+pow(facing,230.)*.33+smoothstep(.99978,.99992,facing))*vec3(1.,.7,.37)*day;
	COLOR = mix(col,col*.48+vec3(.19,.2,.22),storm);
}
