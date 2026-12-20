extends RefCounted

const M = preload("models.gd")

static func projectile(parent,start,items):
	var root = M.pivot(parent,start.x,start.y,start.z)
	var tint = "ff163f"
	if "Frost" in items:
		tint = "66dfff"
	if "Bile" in items:
		tint = "bbec42"
	var trail = "ff8017" if "Brimstone" in items else tint
	M.part(root,"640319",0,0,0,0.065,0.065,0.115)
	M.part(root,tint,0,0,0.006,0.057,0.057,0.127,1.6)
	M.part(root,"fff0cc",-0.027,0.026,0.05,0.018,0.018,0.062,2)
	var spin = M.pivot(root,0,0,0)
	for j in 3:
		for i in 6:
			var a = TAU*j/3+i*0.49
			var r = 0.058-0.007*i
			var size = 0.021-i*0.0025
			M.part(spin,trail,r*cos(a),r*sin(a),0.018+i*0.061,size,size,0.058,1.1)
	if "Thorn" in items:
		for i in 3:
			var a = TAU*i/3
			M.part(spin,"ffd8a1",0.056*cos(a),0.056*sin(a),0.054,0.013,0.075,0.015,0.42,true).rotation.x = -PI/2
	spin.create_tween().set_loops().tween_property(spin,"rotation:z",TAU,0.32).from(0.0)
	return root
