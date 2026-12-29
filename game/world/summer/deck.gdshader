shader_type spatial;
uniform sampler2D fir : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 origin;
varying vec3 local;
varying vec2 grain;
varying float shade;
varying float board;

void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-origin;
	vec3 c=MODEL_MATRIX[3].xyz-origin;
	local=p;
	board=fract(sin(dot(c.xz,vec2(78.2,66.7)))*492.3);
	float strip=floor(board*7.99)+.5;
	bool upright=length(MODEL_MATRIX[1].xyz)>.46;
	float edge=upright ? (length(MODEL_MATRIX[0].xyz)>.15 ? VERTEX.x : VERTEX.z) : VERTEX.z;
	grain=vec2((strip+edge*.92)/8.,(upright?p.y:p.x)/2.56+board);
	shade=(.72+.33*board)*(.62+.38*max(NORMAL.y,0.));
}
void fragment(){
	vec4 data=texture(relief,grain);
	vec3 timber=texture(fir,grain).rgb;
	float ao=1.;
	if(abs(local.y-.628)<.012){
		vec2 p=local.xz;
		ao*=.41+.59*smoothstep(.0,.49,length(max(abs(p-vec2(0.,1.04))-vec2(.69,.36),vec2(0.))));
		ao*=.34+.66*smoothstep(.21,.53,min(distance(p,vec2(1.97,-1.37)),distance(p,vec2(-1.97,1.03))));
		ao*=.43+.57*smoothstep(.16,.35,distance(vec2(abs(p.x),p.y),vec2(.87,-.6)));
	}
	ALBEDO=timber*shade*ao*(OUTPUT_IS_SRGB?vec3(.93,1.,1.04):vec3(1.36,1.54,1.65));
	ROUGHNESS=clamp(data.a,.42,.88);
	NORMAL_MAP=vec3(data.y,1.-data.x,1.);
	NORMAL_MAP_DEPTH=.58;
	SPECULAR=.18;
}
