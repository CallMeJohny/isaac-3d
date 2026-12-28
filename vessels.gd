extends RefCounted

const M = preload("models.gd")
const NAMES = ["Penitent","Ravager","Warden","Cantor","Veil","Falconer","Wayfinder","Conduit","Lucid"]
const COLORS = ["ffc36a","ff523e","82dcff","cf96ff","69ffcc","ffab61","aaff7c","77e7ff","f9dafa"]
const COATS = ["6c172e","442433","254661","493263","153d44","743822","35533d","553661","7585a1"]
const HP = [10,7,9,8,7,8,8,7,9]
const POWER = [3.0,2.7,4.6,2.7,2.85,3.35,3.1,2.85,3.45]
const DELAY = [0.22,0.16,0.29,0.24,0.19,0.26,0.23,0.21,0.27]
const SPEED = [6.6,8.1,5.9,6.45,7.6,7.0,7.5,6.8,6.35]
const START = ["Thorn","Leech","Frost","Echo","Ricochet","Red Lens","Lodestone","Chain","Pulse Pearl"]
const SKILL = ["Penance","Frenzy","Reprisal","Still song","Mist step","Hunt","True north","Discharge","Awaken"]
const HELP = ["Fire a piercing lance through a line of enemies.","Unleash a close-range fan of seven shots.",
	"Reflect incoming shots for two seconds.","Stop enemies and their fire for two seconds.",
	"Dash through danger in your movement direction.","Release three darts that track exposed targets.",
	"Send eight piercing needles out in a circle.","Shock and slow nearby enemies for two seconds.",
	"Turn up to eight hostile shots into seeking stars."]
const REST = [6,5,8,10,4,6,6,8,9]
const INK = "15111e"
const IVORY = "eedabc"
const GOLD = "c48c4f"

