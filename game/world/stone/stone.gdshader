shader_type spatial;
uniform sampler2D quartz : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap;
varying float foot;

void vertex(){
	foot = smoothstep(-.04,.26,VERTEX.y);
}
void fragment(){
	vec4 rock = texture(quartz,UV);
	vec4 detail = texture(relief,UV);
	ALBEDO = rock.rgb * COLOR.rgb * mix(vec3(.41,.46,.31),vec3(1.),foot);
	NORMAL_MAP = detail.rgb;
	ROUGHNESS = detail.a;
}
