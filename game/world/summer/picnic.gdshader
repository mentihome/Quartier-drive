shader_type spatial;
uniform sampler2D boards : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 pos;
varying vec3 face;
varying float offset;

void vertex(){
	pos=VERTEX;
	face=NORMAL;
	offset=fract(MODEL_MATRIX[3].x*.367);
}

void fragment(){
	// Keep each plank inside one board-width strip of the atlas.
	float centre=abs(pos.z)>.6 ? sign(pos.z)*.82 : 0.;
	float board=round((pos.z-centre)/.168);
	float crossgrain=clamp((pos.z-centre)/.168-board,-.46,.46);
	float side=abs(face.z);
	float local=mix(crossgrain,(pos.y-(centre==0. ? .769 : .434))/.168,side);
	vec2 uv=vec2((board+3.5+local+sign(centre)*3.)/8.,pos.x/2.56+offset+centre);
	vec4 detail=texture(relief,uv);
	vec3 wood=texture(boards,uv).rgb*(OUTPUT_IS_SRGB ? vec3(.9,.97,.94) : vec3(1.49,1.66,1.45));
	float edge=smoothstep(.38,.49,abs(crossgrain));
	ALBEDO=wood*(1.+.15*edge);
	ROUGHNESS=clamp(detail.a+.04,.57,.9);
	SPECULAR=.16;
	vec2 fibre=detail.xy-.5;
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(fibre.y,0.,fibre.x)*.38*abs(face.y));
}
