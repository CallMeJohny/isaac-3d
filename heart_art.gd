extends RefCounted

# Body, rim, reflected light. The silhouettes also identify these pickups
# without relying on colour: twin, flame, horns, crown and winged halo.
const PALETTE := {
	"Heart":["d82c47","710e29","ffbc73"],
	"Double Heart":["d82c47","710e29","ffbc73"],
	"Soul Heart":["55dcff","2154ad","efffff"],
	"Black Heart":["362557","100d25","ce8fff"],
	"Golden Heart":["ffc34e","ae540e","fff2bd"],
	"Eternal Heart":["ffe8ec","bb7389","ffffef"]
}
const WHITE := Color("fffde6")
const GOLD := Color("ffcb58")
const SHADOW := Color("a75717")
static var models := {}
static var polish:ShaderMaterial

static func build(drop:Node3D,kind:String) -> void:
	if not models.has(kind):
		var jewel := Jewel.new()
		jewel.cut(kind)
		jewel.st.index()
		models[kind] = jewel.st.commit()
	if not polish:
		# A stable key light keeps the colours distinct under different room
		# lights. The facets catch narrow reflections as the drop turns.
		var shader := Shader.new()
		shader.code = """shader_type spatial;
render_mode unshaded,cull_disabled;
void fragment() {
	vec3 n=normalize(NORMAL);
	if (dot(n,VIEW)<0.) n=-n;
	vec3 l=normalize(vec3(-0.49,0.6,0.68));
	float lit=0.76+0.29*dot(l,n);
	float spec=pow(max(0.,dot(n,normalize(l+VIEW))),60.);
	ALBEDO=COLOR.rgb*lit+vec3(1.,0.93,0.89)*spec*0.41;
}"""
		polish = ShaderMaterial.new()
		polish.shader = shader
	var model := MeshInstance3D.new()
	model.name = "Gem"
	model.mesh = models[kind]
	model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.material_override = polish
	drop.add_child(model)

