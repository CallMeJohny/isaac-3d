shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform int depth_id = 1;
uniform vec3 mineral : source_color;
varying vec3 local;
varying vec2 plane;
varying float horizontal;

void vertex(){
	local = VERTEX;
	vec3 n = abs(NORMAL);
	horizontal = step(max(n.x,n.z),n.y);
	plane = horizontal > 0.5 ? VERTEX.xz : (n.x>n.z ? VERTEX.zy : VERTEX.xy);
}

void fragment(){
	vec2 uv = plane * 0.32;
	float stone = texture(grain,uv).r;
	float pits = texture(grain,uv*4.8).r;
	float weather = texture(grain,uv*0.34).r;
	float floor_mask = horizontal * (1.0-step(0.06,local.y));
	vec3 base = COLOR.rgb;
	float coarse = 0.58+0.48*stone+0.31*pits;
	float relief = 0.7;
	ROUGHNESS = 0.88;
	if(depth_id == 1){
		float oak = texture(grain,vec2(uv.x*0.56,uv.y*8.0+stone*0.4)).r;
		coarse *= 0.64+oak*0.69;
		ROUGHNESS = 0.63;
	}else if(depth_id == 2){
		base = mix(base,vec3(0.23,0.31,0.33),smoothstep(0.51,0.8,weather)*0.45);
		METALLIC = 0.17;
	}else if(depth_id == 3){
		float vein = abs(weather+stone*0.21-0.58);
		coarse *= 1.0-0.32*(1.0-smoothstep(0.002,0.023,vein));
		ROUGHNESS = mix(0.82,0.43,floor_mask);
	}else if(depth_id == 4){
		float frost = smoothstep(0.48,0.79,pits*0.37+stone*0.63);
		base = mix(base,vec3(0.68,0.82,0.94),frost*0.39);
		ROUGHNESS = 0.42;
	}else if(depth_id == 5){
		float wet = (1.0-smoothstep(0.3,1.9,local.y+0.72*stone));
		base *= mix(vec3(1.0),vec3(0.44,0.8,0.75),wet);
		ROUGHNESS = 0.72-0.45*wet;
	}else if(depth_id == 6){
		float fissure = 1.0-smoothstep(0.002,0.016,abs(stone+0.27*weather-0.56));
		EMISSION = mineral*fissure*floor_mask*smoothstep(0.37,0.69,weather)*1.5;
		relief = 1.4;
	}else if(depth_id == 7){
		float pulse = 0.5+0.5*sin(TIME*3.0+local.z*0.7+stone*2.0);
		float vein = 1.0-smoothstep(0.004,0.05,abs(stone+0.35*weather-0.66));
		base *= 1.0-0.44*vein;
		EMISSION = mineral*vein*(0.06+0.22*pulse);
		ROUGHNESS = 0.44;
	}
	float edge = min(10.0-abs(local.x),6.0-abs(local.z));
	float contact = mix(0.62,1.0,smoothstep(0.0,1.5,mix(local.y,edge,floor_mask)));
	ALBEDO = base*coarse*contact;
	// Screen derivatives give a shallow pitted surface without another texture.
	float height = stone*0.75+pits*0.25;
	NORMAL = normalize(NORMAL-vec3(dFdx(height),dFdy(height),0.0)*relief);
}
