shader_type spatial;
render_mode cull_disabled;

uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D contacts : hint_default_black, repeat_disable, filter_linear_mipmap;
uniform vec4 contact_transform;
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
	float gap=min(dist.x,dist.y);
	float detail=1.-smoothstep(.022,.093,width);
	float joint=1.-smoothstep(.003,.006+width*.55,gap);
	float value=mix(.88,(.84+.32*seed)*(1.-.59*joint),detail);
	vec3 stone=mix(vec3(.205,.182,.166),vec3(.39,.323,.245),texture(aggregate,p.xz*.18).b);
	float shade=1.-.52*texture(contacts,(p.xz-contact_transform.xy)*contact_transform.zw).r;
	vec3 base=stone*value*shade*(.52+.79*grit.b)*(1.-.39*wet);
	ALBEDO=OUTPUT_IS_SRGB?sqrt(base):base;
	ROUGHNESS=mix(.84,.27,wet);
	SPECULAR=.17;
	vec2 edge=dist.x<dist.y?vec2(sign(uv.x),0.):vec2(0.,sign(uv.y));
	vec2 bump=(grit.rg-.5)*.55+edge*.31*detail*(1.-smoothstep(.003,.017,gap));
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(bump.x,0.,bump.y));
}
