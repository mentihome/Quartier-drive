shader_type spatial;
render_mode cull_disabled;

uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D contacts : hint_default_black, repeat_disable, filter_linear_mipmap;
uniform sampler2D stone_color : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D stone_normal : repeat_enable, filter_linear_mipmap;
uniform vec4 contact_transform;
uniform vec3 stand_origin=vec3(0.);
uniform float wet;
varying vec3 p;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment(){
	// Stagger the stone courses in world space across all path junctions.
	vec4 grit=texture(aggregate,p.xz*.85);
	vec2 q=mat2(vec2(.96,.28),vec2(-.28,.96))*p.xz;
	q+=.016*(grit.rg-.5);
	vec2 course=q/vec2(.34,.194);
	float width=max(.0001,length(fwidth(q)));
	course.x+=mod(floor(course.y),2.)*.5;
	float seed=fract(sin(dot(floor(course),vec2(17.17,41.31)))*989.);
	vec2 uv=fract(course)-.5;
	vec2 dist=(.5-abs(uv))*vec2(.34,.194);
	// Rounded corners with slightly different edge wear on each unit.
	float radius=.009+.009*seed;
	float gap=max(min(dist.x,dist.y)-radius,0.)+radius-length(max(vec2(radius)-dist,vec2(0.)));
	float detail=1.-smoothstep(.022,.093,width);
	float joint=1.-smoothstep(.003,.006+width*.55,gap);
	float value=mix(.88,(.946+.108*seed)*(1.-.48*joint),detail);
	vec3 stone=mix(vec3(.205,.182,.166),vec3(.39,.323,.245),texture(aggregate,p.xz*.18).b);
	// Rock023 albedo, tangent-space XY and roughness at a 1.6 m repeat.
	vec4 mineral=texture(stone_color,q*.625);
	vec4 relief=texture(stone_normal,q*.625);
	stone=mix(stone,mineral.rgb*.96,.51);
	stone*=mix(vec3(.96,.98,1.02),vec3(1.04,1.,.96),seed*detail+.5*(1.-detail));
	grit.rg=mix(grit.rg,relief.rg,.6);
	float shade=1.-.52*texture(contacts,(p.xz-contact_transform.xy)*contact_transform.zw).r;
	// Soft local occlusion for both wheel radii, below the contact atlas resolution.
	if(stand_origin.z>.5){
		vec2 d=p.xz-stand_origin.xy;
		d.y=abs(d.y);
		float wheel=length((d-vec2(.52,.51))*vec2(4.,9.));
		float caster=length((d-vec2(-.72,.326))*vec2(7.,11.));
		shade*=.29+.71*smoothstep(.08,1.,min(wheel,caster));
		shade*=.67+.33*smoothstep(.54,1.2,length(d*vec2(1.,1.64)));
	}
	vec3 base=stone*value*shade*(.64+.55*grit.b)*(1.-.39*wet);
	if(stand_origin.z<.5){
		float fringe=1.-smoothstep(.01,.85,COLOR.r+.41*(grit.b-.5));
		float moss=fringe*(.37+.62*joint)*(.5+grit.g);
		base=mix(base,vec3(.072,.073,.028)*shade,clamp(moss,0.,.88));
		base*=.75-.19*fringe;
		float lichen=smoothstep(.46,.68,texture(aggregate,p.xz*.32).b);
		base=mix(base,vec3(.055,.067,.024)*shade,.48*joint*lichen);
	}
	ALBEDO=OUTPUT_IS_SRGB?sqrt(base):base;
	ROUGHNESS=mix(.43+.5*relief.a,.27,wet);
	SPECULAR=.17;
	vec2 edge=dist.x<dist.y?vec2(sign(uv.x),0.):vec2(0.,sign(uv.y));
	vec2 bump=(grit.rg-.5)*.55+edge*.31*detail*(1.-smoothstep(.003,.017,gap));
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(bump.x,0.,bump.y));
}
