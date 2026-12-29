shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform int clean;
varying vec3 p;
varying float side;

void vertex(){
	p=VERTEX;
	side=abs(NORMAL.z);
	VERTEX.z+=.006;
}

void fragment(){
	// Project the band of splashes directly on the car's two lofts.
	if(side<.42 || abs(p.x)>=1.92 || p.z<.5) discard;
	float axle=p.x<0. ? -1.34 : 1.33;
	float radial=(p.x-axle)/.432;
	float arch=max(0.,1.-radial*radial);
	float low=.37+.421*sqrt(arch);
	float high=.89+.39*(1.-smoothstep(.25,1.11,p.x))*(1.-smoothstep(1.41,1.89,abs(p.x)));
	vec2 uv=vec2((p.x+1.92)/.48,(p.y-low)/(high-low)*2.);
	float speckle=texture(grit,p.xy*1.35).b;
	float patch=texture(grit,p.xy*vec2(.8,.4)).r;
	float droplets=fract(sin(dot(floor(p.xy*116.),vec2(97.71,11.56)))*1215.1);
	float gritline=texture(grit,p.xy*vec2(3.1,1.2)).b;
	// A broken wash boundary, with narrow vertical drips on exposed panels.
	vec2 ripple=vec2(sin(8.*p.y+3.*p.x)+.38*sin(28.*p.y),sin(9.*p.x)+.3*sin(37.*p.x));
	vec2 edge=uv+.48*(vec2(gritline,speckle)-.5)+ripple*vec2(.113,.148);
	float running=sin(p.x*66.+p.y*1.8);
	float coverage=clamp(edge.y*.5,0.,1.);
	float thin=smoothstep(.54,1.,coverage)*(.17+.06*running);
	if(edge.x<0. || edge.x>=8. || edge.y<0. || edge.y>=2.) discard;
	int cell=int(floor(edge.x))+8*int(floor(edge.y));
	if((clean & (1<<cell))!=0 || speckle+.45*gritline+.24*droplets<.48+.105*uv.y+thin) discard;
	vec3 earth=mix(vec3(.14,.095,.06),vec3(.62,.45,.27),clamp(.48+(patch-.5)*2.3+(speckle-.5)*1.8+.24*(droplets-.5),0.,1.));
	earth*=.83+.22*coverage+.18*sin(p.y*5.+p.x*2.);
	ALBEDO=OUTPUT_IS_SRGB ? earth : pow(earth,vec3(2.2));
	ROUGHNESS=.93;
}
