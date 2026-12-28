shader_type spatial;
render_mode cull_disabled;

uniform bool terrace=false;
uniform float glow = 0.;
varying vec3 world_position;
void vertex(){
	world_position = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment(){
	// A second layer set behind the glass, displaced with the viewing angle.
	vec3 eye = mat3(INV_VIEW_MATRIX)*VIEW;
	vec3 n = mat3(INV_VIEW_MATRIX)*NORMAL;
	vec3 across = normalize(cross(vec3(0.,1.,0.), n) + vec3(.0001,0.,0.));
	float incidence = abs(dot(NORMAL,VIEW));
	vec2 inside = UV - .065*vec2(dot(eye,across),-eye.y)/max(.26,incidence);
	float folds = .68 + .21*sin(inside.x*87.)+.08*cos(inside.x*135.);
	float cloth = smoothstep(.21,.43,abs(inside.x-.5));
	float room = fract(sin(dot(floor(world_position.yz*vec2(.31,.06)),vec2(4.1,1.7)))*317.);
	float lamp = glow*mix(.16,1.,smoothstep(.23,.61,room));
	vec3 sky_ray = mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	float tree_line = .12+.05*sin(26.*sky_ray.x)+.025*sin(83.*sky_ray.z);
	float horizon = smoothstep(tree_line-.025,tree_line+.08,sky_ray.y);
	vec3 sky = mix(vec3(.084,.129,.143),vec3(.38,.53,.63),horizon);
	float fresnel = .15+.62*pow(1.-incidence,3.);
	ALBEDO = mix(vec3(.041,.05,.062),vec3(.32,.29,.23)*folds,cloth);
	if(terrace){
		// Recessed linen behind the frame. Each floor admits different amounts of light.
		float curtain=smoothstep(.24+.14*room,.31+.14*room,abs(inside.x-.5));
		float shade=mix(.43,1.,smoothstep(.0,.16,inside.y));
		float sill=smoothstep(.0,.12,min(inside.x,1.-inside.x));
		float louvre=.05*sin(inside.y*97.+room);
		ALBEDO=mix(vec3(.035,.049,.054)+louvre*.19,vec3(.53,.39,.24)*folds,curtain)*shade;
		lamp+=.31*shade*sill*(.52+.48*room);
		cloth=curtain;
		fresnel*=.86;
	}
	// In the linear renderer the environment already supplies sky reflections.
	// Avoid adding the compatibility sky twice, and keep the cloth behind glass.
	if(terrace && !OUTPUT_IS_SRGB){
		sky*=.16;
		lamp*=.52;
		ALBEDO*=vec3(.48,.44,.39);
	}
	ROUGHNESS = .17;
	METALLIC = terrace && !OUTPUT_IS_SRGB ? 0. : .35;
	EMISSION = sky*(.42+fresnel)*(1.-glow*.88) + vec3(1.,.56,.23)*lamp*(.4+.64*cloth*folds);
}