static func portrait(i):
	var root = Node3D.new()
	var cloak = COATS[i]
	var c = COLORS[i]
	var torso = M.pivot(root,0,0,0)
	var head = M.pivot(torso,0,1.14,0)
	var width = [1.0,1.03,1.18,0.92,0.88,0.97,1.05,0.92,0.98][i]
	torso.scale.x = width
	M.part(torso,INK,0,0.56,0,0.32,0.43,0.235)
	for s in [-1,1]:
		M.part(torso,"241b27",s*0.17,0.17,0.065,0.135,0.15,0.2)
		M.part(torso,cloak,s*0.32,0.52,0,0.119,0.222,0.144).rotation.z = s*0.28
		M.part(torso,INK,s*0.36,0.38,0.12,0.111,0.126,0.14)
		for j in 3:
			M.part(torso,GOLD if j==1 else cloak,s*(0.15+j*0.066),0.418,-0.01,0.12,0.35,0.24,0,true).rotation.z = s*0.3
		M.box(torso,GOLD,s*0.135,0.492,0.214,0.024,0.46,0.04,0.14).rotation.z = -s*0.38
	for j in 3:
		M.part(torso,cloak,0,0.736+j*0.06,0.02,0.39-j*0.018,0.105,0.29)
	M.box(torso,GOLD,0,0.67,0.33,0.145,0.145,0.042).rotation.z = PI/4
	M.box(torso,c,0,0.67,0.36,0.084,0.084,0.04,1).rotation.z = PI/4
	M.part(head,cloak,0,0,-0.037,0.445,0.452,0.395)
	M.part(head,INK,0,-0.02,0.082,0.403,0.389,0.364)
	for s in [-1,1]:
		M.part(head,c,s*0.14,0,0.421,0.067,0.087,0.029,1.6).rotation.z = s*0.32
		M.part(head,"fffbea",s*0.14,0,0.446,0.024,0.063,0.012,1.25)
		match i:
			0: # Ivory votive mask, wax drips and crown of thorns
				M.part(head,IVORY,s*0.205,0.122,0.29,0.202,0.177,0.137).rotation.z = s*0.26
				M.part(head,IVORY,s*0.24,-0.114,0.302,0.087,0.206,0.081).rotation.z = -s*0.41
				for j in 4:
					M.part(head,GOLD,s*(0.08+j*0.088),0.336-j*0.03,0.23,0.038,0.102,0.036,0.2,true).rotation.z = -s*0.75
					M.part(head,IVORY,s*(0.048+j*0.052),-0.18,0.386-j*0.018,0.033,0.118-j*0.012,0.034)
			1: # Curled horns and split lower jaw
				for j in 11:
					var a = j*0.205
					var r = 0.132-j*0.011
					M.part(head,"973b33" if j%3==0 else "492733",s*(0.315+sin(a)*0.208),0.095+0.29*(1-cos(a)),0.04+j*0.019,r,r*1.1,r)
				for j in 4:
					M.part(head,IVORY,s*(0.064+j*0.069),-0.19,0.395-j*0.026,0.05,0.087+j*0.013,0.058,0,true).rotation.z = -s*0.22
				M.part(head,"ae3738",s*0.182,0.102,0.374,0.236,0.081,0.072).rotation.z = s*0.36
				M.part(torso,IVORY,s*0.433,0.7,0,0.082,0.19,0.081,0,true).rotation.z = -s
			2: # Closed helm and articulated pauldrons
				for j in 3:
					M.part(torso,"3c5a75",s*(0.37+j*0.033),0.675-j*0.08,0.058,0.195,0.105,0.207)
					M.box(head,"5b7182",s*(0.08+j*0.108),-0.157,0.417-j*0.042,0.082,0.305-j*0.035,0.063)
				M.box(head,GOLD,s*0.17,0.089,0.421,0.37,0.065,0.075).rotation.z = s*0.16
				M.part(head,"48718b",s*0.145,0.171,0.237,0.275,0.236,0.19)
				M.part(head,c,s*0.37,0.25,0.078,0.078,0.249,0.097,0.52,true).rotation.z = -s*0.32
			3: # Organ pipes and a golden choral grille
				for j in 4:
					var h = 0.36-j*0.049
					var x = s*(0.395+j*0.064)
					M.box(head,GOLD,x,0.023,0,0.054,h*2,0.11)
					M.box(head,c,x,h,0,0.047,0.043,0.09,1.6)
					M.box(head,GOLD,s*(0.039+j*0.07),-0.173,0.408-j*0.017,0.039,0.242-j*0.035,0.047)
				M.part(head,IVORY,s*0.17,0.184,0.335,0.165,0.092,0.077).rotation.z = -s*0.67
			4: # A pointed hood and long, floating strips of silk
				for j in 3:
					M.part(head,cloak,s*(0.298+j*0.044),-0.155,0.193-j*0.05,0.1,0.447+j*0.061,0.123,0,true).rotation.z = s*0.15
					M.box(head,c,s*(0.338+j*0.055),-0.506-j*0.052,0.214-j*0.05,0.075,0.075,0.028,0.65).rotation.z = PI/4
					M.part(head,cloak,0,-0.123-j*0.066,0.322-j*0.027,0.33-j*0.039,0.098,0.123).rotation.z = s*0.16
			6: # A brass compass hood with a pair of long sighting pins.
				for j in 6:
					var a = j*PI/6
					M.box(head,GOLD,s*0.405*sin(a),0.405*cos(a),0.23,0.055,0.151,0.066).rotation.z = -s*a
				M.part(head,c,0.45*s,0.03,0.11,0.073,0.19,0.068,0.8,true).rotation.z = -s*PI/2
				M.box(torso,"52854c",0.31*s,0.55,0.22,0.147,0.36,0.12).rotation.z = -s*0.5
			7: # Twin arcs of exposed neural filaments.
				for j in 5:
					var x = s*(0.14+0.067*j)
					var y = 0.53-0.048*j
					M.box(head,"a79bcf",x,y-0.16,0,0.034,0.35,0.04).rotation.z = -s*0.26
					M.part(head,c,x+0.05*s,y,0,0.064,0.064,0.064,1.3)
					M.box(head,c,x,-0.13-j*0.014,0.408-j*0.038,0.021,0.17,0.023,1.05)
			8: # A porcelain crescent and silver mantle.
				for j in 9:
					var a = j*0.254
					var r = 0.106-0.01*j
					M.part(head,IVORY,s*(0.15+sin(a)*0.34),0.036+0.436*cos(a),0.22,r,r+0.031,r,0.35)
				M.part(torso,"cbd7dc",s*0.36,0.71,0.04,0.211,0.145,0.245)
				M.part(head,c,0.27*s,-0.17,0.35,0.038,0.105,0.042,0.96,true)
			5: # Feathered ruff
				for j in 5:
					M.part(head,IVORY if j%2==0 else GOLD,s*(0.273+j*0.074),0.192-j*0.076,0.08,0.09,0.307,0.12,0,true).rotation.z = -s*(0.36+j*0.31)
				M.part(head,IVORY,s*0.193,0.111,0.338,0.214,0.104,0.107).rotation.z = s*0.33
	if i==5:
		M.part(head,"dc8d38",0,-0.082,0.479,0.119,0.189,0.164,0,true).rotation.x = 2.67
	elif i==4:
		M.part(head,cloak,0,0.286,0,0.405,0.339,0.345,0,true).rotation.z = -0.29
	elif i==2:
		M.box(head,GOLD,0,0.057,0.443,0.071,0.652,0.065)
	else:
		M.box(head,GOLD,0,0.201,0.421,0.145,0.145,0.043).rotation.z = PI/4
		M.box(head,c,0,0.201,0.451,0.083,0.083,0.04,0.9).rotation.z = PI/4
	return root

