shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

// One batch of rising, windblown eddies. Keep animation on the scene clock
// so the shot freezes with the dialogue and resumes without a time jump.
uniform sampler2D eddies : repeat_enable, filter_linear_mipmap;
uniform float seconds = 0.;
varying vec3 drift;

void vertex() {
	float seed = float(INSTANCE_ID);
	float age = fract((seed + seconds * 2.0) / 12.);
	float sway = 1.8 * seed + 5.0 * age;
	vec3 plume = vec3(-1.46 * age * age + .29 * age * sin(sway),
			5.6 * age, age * (.38 * cos(sway) - .63 * age));
	float size = .59 + age * (2.65 + .34 * cos(sway));
	vec4 point = VIEW_MATRIX * MODEL_MATRIX * vec4(plume, 1.);
	point.xy += VERTEX.xy * size * vec2(1., 1.26);
	POSITION = PROJECTION_MATRIX * point;
	drift = vec3(seed, age, smoothstep(.35, 1.7, -point.z));
}

void fragment() {
	float age = drift.y;
	vec2 q = UV * 2. - 1.;
	vec2 uv = .39 * UV + drift.x * vec2(.42, .68);
	float coarse = texture(eddies, uv + age * vec2(-.16, .45)).r;
	float fine = texture(eddies, uv * 2.4 + age * vec2(.18, .86) + coarse * .19).r;
	float density = mix(coarse, fine, .31);
	float rim = 1. - smoothstep(.0, 1., length(q) + (.53 - density) * .78);
	float fade = smoothstep(.0, .07, age) * (1. - smoothstep(.42, 1., age));
	float shade = smoothstep(.11, .94, density - .19 * q.y + .14 * age);
	ALBEDO = mix(vec3(.12, .118, .126), vec3(.73, .70, .67), shade);
	ALPHA = .89 * fade * drift.z * rim * smoothstep(.23, .73, density);
}
