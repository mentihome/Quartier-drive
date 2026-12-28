shader_type spatial;
render_mode cull_disabled;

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
	ROUGHNESS = .17;
	METALLIC = .35;
	EMISSION = sky*(.42+fresnel)*(1.-glow*.88) + vec3(1.,.56,.23)*lamp*(.4+.64*cloth*folds);
}
