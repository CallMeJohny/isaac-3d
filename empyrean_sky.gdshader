shader_type sky;
uniform float eclipse : hint_range(0.,2.) = 0.;
uniform sampler2D vapour : repeat_enable, filter_linear_mipmap;

// Wrapped noise makes the horizon continuous in every direction of flight.
float bank(vec2 uv) {
	return texture(vapour,uv).r * .62
		+ texture(vapour,uv * 2.67 + .21).r * .26
		+ texture(vapour,uv * 7.3 - .17).r * .12;
}

void sky() {
	vec3 d = EYEDIR;
	vec3 sun = normalize(vec3(-.21,.315,-1.0));
	float day = max(dot(d,sun),0.);
	float h = d.y;
	float dist = length(d-sun);
	float rim = dist-.149;
	vec3 deep = vec3(.034,.051,.137);
	vec3 rose = vec3(.936,.449,.353);
	vec3 amber = vec3(1.,.693,.323);
	vec3 zenith = mix(deep,vec3(.17,.18,.38),exp(-3.9*max(h,0.)));
	vec3 dusk = mix(vec3(.528,.40,.559),rose,pow(day,3.));
	vec3 col = mix(zenith,dusk,exp(-4.3*abs(h)));
	col += vec3(.8,.458,.304)*exp(-17.*abs(h))*(.32+.51*day);

	// Ceiling of split cirrus over a spiralling lower cloud deck.
	vec2 p = d.xz/(abs(h)+.235);
	float turn = .83*min(h,0.);
	p = mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn))) * p;
	vec2 uv = p*.183;
	float n = bank(uv);
	float filaments = texture(vapour,p*.071+vec2(.16,.18)).r;
	float cloud = smoothstep(.44,.636,n+.18*filaments-.083);
	float mask = clamp(1.0-abs(h)*1.6,0.0,1.0);
	float tide = smoothstep(-.05,.05,-h);
	float bed = smoothstep(.03,.29,-h);
	vec3 light = mix(vec3(.6,.476,.684),vec3(1.,.754,.549),day);
	vec3 shadow = mix(vec3(.21,.17,.35),vec3(.39,.255,.426),day);
	vec3 vapour_color = mix(light,shadow,cloud);
	vapour_color += vec3(.32,.213,.132)*exp(-abs(n-.505)*44.)*(.25+.75*day);
	col = mix(col,vapour_color,cloud*mask*mix(.48,.96,tide));
	col = mix(col,mix(vec3(.084,.092,.225),vapour_color,.22+cloud*.59),bed);
	col = mix(col,deep,smoothstep(.72,.99,-h)*.82);

	// Solar disc grazed by a dark moon. Separate scales preserve the
	// thin pearl rim, hot corona and long warm rays at distance.
	vec3 up = normalize(cross(sun,vec3(1.,0.,0.)));
	vec2 xy = vec2(dot(d,cross(up,sun)),dot(d,up));
	vec2 radial = xy/max(length(xy),.0001);
	float corona = texture(vapour,radial*.27+vec2(.41,.19)).r;
	float rays = texture(vapour,radial*1.12).r;
	col += vec3(1.,.544,.249)*exp(-max(0.,rim)*5.5)*(.21+.43*corona);
	col += vec3(1.,.776,.451)*exp(-abs(rim)*20.)*(.28+corona*rays);
	float glint = distance(xy,vec2(.113,-.096));
	col += vec3(.96,.612,.309)*exp(-abs(rim)*104.);
	vec3 moon = mix(vec3(.055,.058,.155),vec3(.284,.153,.258),smoothstep(.069,.15,dist));
	col = mix(moon,col,smoothstep(-.004,-.001,rim));
	col += vec3(1.,.906,.686)*exp(-abs(rim+.001)*285.);
	col += vec3(1.,.912,.68)*exp(-glint*37.)*day*1.95;
	col += amber*exp(-abs(xy.y+.096)*490.-glint*4.)*day*.39;
	// Violet totality gives way to a crescent of daylight in the last act.
	float totality = 1.-abs(eclipse-1.);
	float dawn = max(0.,eclipse-1.);
	col = mix(col, col.bgr*vec3(.69,.75,1.14) + vec3(.07,.015,.075), totality*.88);
	col += vec3(.42,.12,.28)*totality*exp(-abs(rim)*11.);
	vec3 light_dir = normalize(sun+vec3(.15,-.065,0.)*dawn);
	float gap = length(d-light_dir)-.148;
	float edge = smoothstep(-.003,.003,gap);
	col = mix(col, vec3(1.,.945,.764), dawn*(1.-edge)*smoothstep(-.003,.003,rim));
	col += dawn*vec3(.33,.22,.115)*exp(-abs(gap)*4.1);
	col += dawn*vec3(.195,.229,.182)*exp(-abs(h)*3.1);
	COLOR = col;
}
