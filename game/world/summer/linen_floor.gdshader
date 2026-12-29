shader_type spatial;
varying vec2 cell;

void vertex() {
	cell=(MODEL_MATRIX*vec4(VERTEX,1.)).xz*2.0;
}
void fragment() {
	vec2 seam=abs(fract(cell)-.5);
	float edge=max(seam.x,seam.y);
	float inset=smoothstep(.48-fwidth(edge),.49,edge);
	float check=mod(floor(cell.x)+floor(cell.y),2.);
	float tint=fract(sin(dot(floor(cell),vec2(61.15,27.2)))*517.44);
	vec3 ceramic=mix(vec3(.21,.295,.29),vec3(.36,.42,.38),check);
	ALBEDO=mix(ceramic*(.935+.065*tint),vec3(.105,.132,.127),inset);
	ROUGHNESS=.68+inset*.28;
}
