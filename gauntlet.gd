extends Node3D

# Hand-local coordinates are in centimetres. The open palm faces +Y and
# the fingers extend along -Z. Each articulated segment is one draw call.
const V = preload("vessels.gd")
const HUES = preload("relics.gd").HUES
const INK = "171728"
const LEATHER = "342638"
const STEEL = "33405b"
const BRASS = "ce8240"
const GOLD = "ffcf75"
const BLUE = "38eaff"

class Forge:
	var st = SurfaceTool.new()

	func _init():
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,colour:String):
		var normal = (c-a).cross(b-a)
		if normal.is_zero_approx():
			normal = (d-a).cross(c-a)
		normal = normal.normalized()
		st.set_normal(normal)
		st.set_color(Color(colour))
		for p in [a,b,c,a,c,d]:
			st.add_vertex(p)

	# Join elliptical cross sections. Each row describes z, width, height,
	# material of the incoming strip, and optional centre displacement.
	func sleeve(rows:Array,sides=12):
		var prev = []
		for row in rows:
			var current = []
			for j in sides:
				var a = TAU*(j+0.5)/sides
				current.append(Vector3(cos(a)*row[1],sin(a)*row[2],row[0])+(row[4] if row.size()>4 else Vector3.ZERO))
			if not prev.is_empty():
				for j in sides:
					face(prev[j-1],prev[j],current[j],current[j-1],row[3])
			prev = current

	func disc(y,r,thick,width,col,start=0.0,span=TAU,count=28):
		for i in count:
			var a = Vector3.RIGHT.rotated(Vector3.UP,start+span*i/count)
			var b = Vector3.RIGHT.rotated(Vector3.UP,start+span*(i+1)/count)
			var h = Vector3(0,y,-11)
			var p = h+a*r
			var q = h+b*r
			face(p,q,h+b*(r+width),h+a*(r+width),col)
			if thick>0:
				p += a*width
				q += b*width
				face(q,p,p-Vector3.UP*thick,q-Vector3.UP*thick,col)

	func mesh(parent:Node3D,unlit=false):
		var mat = StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.roughness = 0.37
		mat.metallic = 0.17
		if unlit:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		st.set_material(mat)
		st.index()
		var node = MeshInstance3D.new()
		node.mesh = st.commit()
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)
		return node

var digits := []
var focus := Node3D.new()
var jewel:Node3D
var orbit := Node3D.new()
var chips := []
var accent:String
var flare:MeshInstance3D
var inlays := 0