class Jewel:
	var st := SurfaceTool.new()

	func _init():
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func tri(a:Vector3,b:Vector3,c:Vector3,color:Color):
		st.set_normal((c-a).cross(b-a).normalized())
		st.set_color(color)
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)

	func quad(a,b,c,d,col):
		tri(a,b,c,col)
		tri(a,c,d,col)

	func cut(kind:String):
		var colors:Array = PALETTE[kind]
		var base := Color(colors[0])
		var edge := Color(colors[1])
		var light := Color(colors[2])
		if kind=="Double Heart":
			heart(Vector3(-0.177,0.065,-0.07),0.77,0.15,base,edge,light)
			heart(Vector3(0.164,-0.064,0.055),0.79,-0.13,base,edge,light)
			return
		heart(Vector3.ZERO,1.0,0.0,base,edge,light)
		match kind:
			"Soul Heart":
				# Broken blue tongues rising from a pale central ember.
				for s in [-1,1]:
					var v := Vector3(s,1,1)
					blade(v*Vector3(0.06,0.14,0),v*Vector3(0.13,0.43,0),0.081,base,edge)
					blade(v*Vector3(0.24,0.05,0),v*Vector3(0.37,0.31,0),0.064,light,base)
				blade(Vector3(0,0.11,0),Vector3(-0.052,0.53,0),0.103,light,base)
				blade(Vector3(0,-0.17,0.186),Vector3(0,0.17,0.186),0.09,light,Color("98faff"))
				blade(Vector3(0,-0.07,0.228),Vector3(0,0.082,0.228),0.035,base,edge)
			"Black Heart":
				for s in [-1,1]:
					var v := Vector3(s,1,1)
					blade(v*Vector3(0.14,0.14,0),v*Vector3(0.38,0.42,0.04),0.108,base,edge)
					blade(v*Vector3(0.23,0.22,0.08),v*Vector3(0.38,0.42,0.04),0.022,light,base)
				var path := [Vector3(-0.025,0.152,0.139),Vector3(0.0,0.105,0.18),
					Vector3(0.062,0.052,0.185),Vector3(-0.055,-0.034,0.186),
					Vector3(0.029,-0.098,0.184),Vector3(0.0,-0.168,0.169),Vector3(-0.016,-0.246,0.127)]
				for i in range(1,path.size()):
					var a:Vector3 = path[i-1]
					var b:Vector3 = path[i]
					var w := Vector3.RIGHT*0.022
					var end := w*0.06 if i==path.size()-1 else w
					quad(a-w,a+w,b+end,b-end,light)
			"Golden Heart":
				var y := 0.254
				quad(Vector3(-0.17,y,0.091),Vector3(0.17,y,0.091),Vector3(0.15,0.19,0.1),Vector3(-0.15,0.19,0.1),SHADOW)
				for i in [-1,0,1]:
					var x:float = i*0.111
					var tip := Vector3(x*1.73,0.454-absf(x)*0.41,0.01)
					var mid := Vector3(x,y,0.13)
					tri(Vector3(x-0.084,y,0.09),mid,tip,light)
					tri(mid,Vector3(x+0.084,y,0.09),tip,GOLD)
				quad(Vector3(-0.164,0.249,0.14),Vector3(0.164,0.249,0.14),
					Vector3(0.16,0.23,0.14),Vector3(-0.16,0.23,0.14),GOLD)
				blade(Vector3(0,-0.16,0.184),Vector3(0,0.144,0.184),0.116,SHADOW,WHITE)
				blade(Vector3(0,-0.103,0.232),Vector3(0,0.104,0.232),0.07,WHITE,GOLD)
			"Eternal Heart":
				for s in [-1,1]:
					for i in 3:
						blade(Vector3(s*0.18,-i*0.045,0),Vector3(s*(0.555-0.043*i),0.213-0.152*i,-0.04),0.078,WHITE,Color("ffcca9"))
				for i in 28:
					var a := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/28)
					var b := Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/28)
					var top := Vector3(0,0.394,0)
					var low := top-Vector3.UP*0.032
					quad(top+a*0.24,top+b*0.24,top+b*0.196,top+a*0.196,WHITE)
					quad(top+a*0.24,top+b*0.24,low+b*0.24,low+a*0.24,GOLD)
				blade(Vector3(0,-0.17,0.189),Vector3(0,0.145,0.189),0.047,GOLD,edge)
				blade(Vector3(-0.118,0.02,0.187),Vector3(0.118,0.02,0.187),0.035,GOLD,edge)

	func blade(a:Vector3,b:Vector3,width:float,col:Color,shade:Color):
		var side := (b-a).cross(Vector3.BACK).normalized()*width
		var m := a.lerp(b,0.44)
		var ridge := m+Vector3.BACK*width*0.38
		quad(a,m+side,b,ridge,col)
		quad(a,ridge,b,m-side,shade)

	func heart(at:Vector3,size:float,tilt:float,col:Color,edge:Color,light:Color):
		var basis := Basis(Vector3.BACK,tilt).scaled(Vector3.ONE*size)
		var prev := []
		for band in [Vector2(0,-0.142),Vector2(0.83,-0.11),Vector2(1.0,-0.024),
			Vector2(1.0,0.027),Vector2(0.84,0.106),Vector2(0.55,0.164),Vector2(0,0.175)]:
			var row := []
			for j in 28:
				var a := TAU*j/28
				var x := 16.0*pow(sin(a),3)
				var y := 13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a)+2.5
				row.append(at+basis*Vector3(x*band.x*0.021,y*band.x*0.021,band.y))
			if not prev.is_empty():
				for j in row.size():
					var h:float = (row[j].y-at.y)/size
					var tint := edge.lerp(col,smoothstep(-0.33,0.12,h)*0.69+0.31)
					if band.y<=0.03:
						tint = edge
					elif band.y<0.14:
						tint = tint.lerp(light,0.13 if j%3 else 0.28)
					elif band.x==0:
						tint = col.lerp(light,0.055)
					if band.x==0:
						tri(prev[j-1],prev[j],row[j],tint)
					elif band.y<0:
						tri(prev[j-1],row[j-1],row[j],tint)
						if band.x==1:
							tri(prev[j-1],row[j],prev[j],tint)
					else:
						quad(prev[j-1],row[j-1],row[j],prev[j],tint)
			prev = row
		blade(at+basis*Vector3(-0.217,0.087,0.166),at+basis*Vector3(-0.131,0.209,0.168),0.034*size,WHITE,light)
		blade(at+basis*Vector3(-0.242,0.042,0.15),at+basis*Vector3(-0.222,0.079,0.166),0.015*size,light,WHITE)
