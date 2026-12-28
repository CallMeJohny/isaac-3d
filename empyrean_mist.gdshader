shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D vapour : repeat_enable, filter_linear_mipmap;
void vertex(){
	VERTEX.y += UV2.y*sin(TIME*.33+UV2.x/1.93*5.);
}
void fragment(){
	vec2 p = UV*vec2(.65,.31)+vec2(UV2.x-TIME*.01,UV2.x);
	float detail = texture(vapour,p).r*.74+texture(vapour,p*3.1).r*.26;
	float edge = 1.-smoothstep(.15,1.,dot(UV,UV));
	float bank = smoothstep(.34,.66,detail-UV.y*.085);
	ALBEDO = mix(vec3(.542,.394,.57),vec3(1.,.693,.565),clamp(.65+UV.y-bank*.44,0.,1.));
	ALPHA = edge*(.12+bank*.7);
}