func build(cam,role):
	name = "Lumen"
	cam.add_child(self)
	accent = V.COLORS[role]
	var coat = V.COATS[role]
	var hand = Forge.new()
	hand.sleeve([
		[78,19,17,INK,Vector3(12,-29,0)],[41,14.4,12.5,coat,Vector3(5,-9,0)],
		[38,14.5,12.6,LEATHER,Vector3(4.5,-8,0)],[37,15,13,BRASS,Vector3(4.5,-8,0)],
		[36.5,15,13,GOLD,Vector3(4.5,-8,0)],[34,14.8,12.8,BRASS,Vector3(4,-7.5,0)],
		[33,14,12,GOLD,Vector3(4,-7.5,0)],[31,13.7,11.8,INK,Vector3(4,-7,0)],
		[29,13.5,11.5,STEEL,Vector3(3.5,-6.5,0)],[28,13.5,11.5,BRASS,Vector3(3.3,-6.25,0)],
		[22,12.45,10.4,STEEL,Vector3(2.4,-4.75,0)],[20,12.25,10.2,INK,Vector3(2.2,-4.25,0)],
		[19,12,10,GOLD,Vector3(2,-4,0)],
		[17,12,10,BRASS,Vector3(2,-3,0)],[15,11,9,INK,Vector3(1,-2,0)],
		[13,10.8,9,coat],[11,10.4,9,coat],[10,10.5,8.7,BRASS],
		[9.7,11,9,GOLD],[8.6,11,9,BRASS],[8.1,10.4,8.7,"7e482c"],
		[7.7,10.2,8.4,INK],[3.3,9.3,8.15,coat],[3,9.35,8.22,GOLD],
		[2.3,9.8,8.5,BRASS],[1.9,9.9,8.6,GOLD],[0.8,9.85,8.5,BRASS],
		[0.4,8.7,7.5,INK],[0,8.7,7.5,STEEL],[-1.8,8.4,7,LEATHER],
		[-6,10.3,6.3,INK],[-13,12.4,5.9,LEATHER],[-17,12.2,5.2,STEEL],
		[-18,12,5,GOLD],[-20,11.9,4.4,BRASS],[-21.5,10,3.8,INK],[-22,0,0,LEATHER]],16)
	# Wrist inlay, alternating brass and coloured enamel.
	for j in range(-4,5):
		var axis = Vector3.UP.rotated(Vector3.FORWARD,j*0.32)
		var across = axis.cross(Vector3.BACK)
		var p = axis*Vector3(10.2,8.7,0)+Vector3.BACK*5.8
		for i in 2:
			var length = 2.45 if not i else 1.53
			var breadth = 1.45 if not i else 0.83
			hand.face(p+across*breadth,p+Vector3.BACK*length,p-across*breadth,p-Vector3.BACK*length,GOLD if not i else (accent if j%2==0 else INK))
			p += axis*0.13
	# Raised kites follow the taper of the forearm plate.
	for j in range(-4,3):
		var axis = Vector3.UP.rotated(Vector3.FORWARD,j*PI/8)
		var across = axis.cross(Vector3.BACK)
		var along = Vector3(0.15,-0.25,1)+axis*0.15
		var p = axis*Vector3(13.1,11,0)+Vector3(2.9,-5.5,25)
		var tall = j==-2
		for i in 3:
			var length = (5.8 if tall else 2.45)*[1.0,0.82,0.54][i]
			var width = (2.7 if tall else 1.4)*[1.0,0.77,0.38][i]
			var a = p+across*width
			var b = p+along*length
			var c = p-across*width
			var d = p-along*length
			var edge = [GOLD,INK,BLUE if tall else BRASS][i]
			hand.face(a,b,c,d,edge)
			p += axis*0.1
	hand.disc(7.05,0,2.0,7.95,BRASS)
	hand.disc(7.25,0,0.2,7.75,GOLD)
	hand.disc(7.38,0,0.1,7.1,INK)
	hand.disc(7.49,0,0.1,4.3,STEEL)
	hand.disc(7.6,3.1,0,0.38,BLUE)
	for i in 8:
		hand.disc(7.63,5.1,0,1.3,accent,i*PI/4,0.45,3)
	hand.mesh(self)
	for i in 5:
		digit(i)
	add_child(focus)
	focus.name = "Emitter"
	jewel = shard(focus,BLUE)
	add_child(orbit)
	flare = MeshInstance3D.new()
	flare.mesh = QuadMesh.new()
	flare.mesh.size = Vector2.ONE*36
	var shader = Shader.new()
	shader.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.0),
	vec4(INV_VIEW_MATRIX[1].xyz*length(MODEL_MATRIX[1].xyz),0.0),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	float r=length(UV-vec2(0.5))*2.0;
	ALBEDO=vec3(0.02,0.79,1.0);
	ALPHA=0.68*pow(max(0.0,1.0-r),2.3);
}"""
	var material = ShaderMaterial.new()
	material.shader = shader
	flare.material_override = material
	focus.add_child(flare)
	pose(0.0,0.0,0.0,0.0,0.0,cam.fov,1.0)

func digit(i):
	var thumb = i==4
	var base = Node3D.new()
	add_child(base)
	base.position = Vector3(9.1,-0.6,-7.0) if thumb else Vector3((i-1.5)*5.75,-0.25,-19.35+absf(i-1.6)*0.8)
	var parent = base
	var joints = []
	var lengths = [[7.4,5.2,4.4],[9.1,6.3,5.0],[10.4,6.8,5.3],[9.5,6.1,4.9],[8.1,7.3,5.1]][i]
	for k in 3:
		var seg = Forge.new()
		var d = lengths[k]
		var r = (3.85 if thumb else (2.47 if i==0 else 2.78))*(1-0.09*k)
		seg.sleeve([[r*0.84,0,0,INK],[r*0.44,r*0.91,r*0.91,INK],[0,r,r,STEEL],
			[-d*0.18,r,r,INK],[-d*0.25,r*1.04,r*1.04,GOLD],[-d*0.34,r*1.04,r*1.04,BRASS],
			[-d*0.4,r*0.97,r*0.97,GOLD],[-d*0.78,r*0.92,r*0.92,BRASS if k==2 else STEEL],
			[-d*0.84,r*0.9,r*0.9,GOLD],[-d,r*0.75,r*0.75,"794932" if k==2 else INK],
			[-d-0.77,r*0.49,r*0.49,BRASS if k==2 else INK],[-d-1.08,0,0,GOLD if k==2 else INK]],10)
		var hinge = Node3D.new()
		parent.add_child(hinge)
		hinge.position.z = 0.0 if k==0 else -lengths[k-1]
		seg.mesh(hinge)
		joints.append(hinge)
		parent = hinge
	digits.append(joints)

func shard(parent,colour):
	var gem = Forge.new()
	var hue = Color(colour)
	var tints = [hue.lightened(0.87),hue.lightened(0.3),hue,hue.darkened(0.3),hue.darkened(0.54)]
	var top = Vector3.UP*8.6
	var bottom = Vector3.DOWN*7.7
	for i in 6:
		var a = Vector3.RIGHT.rotated(Vector3.UP,i*TAU/6)
		var b = Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/6)
		var x = a*4.55+Vector3.UP*1.5
		var y = b*4.55+Vector3.UP*1.5
		var p = a*3.9-Vector3.UP*2.35
		var q = b*3.9-Vector3.UP*2.35
		gem.face(x,y,top,top,tints[i%3].to_html(false))
		gem.face(x,p,q,y,tints[1+i%4].to_html(false))
		gem.face(p,bottom,bottom,q,tints[2+i%3].to_html(false))
	return gem.mesh(parent,true)

func attune(item):
	# A fixed number of orbiting stones limits cost even with a full Lab loadout.
	var i = inlays%5
	if i<chips.size():
		chips[i].free()
		chips[i] = shard(orbit,HUES.get(item,GOLD))
	else:
		chips.append(shard(orbit,HUES.get(item,GOLD)))
	chips[i].scale = Vector3.ONE*0.22
	inlays += 1

func pose(t,bob,wrist,kick,inspect,fov,flash):
	var view = tan(deg_to_rad(fov)*0.5)/tan(deg_to_rad(77.0)*0.5)
	var size = clampf(view,0.76,1.27)
	scale = Vector3.ONE*0.0093*size
	position = Vector3((0.354+0.005*sin(bob*0.5)-0.055*inspect-0.027*wrist)*view,(-0.334+0.005*cos(bob)+0.005*sin(t*2)+0.031*inspect+0.012*wrist)*view,-0.586+kick*0.024)
	rotation = Vector3(-0.105+0.07*wrist+kick*0.072,0.363+0.055*inspect,0.16-0.16*wrist-0.38*inspect)
	for i in 5:
		var joints = digits[i]
		var curl = 0.085*sin(t*1.7+i*0.43)-wrist*0.21+kick*0.14
		joints[0].rotation = Vector3(0.27+curl,0.35-i*0.234,0.0)
		joints[1].rotation.x = 0.51+curl
		joints[2].rotation.x = 0.44+curl
		if i==4:
			joints[0].rotation = Vector3(0.43+curl,-0.99,-0.15)
			joints[1].rotation = Vector3(0.48+curl,0.44,0)
			joints[2].rotation = Vector3(0.55+curl,0.24,0)
	focus.position = Vector3(0.0,20.6+0.95*sin(t*2.7)+wrist*1.75,-12.1-wrist*2.6)
	jewel.rotation = Vector3(0.05*cos(t*2.7),t*1.6,-0.08)
	jewel.scale = Vector3.ONE*(1.0+0.03*sin(t*3)-kick*0.22)
	flare.scale = Vector3.ONE*(1+0.66*kick*flash)
	orbit.position = focus.position
	orbit.rotation.y = -1.6*t
	for i in chips.size():
		var a = TAU*i/chips.size()
		chips[i].position = Vector3(9*cos(a),1.9*sin(a+t*3),9*sin(a))
