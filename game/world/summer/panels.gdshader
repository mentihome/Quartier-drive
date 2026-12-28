shader_type spatial;

// A truncated icosahedron projected onto the rolling sphere. Opposite
// vertices share one axis. Sort only the nearest four of the six axes.
varying vec3 local_dir;
const float PHI = 1.618034;
const vec3 AXES[6] = {
	vec3(0.,1.,PHI), vec3(0.,1.,-PHI),
	vec3(1.,PHI,0.), vec3(1.,-PHI,0.),
	vec3(PHI,0.,1.), vec3(-PHI,0.,1.)
};

void vertex() {
	local_dir = NORMAL;
}

void fragment() {
	vec3 p = normalize(local_dir);
	vec4 d = vec4(0.);
	for (int i=0; i<6; i++) {
		float s = abs(dot(AXES[i],p));
		d = max(d, min(vec4(s),vec4(s,d.xyz)));
	}
	// Pentagons cover the first third of each edge. Adjacent white
	// hexagons meet where the third and fourth vertices are equidistant.
	float edge = d.x - d.y - 0.127322 * (d.x + d.y);
	float aa = max(fwidth(edge)*0.55,0.002);
	float ink = smoothstep(-aa,aa,edge);
	float stripe = 1.0-smoothstep(0.018,0.018+aa,abs(edge+0.042));
	float seam = 1.0-smoothstep(0.,0.018+aa,min(abs(edge),d.z-d.w));
	vec3 leather = mix(vec3(0.98,0.96,0.88),vec3(0.07,0.35,0.56),stripe);
	ALBEDO = mix(leather,vec3(0.025,0.055,0.095),ink)*(1.-0.42*seam);
	ROUGHNESS = 0.52+0.3*seam;
}
