extends RefCounted

const F = preload("fiends.gd")
const M = preload("models.gd")
const BONE = "dac098"

# Additional ornaments use one indexed mesh per moving assembly.
static func dress(root:Node3D,kind:String):
	var body = root.get_child(0)
	if kind in ["beetle","warden"]:
		for side in [-1,1]:
			var plate = F.tissue(body,0.42*side,0.68,0.02)
			for j in 5:
				var z := j*0.105-0.18
				plate.tube("543344" if j%2 else "92634b",[Vector4(0,0.014,z,0.091),Vector4(side*0.17,0.139,z,0.082),Vector4(side*0.33,0.09,z,0.054),Vector4(side*0.42,-0.036,z,0.001)])
			plate.tube(BONE,[Vector4(0.06*side,-0.23,0.2,0.076),Vector4(0.18*side,-0.14,0.44,0.052),Vector4(0.14*side,0.1,0.6,0.034),Vector4(0.02*side,0.17,0.66,0)])
			plate.set_meta("flare",float(side)*0.43)
	elif kind in ["moth","wasp"]:
		var eye = body.get_child(-1)
		var antenna = F.tissue(eye)
		for side in [-1,1]:
			antenna.tube(BONE,[Vector4(side*0.12,0.2,0.12,0.035),Vector4(side*0.27,0.42,0.15,0.026),Vector4(side*0.51,0.63,0.24,0.014),Vector4(side*0.62,0.53,0.28,0)])
			for j in 5:
				var k := j*0.045
				antenna.tube("b47a5a",[Vector4(side*(0.26+k),0.42+k,0.17,0.021),Vector4(side*(0.22+k),0.59+k,0.21,0)])
	elif kind=="slug":
		var mantle = F.tissue(body)
		for i in 6:
			var z := -0.11*i
			for side in [-1,1]:
				var w:float = side*(0.46-i*0.034)
				mantle.tube("ba8760",[Vector4(0,w*side*1.65,z,0.071),Vector4(w,0.44,z,0.057),Vector4(w*1.15,0.14,z+0.05,0.031),Vector4(w*1.42,0.03,z+0.17,0)])
	if kind in ["warden","puppet","crusher","regent","toll","harrow","heart"]:
		var anchor = body.head if kind in ["crusher","harrow","heart"] else body
		for side in [-1,1]:
			var limb = F.tissue(anchor)
			var s := float(side)
			match kind:
				"puppet":
					limb.position = Vector3(s*0.66,0.39,-0.35)
					for j in 6:
						var y := 1.65-j*0.49
						limb.tube("b37645",[Vector4(0,0,0,0.12),Vector4(s*0.64,y*0.78,-0.18,0.08),Vector4(s*1.07,y,-0.03,0.034),Vector4(s*1.15,y-0.22,0.12,0)])
				"warden":
					limb.position = Vector3(s*0.22,0.96,0.2)
					limb.tube("e6c6a0",[Vector4(0,0,0,0.088),Vector4(s*0.14,0.25,0.1,0.07),Vector4(s*0.12,0.5,0.08,0.045),Vector4(-s*0.03,0.66,0,0)])
				"regent","toll":
					limb.position = Vector3(s*0.78,0,-0.26)
					for j in 6:
						var y := 0.96-j*0.32
						if kind=="regent":
							limb.tube("80bde1",[Vector4(0,y*0.6,0,0.13),Vector4(s*0.6,y,-0.22,0.12),Vector4(s*(0.78+0.19*sin(j)),y*1.62,0.18,0)],5)
						else:
							limb.tube("60a197",[Vector4(0,y*0.34,0,0.062),Vector4(s*0.53,y,0.22,0.057),Vector4(s*0.71,y-0.45,0.41,0.038),Vector4(s*0.5,y-0.81,0.52,0)])
				"crusher","harrow","heart":
					limb.position = Vector3(s*0.19,0.17,0.06)
					for j in 4:
						var h := j*0.18
						limb.tube("987555" if kind=="crusher" else BONE,[Vector4(0,0,0,0.094),Vector4(s*(0.42+h),0.36,-0.32,0.073),Vector4(s*(0.31+h),0.68+h,-0.22,0.043),Vector4(s*(0.18+h),0.78+h,0.11,0)])
			limb.set_meta("flare",s*0.36)
		var flares := []
		for part in [body,anchor] if body!=anchor else [body]:
			for child in part.get_children():
				if child.has_meta("flare"):
					flares.append(child)
		root.set_meta("flares",flares)
	if kind in ["beetle","warden","moth","wasp","slug","crusher","harrow","heart"]:
		preload("ambush.gd").weather(body)

static func windup(e):
	if not e.node.has_meta("flares"):
		return
	var charge := 1.0-smoothstep(0.0,0.95,e.timer)
	for part in e.node.get_meta("flares"):
		part.rotation.z = part.get_meta("flare")*(charge+0.12*sin(4*e.timer))
		part.rotation.x = -charge*0.32
