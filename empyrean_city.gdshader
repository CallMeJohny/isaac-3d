shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
varying float mist;
varying float pulse;
void vertex(){
	// Each ruin shares phase and amplitude, so its masonry stays rigid.
	VERTEX.y += UV.y * sin(TIME * .33 + UV.x);
	vec3 world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	pulse = UV.x < -.5 ? world.x : -1000.;
	mist = (1.-smoothstep(-52.,39.,world.y))*.64*step(.01,UV.y);
}
void fragment(){
	float front = mod(TIME*37.,124.)-60.;
	float shine = exp(-abs(pulse-front)*.13);
	ALBEDO = mix(COLOR.rgb,vec3(.436,.328,.522),mist)+vec3(.46,.22,.11)*shine;
}
