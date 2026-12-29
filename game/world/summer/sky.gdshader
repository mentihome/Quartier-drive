shader_type sky;
uniform bool linear_output = false;
uniform vec3 sun_dir;
uniform float day;
uniform float storm;
uniform float evening;

float hash21(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031,.103,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float vapor(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),
		mix(hash21(i+vec2(0.,1.)),hash21(i+vec2(1.)),f.x),f.y);
}
void sky(){
	vec3 ray = EYEDIR;
	float facing = max(0.,dot(ray,sun_dir));
	float y = max(.001,ray.y);
	vec3 low = mix(vec3(.08,.105,.19),vec3(.56,.72,.89),day);
	low = mix(low,vec3(1.,.55,.25),evening*(.4+.6*facing));
	vec3 high = mix(vec3(.026,.042,.10),mix(vec3(.13,.32,.59),vec3(.125,.18,.39),evening),day);
	vec3 col = mix(low,high,smoothstep(.012,.375,y));
	// Keep a luminous apricot horizon under a cooler bank of high cloud.
	float haze=evening*day*(1.-storm)*(.25+.75*facing);
	col=mix(col,vec3(1.,.685,.486),haze*.57*(1.-smoothstep(.03,.20,y)));
	col+=vec3(.16,.042,.07)*haze*smoothstep(.08,.18,y)*(1.-smoothstep(.18,.41,y));
	vec2 uv = ray.xz/(y+.09)*.055+vec2(TIME*.0006,0.);
	vec2 q=uv*vec2(15.,42.);
	float cloud=.5*vapor(q)+.26*vapor(q*2.17)+.14*vapor(q*4.57)+.07*vapor(q*9.3)+.03*vapor(q*18.);
	float cover = smoothstep(.38-storm*.22,.625,cloud)*smoothstep(.008,.115,y);
	vec3 dusk = mix(vec3(1.,.69,.51),vec3(.33,.33,.51),smoothstep(.48,.645,cloud));
	col = mix(col,mix(vec3(.12,.14,.23),mix(vec3(.94,.94,.98),dusk,evening),day),cover*.88);
	col+=vec3(.23,.095,.04)*haze*pow(facing,70.)*(1.-cover*.58);
	col += (pow(facing,16.)*.09+pow(facing,230.)*.39+smoothstep(.99978,.99992,facing))*vec3(1.,.7,.37)*day;
	vec3 sky_color = mix(col,col*.48+vec3(.19,.2,.22),storm);
	// The linear renderers need linear radiance, including the sun core.
	COLOR = !linear_output ? sky_color : pow(max(sky_color,vec3(0.)),vec3(2.2));
}
