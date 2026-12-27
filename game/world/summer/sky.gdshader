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
	vec3 low = mix(vec3(.08,.105,.19),vec3(.86,.87,.82),day);
	low = mix(low,vec3(1.,.54,.26),evening*(.4+.6*facing));
	vec3 high = mix(vec3(.026,.042,.10),vec3(.19,.46,.74),day);
	vec3 col = mix(low,high,smoothstep(0.,.62,y));
	vec2 uv = ray.xz/(y+.09)*.07+vec2(TIME*.0006,0.);
	float cloud = texture(noise_map,uv).b*.72+texture(noise_map,uv*2.4).b*.28;
	float cover = smoothstep(.605-storm*.085,.707,cloud)*smoothstep(.01,.13,y);
	col = mix(col,mix(vec3(.12,.14,.23),vec3(1.,.96,.9),day),cover*.83);
	col += (pow(facing,16.)*.32+pow(facing,230.)*.56+smoothstep(.99978,.99992,facing))*vec3(1.,.7,.37)*day;
	COLOR = mix(col,col*.48+vec3(.19,.2,.22),storm);
}
