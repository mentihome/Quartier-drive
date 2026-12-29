shader_type spatial;
uniform sampler2D fir : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 origin;
uniform float dusk;
varying vec2 step_face;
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
	// Only the three risers use the 2 m wide profile. The .60 m top
	// step must keep the same horizontal grain as the lower two.
	bool step_board=abs(length(MODEL_MATRIX[0].xyz)-2.)<.001;
	bool upright=!step_board && length(MODEL_MATRIX[1].xyz)>.46;
	step_face=vec2(step_board ? -NORMAL.z : 0.,c.y*2.-p.y);
	float edge=upright ? (length(MODEL_MATRIX[0].xyz)>.15 ? VERTEX.x : VERTEX.z) : VERTEX.z;
	if(step_board && abs(NORMAL.z)>.9) edge=clamp(.5-step_face.y*5.,-.5,.5);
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
	// Polished fibres on exposed treads, darker and rougher in the seams.
	float wear=smoothstep(.25,.64,timber.r)*max((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y,0.);
	float seam=smoothstep(.37,.46,abs(fract(grain.x*8.)-.5));
	ALBEDO*=1.-.29*seam+.08*wear;
	ROUGHNESS=clamp(data.a+.09*seam-.07*wear,.42,.9);
	NORMAL_MAP=vec3(data.y,1.-data.x,1.);
	NORMAL_MAP_DEPTH=.58;
	SPECULAR=.18;
	// Recessed strip behind a narrow lip, with warm spill down the riser.
	if(step_face.x>.9){
		float along=abs(local.x);
		float fall=step_face.y;
		float d=abs(fall-.041);
		float end=1.-smoothstep(.906,.93,along);
		float inset=end*(1.-smoothstep(.012,.018,d));
		ALBEDO*=1.-.76*inset;
		float diffuser=1.-smoothstep(.005,.012,d);
		float pool=exp(-max(0.,fall-.041)*24.)*smoothstep(.026,.049,fall);
		EMISSION=dusk*end*(vec3(2.55,1.31,.39)*diffuser+vec3(.42,.13,.028)*pool);
	}
}
