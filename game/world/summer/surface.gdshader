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
uniform bool boards = false;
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
	if(roof && length(n.xz)>.1) uv = vec2(dot(p.xz,normalize(vec2(-n.z,n.x))),p.y*2.25);
	if(boards && axis.y<.5) uv.x += .019*sin(uv.y*2.4+uv.x*.76);
	vec4 packed_data = texture(surface_data,uv*frequency);
	vec3 base = tint*COLOR.rgb*(.24+packed_data.b);
	if(lawn){
		float patch = texture(surface_data,p.xz*.021).b;
		float pasture = smoothstep(45.,110.,length(p.xz));
		float meadow = sin(p.x*.034+1.6*sin(p.z*.017))*cos(p.z*.05+p.x*.013);
		base *= mix(vec3(1.),mix(vec3(.62,.77,.68),vec3(1.12,1.,.74),smoothstep(-.5,.55,meadow)),pasture);
		float verge = smoothstep(32.,65.,length(p.xz+vec2(9.,20.)));
		float stripe = smoothstep(-.22,.22,sin((p.z+p.x*.3)*2.55));
		base *= mix(.81+stripe*.16,1.,verge) * (.56+.64*patch);
		base *= mix(vec3(.87,1.,.82),vec3(1.09,1.02,.81),smoothstep(.48,.76,patch));
	}
	if(boards && axis.y<.35) {
		float seam = smoothstep(.0,.065,fract(uv.x*5.3));
		base *= mix(.74,1.,seam);
	}
	ALBEDO = base*(1.-.42*wet);
	ROUGHNESS = glass ? .12 : mix(packed_data.a,.08,wet);
	METALLIC = glass ? .58 : 0.;
	vec3 normal = FRONT_FACING ? NORMAL : -NORMAL;
	vec3 bump = (VIEW_MATRIX*vec4(packed_data.rg-.5,0.,0.)).xyz;
	NORMAL = normalize(normal + bump*(glass ? .04 : 1.-wet*.75));
	float lamp = glow;
	if(glass) {
		float variation = fract(sin(dot(floor(p/vec3(3.,2.5,3.)),vec3(1.67,5.3,3.3)))*417.);
		float fresnel = pow(1.-abs(dot(NORMAL,VIEW)),3.);
		float curtain = smoothstep(.1,.85,sin(uv.x*18.+.5*sin(uv.y*5.)));
		ALBEDO = mix(ALBEDO,vec3(.46,.61,.72),fresnel*.48);
		lamp *= mix(.14,1.,smoothstep(.22,.36,variation))*(.84+.16*curtain);
	}
	EMISSION = lamp * vec3(1.,.54,.22) * (.55+packed_data.b);
}
