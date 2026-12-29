shader_type spatial;
render_mode cull_disabled;

uniform sampler2D surface_data : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color;
uniform sampler2D contacts : hint_default_black, repeat_disable, filter_linear_mipmap;
uniform vec4 contact_transform = vec4(0.);
uniform float frequency = 0.5;
uniform float wet = 0.;
uniform float glow = 0.;
uniform sampler2D sward : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D sward_normal : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool lawn = false;
uniform bool glass = false;
uniform bool roof = false;
uniform bool windy = false;
uniform bool bark = false;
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
	if(bark) uv=vec2(uv.x*3.8+.06*sin(p.y*3.+uv.x*5.),uv.y*1.3);
	vec4 packed_data = texture(surface_data,uv*frequency);
	vec3 pigment = COLOR.rgb;
	if(OUTPUT_IS_SRGB) pigment = mix(pigment,sqrt(max(vec3(0.),pigment)),windy || bark ? .76 : .39);
	vec3 base = tint*pigment*(.24+packed_data.b);
	if(lawn){
		vec2 soil_uv = p.xz*.38;
		vec4 soil = texture(sward,soil_uv);
		vec4 grain = texture(sward_normal,soil_uv);
		packed_data.rg = mix(packed_data.rg,grain.rg,.65);
		packed_data.a = grain.a;
		base *= mix(vec3(1.),soil.rgb*(OUTPUT_IS_SRGB?1.59:3.22),.64);
		float patch = texture(surface_data,p.xz*.021).b;
		float pasture = smoothstep(45.,110.,length(p.xz));
		float meadow = sin(p.x*.034+1.6*sin(p.z*.017))*cos(p.z*.05+p.x*.013);
		base *= mix(vec3(1.),mix(vec3(.62,.77,.68),vec3(1.12,1.,.74),smoothstep(-.5,.55,meadow)),pasture);
		// Curved field boundaries follow the slope. Use the packed gravel-free
		// soil signal to break up both the hay rows and their edges.
		vec2 field=p.xz+vec2(5.1*sin(p.z*.057),8.3*sin(p.x*.038));
		float cut=sin(field.x*.086+field.y*.029)+.34*cos(field.y*.128);
		float hay=smoothstep(.02,.28,cut+.26*(patch-.5));
		float drift=sin(p.z*.52+p.x*.21+3.*sin(p.x*.15));
		float bank=smoothstep(.035,.245,1.-axis.y);
		vec3 crop=mix(vec3(.62,.84,.68),vec3(1.24,1.07,.84),hay);
		crop*=1.+.085*drift-.18*bank;
		base*=mix(vec3(1.),crop,smoothstep(18.,53.,length(p.xz-vec2(-10.,-22.))));
		float verge = smoothstep(32.,65.,length(p.xz+vec2(9.,20.)));
		float stripe = smoothstep(-.22,.22,sin((p.z+p.x*.3)*2.55));
		base *= mix(.88+stripe*.12,1.,verge) * (.61+.54*patch);
		// Short directional mowing bands and blended wear at the home goal mouths.
		vec2 field_pos=abs(p.xz-vec2(-45.,-10.));
		float pitch=1.-smoothstep(-.1,.6,max(field_pos.x-7.,field_pos.y-11.));
		float goal=1.-smoothstep(.4,3.2,length((field_pos-vec2(0.,10.5))*vec2(.7,1.2)));
		float worn=goal*smoothstep(.28,.72,soil.r+.32*grain.g);
		base*=1.+pitch*.09*sin(p.z*1.72+.16*patch);
		base=mix(base,vec3(.33,.23,.11),pitch*worn*.62);
		// Uphill grass lane, with irregular worn edges and two walking lines.
		float across=p.x-19.3-.16*max(-p.z-7.,0.);
		float track=abs(across+.08*sin(p.z*.65)+.13*(grain.g-.5));
		float trail=(1.-smoothstep(.85,1.32,track))*(1.-smoothstep(37.,42.,abs(p.z+15.)));
		float tread=1.-smoothstep(.035,.26,abs(track-.36)+.19*(soil.g-.43));
		base=mix(base,vec3(.41,.335,.235)*(.55+.73*packed_data.b),trail*(.11+.47*tread));
		base*=1.-.33*(1.-smoothstep(.0,.54,abs(across-1.17)))*step(abs(p.z+15.),40.);
		float tree = length(p.xz-vec2(-25.,-10.));
		base *= mix(.48,1.,smoothstep(.35,2.4,tree));
		base *= mix(1.,.96,smoothstep(32.,110.,length(p.xz)));
		base *= mix(vec3(.87,1.,.82),vec3(1.09,1.02,.81),smoothstep(.48,.76,patch));
	}
	if (windy) {
		base *= vec3(1.1,1.09,.84)*(.72+.43*texture(surface_data,uv*2.7).b);
	}
	if(boards && axis.y<.35) {
		float seam = smoothstep(.0,.065,fract(uv.x*5.3));
		base *= mix(.74,1.,seam);
	}
	if (contact_transform.z > 0.) {
		vec2 coord = (p.xz-contact_transform.xy)*contact_transform.zw;
		vec2 edge = min(coord,1.-coord);
		float amount = texture(contacts,coord).r*smoothstep(0.,.04,min(edge.x,edge.y));
		base *= 1.-.55*amount;
	}
	ALBEDO = base*(1.-.42*wet);
	ROUGHNESS = glass ? .12 : mix(packed_data.a,.08,wet);
	METALLIC = glass ? .58 : 0.;
	SPECULAR = glass ? .46 : mix(.14,.46,wet);
	vec3 normal = NORMAL;
	vec2 relief = packed_data.rg-.5;
	vec3 bump_world = axis.y>max(axis.x,axis.z) ? vec3(relief.x,0.,relief.y) : (axis.x>axis.z ? vec3(0.,relief.y,relief.x) : vec3(relief,0.));
	vec3 bump = (VIEW_MATRIX*vec4(bump_world,0.)).xyz;
	NORMAL = normalize(normal + bump*(glass ? .04 : 1.-wet*.75));
	if (bark) ALBEDO *= .65+packed_data.b*.48;
	if (windy) {
		NORMAL = normalize(mix(NORMAL,VIEW_MATRIX[1].xyz,.47));
		BACKLIGHT = ALBEDO*.43;
	}
	EMISSION = vec3(0.);
	float lamp = glow;
	if(glass) {
		float variation = fract(sin(dot(floor(p/vec3(3.,2.5,3.)),vec3(1.67,5.3,3.3)))*417.);
		float fresnel = pow(1.-abs(dot(NORMAL,VIEW)),3.);
		float curtain = smoothstep(.1,.85,sin(uv.x*18.+.5*sin(uv.y*5.)));
		vec3 reflected=reflect(-VIEW,NORMAL);
		float horizon = smoothstep(-.2,.22,(INV_VIEW_MATRIX*vec4(reflected,0.)).y);
		ALBEDO = mix(ALBEDO,vec3(.38,.54,.66),.18+fresnel*.48);
		lamp += .055*curtain;
		EMISSION = vec3(.08,.14,.19)*horizon;
		lamp *= mix(.14,1.,smoothstep(.22,.36,variation))*(.84+.16*curtain);
	}
	EMISSION += lamp * vec3(1.,.54,.22) * (.55+packed_data.b);
}
