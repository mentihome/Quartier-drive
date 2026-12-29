shader_type spatial;
render_mode unshaded, cull_disabled;

varying vec2 pos;

void vertex() {
	pos = VERTEX.xz;
}
float noise(vec2 p) {
	vec2 a = fract(p * vec2(0.1437, 0.3281));
	a += dot(a, a.yx + 36.27);
	return fract((a.x + a.y) * a.x);
}

void fragment() {
	vec2 sample_point = pos * 10.5;
	vec2 cell = floor(sample_point);
	vec2 local = fract(sample_point);
	float d1 = 8.0;
	float d2 = 8.0;
	float id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 offset = vec2(float(x), float(y));
			float n = noise(cell+offset);
			vec2 centre = offset + vec2(n,noise(cell+offset+vec2(63.4))) * 0.78 + 0.11;
			float d = length(centre-local);
			if (d < d1) {
				id = n;
				d2 = d1;
				d1 = d;
			} else {
				d2 = min(d2,d);
			}
		}
	}
	float ash = noise(floor(pos*390.0));
	float crack = 1.0 - smoothstep(0.015,0.13+ash*0.1,d2-d1);
	float heat = 0.5 + 0.5*sin(TIME*2.3+64.0*id);
	float burn = (0.45 + 0.44*id + 0.11*heat) * (1.0 - smoothstep(0.24,0.465,length(pos))*0.84);
	vec3 black = vec3(0.055,0.039,0.036)*(0.27+id*0.4+ash*0.54);
	vec3 fire = mix(vec3(0.32,0.02,0.003),vec3(1.2,0.28,0.012),crack*heat);
	ALBEDO = black + fire*burn*(crack+0.26*smoothstep(0.65,0.8,id)*ash);
}
