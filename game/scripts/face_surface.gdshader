shader_type spatial;
render_mode cull_disabled;

uniform sampler2D pigment : source_color, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, filter_linear_mipmap;
uniform sampler2D finish_map : hint_default_white, filter_linear_mipmap;
uniform float strength = 0.28;
varying float eye;
varying float focus;
varying float cornea;

void vertex() {
	// Both eyeballs use this isolated patch of the Rocketbox head atlas.
	eye = float(UV.x >= .202 && UV.x <= .324 && UV.y > .87);
	if (OUTPUT_IS_SRGB) {
		vec3 c = max(COLOR.rgb, vec3(0.0));
		COLOR.rgb = mix(12.92*c,1.055*pow(c,vec3(1./2.4))-.055,step(vec3(.0031308),c));
	}
}

void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec3 skin = texture(pigment, UV).rgb * COLOR.rgb;
	// Keep the limbal ring dark. Lift the whites under the brow, and
	// preserve the painted occlusion towards the corners of each lid.
	vec2 iris = UV - vec2(.2636,.935);
	float radius = length(iris);
	float sclera = smoothstep(.014,.022,radius);
	// Shade the outer sphere at the corners of the socket. Keep the
	// specular response independent so that the catchlight can travel.
	float corner = smoothstep(.016,.037,abs(iris.x));
	float tint = 1. - .19 * corner - .12 * sclera;
	// Shade a shallow iris under the convex cornea. The limbal ring and
	// lower crescent follow the atlas when the paired eyes track a speaker.
	float rim = smoothstep(.010,.015,radius) * (1.-smoothstep(.015,.018,radius));
	float crescent = smoothstep(.004,.010,radius) * (1.-smoothstep(.011,.014,radius));
	tint *= 1. - .18 * rim + .55 * crescent * smoothstep(-.003,.007,iris.y);
	cornea = eye * (1. - smoothstep(.016,.033,radius));
	// Conservative estimate of the variance of the surface normal under a one-pixel box filter.
	// Broaden a distant corneal highlight and scale its peak to retain
	// its integrated energy as the eye shrinks on screen.
	vec3 nx = dFdx(NORMAL);
	vec3 ny = dFdy(NORMAL);
	float variance = (dot(nx,nx) + dot(ny,ny)) / 16.;
	focus = 1. / (1. + 596. * variance);
	ALBEDO = skin * mix(vec3(.988,1.028,1.046), vec3(.936,.954,.965) * tint, eye);
	// Reflected patch of sky on a convex tear film. Work in the patch's
	// tangent frame so the glint slides away from the pupil in profile.
	// Suppress subpixel detail and never emit light into a dark room.
	if (cornea > .01) {
		vec2 view = vec2(dot(VIEW,TANGENT),dot(VIEW,BINORMAL));
		vec2 uv = iris - vec2(-.004,-.003) - .009 * view;
		float disk = exp(-dot(uv,uv)*225000. * focus);
		float edge = max(0.,dot(NORMAL,VIEW));
		ALBEDO = mix(ALBEDO,vec3(.97,.992,1.),cornea*edge*focus*disk*.98);
	}
	NORMAL_MAP = texture(relief, UV).rgb;
	NORMAL_MAP_DEPTH = strength * mix(1.14,.16,eye);
	ROUGHNESS = mix(clamp(texture(finish_map, UV).g,.40,.86),.19,eye);
	SPECULAR = mix(.23,.47,eye);
}

void light() {
	float ndl = dot(NORMAL,LIGHT);
	vec3 width = mix(vec3(.529,.459,.385),vec3(.08),eye);
	vec3 falloff = max((ndl+width)/(1.+width),vec3(0.));
	vec3 radiance = LIGHT_COLOR * ATTENUATION / PI;
	// Skin has a broad terminator. Fade the wrapped part of the diffuse
	// response before the shadow map clips it at grazing incidence.
	// Keep the eye response and local lamps separate from sky scatter.
	float rim = (1.-eye) * (1. - smoothstep(-.08,.59,ndl)) * float(LIGHT_IS_DIRECTIONAL);
	float bounce = (.31 + .21*rim) * (1.-eye) * (1.-ATTENUATION);
	DIFFUSE_LIGHT += radiance * falloff * (vec3(.78) + bounce*vec3(1.,.77,.64)) * (1.-.64*rim);
	if (LIGHT_IS_DIRECTIONAL) {
		float sky = max(0., .48 + .52 * ndl);
		vec3 scatter = vec3(.22, .168, .14) * (1. - ATTENUATION);
		DIFFUSE_LIGHT += LIGHT_COLOR * sky * scatter * (1. - eye) / PI;
	}
	if (ndl > 0.) {
		float h = max(0.,dot(NORMAL,normalize(LIGHT+VIEW)));
		float gloss = 1.-ROUGHNESS;
		// The wet surface of the eye reflects a small, sharp light source.
		float highlight = pow(h, mix(16.+76.*gloss,596. * focus,eye)) * mix(1.,focus,eye);
		// A second, wider lobe models a soft light reflected in the tear film.
		// Use the same variance compensation as the small glint.
		float soft = 1. / (1. + .28 * (1. / focus - 1.));
		highlight += cornea * .62 * soft * pow(h,167. * soft);
		float sheen = h*h;
		sheen *= sheen;
		sheen *= sheen;
		// The clear outer film catches a broad reflection. The coloured
		// part stays underneath and follows the two animated pivots.
		highlight += eye * .061 * sheen * sheen;
		float fresnel = 1. - clamp(dot(VIEW,NORMAL),0.,1.);
		SPECULAR_LIGHT += radiance * ndl * sheen * fresnel * fresnel * mix(.073,.16,eye);
		SPECULAR_LIGHT += radiance*ndl*highlight*gloss*gloss*mix(.32,2.60,eye);
	}
}