static func activate(g):
	if g.skill_left>0:
		return
	g.skill_left = REST[g.role]
	g.score.effect("active")
	if "Ward Bell" in g.items:
		g.reflect = maxf(1.0,g.reflect)
	match g.role:
		0: g.special_shot(0,2.6,{"lance":true})
		1:
			for j in range(-3,4):
				g.special_shot(j*0.109,0.84,{})
		2: g.reflect = maxf(g.reflect,2.0)
		3: g.sun_time = maxf(g.sun_time,2.0)
		4:
			g.dash = 0.21
			g.guard = maxf(g.guard,0.4)
			if g.flight:
				var direction: Vector3 = g.cam.basis.x*g.axis(KEY_D,KEY_A)-g.cam.basis.z*g.axis(KEY_W,KEY_S)
				direction.y += g.axis(KEY_SPACE,KEY_CTRL)
				g.rush = direction.normalized() if direction else -g.cam.basis.z
			else:
				g.rush = Vector3(g.axis(KEY_D,KEY_A),0,g.axis(KEY_S,KEY_W)).normalized().rotated(Vector3.UP,g.cam.rotation.y)
				if not g.rush:
					g.rush = Vector3.FORWARD.rotated(Vector3.UP,g.cam.rotation.y)
		5:
			for j in [-1,0,1]:
				g.special_shot(j*0.14,1.05,{"seek":true})
		6:
			for i in 8:
				var v = Vector3.FORWARD.rotated(Vector3.UP,g.cam.rotation.y+i*TAU/8)
				if g.flight:
					v = -g.cam.basis.z.rotated(g.cam.basis.y,i*TAU/8)
				g.launch(g.cam.position-Vector3.UP*0.27,v*27,1.55,{"lance":true})
		7:
			var feet = g.cam.position if g.flight else g.cam.position*Vector3(1,0,1)
			g.spark(feet,Color("79dcff"),6.0)
			for foe in g.foes:
				var center = g.flight.core if g.flight else foe.node.position
				if foe.vulnerable and feet.distance_to(center)<=(38 if g.flight else 6):
					g.wound(foe,3.0*g.power())
					foe.slow = maxf(2.0,foe.slow)
		8:
			g.guard = maxf(g.guard,0.65)
			for s in g.shots.duplicate().slice(0,8):
				g.launch(s.node.position,-s.v.normalized()*24,1.25,{"seek":true})
				s.node.queue_free()
				g.shots.erase(s)
