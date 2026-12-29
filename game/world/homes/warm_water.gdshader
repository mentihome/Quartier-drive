shader_type spatial;
uniform bool jets=false;
varying vec2 p;
void vertex(){
	p=VERTEX.xz;
	VERTEX.y+=.008*sin(p.x*7.+TIME*1.9)*cos(p.y*9.-TIME);
}
void fragment(){
	float rings=length(p);
	float foam=sin(17.*rings+TIME*2.5+sin(p.x*7.-TIME))*cos(p.y*11.+TIME);
	vec3 n=normalize(vec3(.07*cos(14.*p.x+TIME)+.04*foam,1.,.09*sin(p.y*11.-TIME)));
	NORMAL=normalize(mat3(VIEW_MATRIX)*n);
	vec3 sea=mix(vec3(.024,.24,.254),vec3(.13,.62,.59),smoothstep(.25,1.55,rings+.1*foam));
	ALBEDO=sea+.12*pow(clamp(1.-dot(NORMAL,VIEW),0.,1.),3.);
	if(jets){
		float bubbles=sin(p.x*36.+TIME*4.)*cos(p.y*35.-TIME*5.)+sin(foam*8.+TIME*2.);
		ALBEDO+=.48*smoothstep(.56,1.65,bubbles)*smoothstep(.1,.85,rings);
	}
	ROUGHNESS=.18;
	SPECULAR=.6;
}
