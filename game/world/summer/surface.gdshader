shader_type spatial;
render_mode cull_disabled;

uniform sampler2D surface_data : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color;
uniform float frequency = 0.5;
uniform float wet = 0.;
uniform float glow = 0.;
uniform bool lawn = false;
uniform bool glass = false;
uniform bool roof = false;
uniform bool windy = false;
varying vec3 p;
varying vec3 n;

void vertex(){
	p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	if(windy){
		VERTEX.x += sin(TIME*1.7 + p.z*1.2 + p.x)*0.05*max(0.,VERTEX.y+.4);
	}
}

void fragment(){
	vec3 axis = abs(n);
	vec2 uv = axis.y > max(axis.x,axis.z) ? p.xz : (axis.x > axis.z ? p.zy : p.xy);
	if(roof) uv = vec2(dot(p.xz,vec2(.956,-.294)),p.y*2.25);
	vec4 packed_data = texture(surface_data,uv*frequency);
	vec3 base = tint*COLOR.rgb*(.24+packed_data.b);
	if(lawn){
		float patch = texture(surface_data,p.xz*.021).b;
		float verge = smoothstep(32.,65.,length(p.xz+vec2(9.,20.)));
		float stripe = smoothstep(-.22,.22,sin((p.z+p.x*.3)*2.55));
		base *= mix(.81+stripe*.16,1.,verge) * (.56+.64*patch);
		base *= mix(vec3(.87,1.,.82),vec3(1.09,1.02,.81),smoothstep(.48,.76,patch));
	}
	ALBEDO = base*(1.-.42*wet);
	ROUGHNESS = glass ? .12 : mix(packed_data.a,.08,wet);
	METALLIC = glass ? .58 : 0.;
	vec3 normal = FRONT_FACING ? NORMAL : -NORMAL;
	vec3 bump = (VIEW_MATRIX*vec4(packed_data.rg-.5,0.,0.)).xyz;
	NORMAL = normalize(normal + bump*(glass ? .04 : 1.-wet*.75));
	EMISSION = glow * vec3(1.,.49,.15) * (.55+packed_data.b);
}
