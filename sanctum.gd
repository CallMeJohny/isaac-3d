extends RefCounted
const M = preload("models.gd")

static func build(parent,mode,altar):
	var hue = {"Blood Market":"e83242","Sacrifice":"ff5b29","Locked Vault":"ffcb51","Rest Chamber":"51bfa4"}[mode]
	var base = M.pivot(parent,altar.x,0,altar.z)
	if mode=="Rest Chamber":
		base.position = Vector3.ZERO
	var glow = OmniLight3D.new()
	glow.light_color = Color(hue)
	glow.light_energy = 2.8
	glow.omni_range = 5.2
	glow.position.y = 2.1
	base.add_child(glow)
	for i in 30:
		var a = TAU*i/30
		var point = M.pivot(base,cos(a)*1.6,0.028,sin(a)*1.6)
		point.rotation.y = -a
		M.box(point,hue,0,0,0,0.035,0.014,0.28,1.25)
		if i%3==0:
			M.box(point,hue,0.14,0,0,0.18,0.017,0.018,1.5)
	match mode:
		"Sacrifice":
			for i in 10:
				var p = M.pivot(base,cos(TAU*i/10)*1.36,0,sin(TAU*i/10)*1.36)
				M.part(p,"bfb096",0,0.23,0,0.092,0.28,0.092,0,true)
				M.part(p,"890018",0,0.415,0,0.037,0.11,0.037,0,true)
				M.part(p,"740017",0,0.026,0,0.27,0.018,0.22)
			for i in 4:
				var a = TAU*i/4+PI/4
				for j in 19:
					var ring = TorusMesh.new()
					ring.inner_radius = 0.064
					ring.outer_radius = 0.088
					ring.rings = 9
					ring.ring_segments = 5
					var link = M.part(base,"56404b",cos(a)*1.12,3.39+j*0.143,sin(a)*1.12,1,1.28,1)
					link.mesh = ring
					link.rotation = Vector3(PI/2,j*PI/2,0)
		"Blood Market":
			for side in [-1,1]:
				for i in 3:
					var bottle = M.pivot(base,side*(0.66+i*0.21),0.18,0.68)
					M.part(bottle,"781729",0,0,0,0.125,0.18,0.125,0.5)
					M.box(bottle,"c59246",0,0.18,0,0.09,0.091,0.09)
		"Locked Vault":
			for i in 55:
				var a = i*2.39
				var r = 0.86+i*0.011
				M.part(base,"e1ac38",cos(a)*r,0.043,sin(a)*r,0.105,0.023,0.105,0.4)
		"Rest Chamber":
			for i in 12:
				var a = i*2.39
				var wisp = M.part(base,hue,cos(a)*0.82,0.35+i*0.12,sin(a)*0.82,0.024,0.03,0.024,2)
				var t = wisp.create_tween().set_loops()
				t.tween_property(wisp,"position:y",wisp.position.y+0.35,1.2)
				t.tween_property(wisp,"position:y",wisp.position.y,1.2)
