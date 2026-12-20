extends RefCounted

const M = preload("models.gd")
const HUES := {
	"Rozštěp":"ff5774", "Pekelná síra":"ff8426", "Mráz":"81efff", "Trn":"b2dd64",
	"Upír":"efbadb", "Ozvěna":"b093ff", "Sraženina":"ed2644", "Žluč":"c5f822"
}

class Offering extends Node3D:
	var clock := 0.0
	var relic:Node3D
	var words:Node3D
	var effect:Label3D
	var nameplate:Label3D

	func _process(delta:float) -> void:
		clock += delta
		nameplate.position.y = 0.35
		relic.position.y = 1.48 + 0.07*sin(2.4*clock)
		relic.rotation.y = 0.57*sin(1.6*clock)
		relic.rotation.z = 0.08*cos(1.15*clock)
		var camera := get_viewport().get_camera_3d()
		if camera:
			var d := camera.global_position.distance_to(words.global_position)
			words.scale = Vector3.ONE*clampf(d/4.5,0.44,2.4)
			words.position.y = 1.99 + 0.025*d

static func altar(parent:Node3D,title:String,description:String) -> Node3D:
	var root := Offering.new()
	parent.add_child(root)
	var hue:String = HUES.get(title,"ffcf79")
	for tier in [[0.08,1.28,0.16],[0.2,1.11,0.08],[0.49,0.85,0.5],[0.76,1.12,0.08],[0.85,1.27,0.11]]:
		M.box(root,"392633",0,tier[0],0,tier[1],tier[2],tier[1])
	for y in [0.17,0.27,0.71,0.81]:
		var width := 1.22 if y<0.2 or y>0.8 else 1.0
		M.box(root,"bb7e38",0,y,0,width,0.034,width,0.12)
	M.part(root,"950320",0,0.905,0,0.57,0.035,0.57,0.32)
	for i in 4:
		var side := M.pivot(root,0,0,0)
		side.rotation.y = i*PI/2
		for s in [-1,1]:
			M.box(side,"806046",s*0.354,0.49,0.43,0.082,0.48,0.068)
			M.box(side,M.GOLD,s*0.105,0.57,0.44,0.032,0.32,0.034,0.14).rotation.z = s*0.79
			M.part(side,"980f27",s*0.24,0.825,0.64,0.041,0.11+0.04*s,0.022)
		M.box(side,M.GOLD,0,0.44,0.445,0.035,0.26,0.038)
		M.box(side,"dd1129",0,0.48,0.48,0.112,0.112,0.036,0.64).rotation.z = PI/4
		M.part(side,M.GOLD,0.52,0.968,0.52,0.094,0.071,0.094)
		M.part(side,M.BONE,0.52,1.07,0.52,0.062,0.16,0.062,0.15,true)
		M.part(side,"ff9134",0.52,1.223,0.52,0.034,0.065,0.034,3)
	root.relic = M.pivot(root,0,1.48,0)
	_sculpt(root.relic,title,hue)
	var light := OmniLight3D.new()
	root.add_child(light)
	light.position.y = 1.37
	light.light_color = Color(hue)
	light.light_energy = 1.5
	light.omni_range = 2.3
	root.words = M.pivot(root,0,2.48,0)
	for text in [description,title]:
		var label := Label3D.new()
		root.words.add_child(label)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.text = text
		label.font_size = 57 if text==title else 41
		label.pixel_size = 0.0045
		label.outline_size = 14
		label.outline_modulate = Color("0d0710")
		label.modulate = Color(hue) if text==title else Color("fff3db")
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.width = 680
		label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	root.effect = root.words.get_child(0)
	root.nameplate = root.words.get_child(1)
	return root

static func _sculpt(p:Node3D,title:String,c:String) -> void:
	match title:
		"Rozštěp":
			for s in [-1,1]:
				var blade := M.pivot(p,0.126*s,0,0)
				blade.rotation.z = -s*0.41
				M.part(blade,c,0,0.082,0,0.105,0.222,0.093,1,true)
				M.part(blade,"851333",0,-0.215,0,0.105,0.075,0.093,0.7,true).rotation.z = PI
				M.box(blade,M.GOLD,0,-0.14,0,0.23,0.036,0.19,0.28)
				M.part(blade,M.BONE,0,-0.034,0.08,0.011,0.11,0.012,1.4)
		"Pekelná síra":
			for i in 7:
				var a := i*TAU/7
				var x := 0.145*sin(a)
				var z := 0.145*cos(a)
				M.part(p,"d4320c",x,-0.11,z,0.105,0.135,0.105,0.6)
				M.part(p,c,x,0.046+0.052*sin(i*3),z,0.099,0.2,0.094,1.4,true).rotation.z = 0.41*sin(a)
			M.part(p,"ffdd6a",0,0.087,0,0.156,0.27,0.146,1.8,true)
		"Mráz":
			for i in 6:
				var arm := M.pivot(p,0,0,0)
				arm.rotation.z = TAU*i/6
				M.part(arm,c,0,0.17,0,0.055,0.169,0.055,1.35,true)
				for s in [-1,1]:
					M.part(arm,c,0.046*s,0.18,0,0.035,0.076,0.035,1,true).rotation.z = -0.84*s
			M.part(p,"efffff",0,0,0,0.111,0.111,0.111,1.3)
		"Trn":
			p.rotation.x = 0.16
			M.part(p,c,0,0.01,0,0.1,0.342,0.1,0.7,true)
			for i in 8:
				var branch := M.pivot(p,0,-0.255+0.057*i,0)
				branch.rotation.y = i*2.83
				M.part(branch,"85a02d",0.114,0.043,0,0.065,0.129,0.058,0.6,true).rotation.z = -1.05
		"Upír":
			M.part(p,"6e132c",0,0.126,0,0.276,0.109,0.139)
			for s in [-1,1]:
				M.part(p,c,s*0.154,-0.035,0,0.096,0.19,0.082,0.5,true).rotation.z = PI-s*0.14
				M.part(p,"f30e2e",s*0.13,-0.238,0,0.03,0.065,0.03,1)
				M.part(p,M.BONE,s*0.051,0.04,0.082,0.051,0.081,0.04,0.3)
		"Ozvěna":
			for i in 3:
				var radius := 0.114+0.089*i
				var hoop := M.pivot(p,0,0,0)
				hoop.rotation.y = (i-1)*0.48
				for j in 18:
					var a := TAU*j/18
					M.box(hoop,c,radius*cos(a),radius*sin(a),0,0.026,radius*0.36,0.024,1.36).rotation.z = a
			M.part(p,"fdf2ff",0,0,0,0.067,0.067,0.067,1.6)
		"Sraženina":
			M.part(p,"7f0815",0,0,0,0.23,0.213,0.23)
			for i in 24:
				var y := 1.0-(i+0.5)/12
				var r := sqrt(1-y*y)
				var size := 0.088+0.032*cos(i)
				M.part(p,c if i%3 else "860827",0.207*r*sin(2.4*i),0.21*y,0.207*r*cos(2.4*i),size,size,size,0.52)
		"Žluč":
			M.part(p,c,0,-0.077,0,0.206,0.217,0.206,0.91)
			M.part(p,c,0,0.124,0,0.198,0.215,0.198,0.9,true)
			for i in 5:
				M.part(p,"faffae",0.112*sin(i),-0.177+i*0.058,0.172,0.037,0.037,0.037,1.2)
