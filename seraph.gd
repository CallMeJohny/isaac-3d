extends Node3D

# The Last Custodian. Geometry is authored in metres, facing +Z. One shared
# shader and a single indexed mesh per moving part, including all its inlays.
const NIGHT := Color("11152e")
const BLUE := Color("27325a")
const IRON := Color("526087")
const SHADE := Color("91603e")
const GOLD := Color("e6a959")
const LIGHT := Color("ffe4a3")
const BONE := Color("fff3db")
const ASH := Color("afabb8")
const RED := Color("ff3749",0.0)
const FIRE := Color("ff8751",0.0)
const HOT := Color("fff1a7",0.0)
const CORE := Vector3(0,7,0)
const FACE := Vector3(0,16.3,1.3)

var wings := []
var gears := []
var masks := []
var crowns := []
var iris:MeshInstance3D
var pupil:MeshInstance3D
var glow := ShaderMaterial.new()
var material := ShaderMaterial.new()

class Cast:
	var tool := SurfaceTool.new()

	func _init():
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)

	func tri(a:Vector3,b:Vector3,c:Vector3,col:Color):
		var n := (c-a).cross(b-a)
		if n.is_zero_approx():
			return
		tool.set_normal(n.normalized())
		tool.set_color(col)
		tool.add_vertex(a)
		tool.add_vertex(b)
		tool.add_vertex(c)

	func quad(a,b,c,d,col):
		tri(a,b,c,col)
		tri(a,c,d,col)

	func bar(a:Vector3,b:Vector3,r:float,col:Color,end:=-1.0):
		var axis := a.direction_to(b)
		var u := axis.cross(Vector3.BACK if absf(axis.z)<0.95 else Vector3.UP).normalized()
		var v := axis.cross(u)
		var prev := u
		var tip := r if end<0.0 else end
		for i in range(1,7):
			var angle := i*TAU/6
			var p := u*cos(angle)+v*sin(angle)
			quad(a+prev*r,b+prev*tip,b+p*tip,a+p*r,col)
			tri(a,a+prev*r,a+p*r,col)
			tri(b,b+p*tip,b+prev*tip,col)
			prev = p

	func egg(center:Vector3,size:Vector3,col:Color,steps:=16):
		var prev := []
		for j in 9:
			var a := PI*(j/8.0-0.5)
			var row := []
			for i in steps:
				var p := TAU*i/steps
				row.append(center+size*Vector3(cos(p)*cos(a),sin(a),sin(p)*cos(a)))
			if j:
				for i in steps:
					quad(prev[i-1],prev[i],row[i],row[i-1],col)
			prev = row

	func arc(radius:float,width:float,col:Color,start:=0.0,span:=TAU,z:=0.0,count:=48):
		var origin := Vector3.BACK*z
		for i in count:
			var a := Vector3.RIGHT.rotated(Vector3.BACK,start+span*i/count)
			var b := Vector3.RIGHT.rotated(Vector3.BACK,start+span*(i+1)/count)
			var p := origin+a*radius
			var q := origin+b*radius
			quad(p,q,q-b*width,p-a*width,col)
			quad(p,p+Vector3.FORWARD*0.24,q+Vector3.FORWARD*0.24,q,col.darkened(0.35))

	# Four-sided folded lancet with a raised central spine.
	func blade(a:Vector3,b:Vector3,width:float,col:Color,edge:Color):
		var side := (b-a).cross(Vector3.BACK).normalized()*width
		var m := a.lerp(b,0.42)
		var ridge := m+Vector3.BACK*width*0.43
		var back := m-Vector3.BACK*width*0.46
		quad(a,m+side,b,ridge,col)
		quad(a,ridge,b,m-side,edge)
		quad(a,back,b,m+side,edge)
		quad(a,m-side,b,back,col.darkened(0.32))

	func finish(parent:Node3D,paint:Material,at:Vector3) -> MeshInstance3D:
		tool.set_material(paint)
		tool.index()
		var node := MeshInstance3D.new()
		node.mesh = tool.commit()
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)
		node.position = at
		return node

func build():
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float charge;
void fragment() {
	vec3 n=normalize(NORMAL);
	if(dot(n,VIEW)<0.0) n=-n;
	vec3 key=normalize(vec3(-0.4,0.8,0.62));
	float light=clamp(dot(n,key)*0.46+0.58,0.22,1.0);
	float glint=pow(max(0.0,dot(n,normalize(key+VIEW))),24.0);
	float rim=pow(1.0-max(0.0,dot(n,VIEW)),3.0);
	vec3 lit=COLOR.rgb*mix(vec3(0.21,0.29,0.51),vec3(1.1,1.04,0.97),light);
	lit+=vec3(1.0,0.81,0.57)*glint*0.25+vec3(0.39,0.09,0.055)*rim;
	ALBEDO=mix(COLOR.rgb*(1.06+0.55*charge),lit,COLOR.a);
	EMISSION=COLOR.rgb*(1.0-COLOR.a)*(0.23+charge*0.4);
}"""
	material.shader = shader
	_body()
	_eye()
	_mask()
	_halos()
	for tier in 3:
		_wing(tier)
	pose(0.0,1,0.0)

func _body():
	var frame := Cast.new()
	frame.egg(Vector3(0,9,-1),Vector3(6.6,6.6,3.8),NIGHT)
	frame.egg(FACE+Vector3.FORWARD,Vector3(3.2,3.6,2.4),BLUE)
	frame.bar(Vector3(0,13,0),Vector3(0,20,0),2.6,NIGHT,1.9)
	# The forehead seal is revealed as the two porcelain halves pull apart.
	var seal := FACE+Vector3.BACK*2.08
	frame.blade(seal+Vector3.UP*2.65,seal+Vector3.DOWN*2.67,1.04,GOLD,SHADE)
	frame.blade(seal+Vector3(0,2.4,0.22),seal+Vector3(0,-2.36,0.22),0.73,RED,FIRE)
	frame.blade(seal+Vector3(0,1.49,0.51),seal+Vector3(0,-1.7,0.51),0.29,HOT,FIRE)
	for s in [-1,1]:
		var reflect := Vector3(s,1,1)
		frame.bar(reflect*Vector3(2,12,-1),reflect*Vector3(7,11,-1),1.9,SHADE,1.2)
		for j in 5:
			var outer := reflect*Vector3(5.1+j*0.52,10.8-j*0.66,-0.5)
			frame.blade(outer,reflect*Vector3(3.6+j*1.6,0.1+j*0.65,-2-j*0.6),1.3,BLUE,IRON)
		# Scalloped armoured ribs stop before reaching the luminous iris.
		for j in 4:
			var y := 11.6-j*2.35
			var a := reflect*Vector3(6.25,y-0.35,-0.2)
			var b := reflect*Vector3(6.8-absf(j-1.5)*0.75,y,1.8)
			var c := reflect*Vector3(4.0-absf(j-1.5)*0.48,y-1.6,4.35)
			frame.bar(a,b,0.78,SHADE,0.64)
			frame.blade(b,c,1.05,BONE,ASH)
			frame.bar(b+Vector3.BACK*0.32,c,0.17,GOLD,0.04)
		frame.blade(reflect*Vector3(1.35,6.4,2),reflect*Vector3(2.4,0.5,2.7),1.46,ASH,BLUE)
		frame.blade(reflect*Vector3(3.2,12.4,0.3),reflect*Vector3(7.4,18.3,-1.7),1.45,GOLD,SHADE)
		frame.blade(reflect*Vector3(2.4,12.2,0.5),reflect*Vector3(4.7,19.5,-0.6),0.87,BONE,ASH)
	frame.blade(Vector3(0,6,2),Vector3(0,0,3),1.72,GOLD,SHADE)
	frame.blade(Vector3(0,4,3.1),Vector3(0,0.85,3.15),0.49,RED,FIRE)
	frame.finish(self,material,Vector3.ZERO)

func _eye():
	var shell := Cast.new()
	shell.egg(Vector3(0,0,0.7),Vector3(5.25,5.25,3.75),NIGHT,24)
	shell.arc(5.15,0.44,GOLD,0,TAU,3.0)
	shell.arc(4.82,0.19,RED,0,TAU,3.1)
	shell.arc(3.89,0.2,GOLD,0,TAU,3.92)
	for i in 12:
		var ray := Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/12)
		var tangent := ray.cross(Vector3.BACK)
		var p := ray*2.4+Vector3.BACK*4.4
		for j in 4:
			var q := ray*(2.94+j*0.62)+tangent*(0.39*sin(i*8+j*4))+Vector3.BACK*(4.42-j*0.33)
			shell.bar(p,q,0.12-j*0.017,FIRE if i%3==0 else RED)
			p = q
	shell.finish(self,material,CORE)
	var fire := Cast.new()
	fire.egg(Vector3.ZERO,Vector3(3.22,3.22,1.35),RED,24)
	fire.arc(3.37,0.19,FIRE,0,TAU,0.15)
	fire.arc(2.51,0.16,HOT,0,TAU,0.97)
	for i in 24:
		var ray := Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/24)
		fire.blade(ray*1.36+Vector3.BACK*1.3,ray*(2.28 if i%2 else 2.67)+Vector3.BACK,0.14,FIRE,HOT)
	iris = fire.finish(self,material,CORE+Vector3.BACK*4.18)
	var slit := Cast.new()
	slit.egg(Vector3.ZERO,Vector3(1.22,2.08,0.35),HOT)
	slit.egg(Vector3.BACK*0.2,Vector3(0.71,1.69,0.35),NIGHT)
	slit.egg(Vector3(-0.34,0.78,0.56),Vector3.ONE*0.27,BONE)
	pupil = slit.finish(self,material,CORE+Vector3.BACK*5.45)
	# Additive charge light remains visible without viewport bloom. Keep the
	# pupil and the surrounding airborne projectiles unobscured.
	var corona := MeshInstance3D.new()
	corona.mesh = QuadMesh.new()
	corona.mesh.size = Vector2.ONE*17.0
	corona.position = CORE+Vector3.BACK*5.65
	corona.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(corona)
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled;
uniform float charge;
void fragment() {
	vec2 p=(UV-0.5)*2.0;
	float r=length(p);
	float halo=smoothstep(0.14,0.39,r)*(1.0-smoothstep(0.4,1.0,r));
	float line=exp(-abs(p.y)*105.0)*(1.0-smoothstep(0.2,0.95,r));
	float focus=exp(-abs(r+charge*0.52-0.88)*140.);
	ALBEDO=vec3(1.,0.17,0.06)*halo*(0.31+charge*0.33)
		+vec3(1.,0.75,0.28)*(line+focus)*charge;
	ALPHA=1.0;
}"""
	glow.shader = shader
	corona.material_override = glow

func _mask():
	var face := Cast.new()
	var brow := Vector3(0,0.42,3.0)
	var temple := Vector3(2.94,1.20,1.29)
	var chin := Vector3(0,-3.47,2.38)
	var crown := Vector3(0,3.07,1.75)
	var cheek := Vector3(2.51,-0.66,1.66)
	var eye := Vector3(0.52,-0.35,2.83)
	var tip := Vector3(0,-1.34,3.18)
	face.tri(crown,brow,temple,BONE)
	face.tri(crown,temple,Vector3(2.15,2.63,0.64),ASH)
	face.tri(temple,brow,eye,NIGHT)
	face.tri(temple,eye,cheek,NIGHT)
	face.tri(eye,tip,brow,LIGHT)
	face.tri(eye,chin,tip,BONE)
	face.tri(eye,cheek,chin,BONE)
	face.tri(temple,cheek,Vector3(3.13,-1.66,0),GOLD)
	face.tri(cheek,chin,Vector3(2.19,-2.61,0.51),ASH)
	face.blade(eye+Vector3.BACK*0.15,Vector3(2.58,0.71,1.8),0.26,RED,FIRE)
	face.bar(brow,temple,0.095,GOLD)
	face.bar(cheek,chin,0.15,SHADE,0.06)
	face.blade(Vector3(2.2,-1.41,1.14),Vector3(4.41,5.56,-0.8),0.74,LIGHT,GOLD)
	face.blade(Vector3(1.42,1.24,2.25),Vector3(2.28,5.83,0.58),0.55,BONE,GOLD)
	face.blade(Vector3(0,1.0,2.92),Vector3(0,5.26,1.67),0.4,RED,FIRE)
	var right := face.finish(self,material,FACE)
	masks.append(right)
	masks.append(_mirror(right))

func _mirror(source:MeshInstance3D) -> MeshInstance3D:
	var copy := MeshInstance3D.new()
	copy.mesh = source.mesh
	copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(copy)
	copy.position = source.position*Vector3(-1,1,1)
	copy.scale.x = -1
	return copy

func _halos():
	for i in 3:
		var wheel := Cast.new()
		var radius:float = [7.6,9.3,11.0][i]
		var count:int = [12,16,24][i]
		for j in count:
			var a := TAU*j/count
			var ray := Vector3.RIGHT.rotated(Vector3.BACK,a)
			wheel.arc(radius,0.31,GOLD,a,TAU*0.83/count,0,6)
			wheel.arc(radius-0.44,0.09,FIRE,a,TAU*0.81/count,0,6)
			wheel.blade(ray*(radius-0.74),ray*(radius+([0.6,1.0,1.65][i] if j%2==0 else 0.3)),0.29,LIGHT,GOLD)
		crowns.append(wheel.finish(self,material,Vector3(0,17,-4.8-i*0.63)))
	var gear := Cast.new()
	gear.arc(2.14,0.6,GOLD)
	gear.arc(1.57,0.2,SHADE)
	gear.arc(1.32,0.12,RED)
	gear.egg(Vector3.ZERO,Vector3(0.77,0.77,0.52),GOLD)
	for i in 14:
		var a := TAU*i/14
		gear.arc(2.48,0.43,LIGHT,a,0.22,0.09,2)
		if i%2==0:
			gear.bar(Vector3.ZERO,Vector3.RIGHT.rotated(Vector3.BACK,a)*1.71,0.17,SHADE)
	var right := gear.finish(self,material,Vector3(7.5,11.9,1.65))
	gears.append(right)
	gears.append(_mirror(right))

func _wing(tier:int):
	var plume := Cast.new()
	var joint := Vector3(5,11.5-tier,-1.5+tier*0.65)
	var elbow:Vector3 = [Vector3(6,7,0),Vector3(8,2,0),Vector3(6,-2,0)][tier]
	var end:Vector3 = [Vector3(15,9,-2),Vector3(16,0,-1),Vector3(12,-5,-1)][tier]
	for i in 10:
		var f := i/9.0
		var base := elbow*f*0.83
		var tip:Vector3
		match tier:
			0: tip = Vector3(5.2+14.5*f,14.55-7.4*f*f,-3.6+f)
			1: tip = Vector3(15.7+5.25*sin(f*PI*0.82),5.2-9.2*f,-2.25+f)
			_: tip = Vector3(7.3+11.7*f,-8.25+5.5*f*f,-1.1-f)
		if (i+tier)%4==2:
			tip = tip.lerp(base,0.19)
		base.z -= i*0.15
		var edge := base.lerp(tip,0.6)
		plume.blade(base,tip,1.52,BLUE,IRON)
		var inset := Vector3.BACK*0.4
		plume.blade(base+inset,tip+inset,1.22,ASH,BONE)
		plume.blade(base+inset*2,edge+inset*2,0.66,SHADE,GOLD)
		plume.bar(base+inset*2.7,edge+inset*2.7,0.081,FIRE,0.022)
		plume.blade(tip.lerp(base,0.21)+inset*2,tip+inset,0.29,LIGHT,GOLD)
	# Rib spars cross the quills in front, with an inlaid hot filament.
	for p in [[Vector3.ZERO,elbow],[elbow,end]]:
		plume.bar(p[0],p[1],0.87,NIGHT,0.6)
		plume.bar(p[0]+Vector3.BACK*0.5,p[1]+Vector3.BACK*0.5,0.58,SHADE,0.39)
		plume.bar(p[0]+Vector3.BACK*0.96,p[1]+Vector3.BACK*0.96,0.19,GOLD,0.095)
	plume.egg(elbow,Vector3.ONE*1.13,GOLD)
	plume.egg(elbow+Vector3.BACK*0.84,Vector3.ONE*0.59,RED)
	var right := plume.finish(self,material,joint)
	wings.append(right)
	wings.append(_mirror(right))

func pose(clock:float,phase:int,charge:float):
	var damage := float(clampi(phase,1,3)-1)
	var pulse := sin(clock*(2.1+damage*0.55))
	material.set_shader_parameter("charge",charge)
	glow.set_shader_parameter("charge",charge)
	for i in wings.size():
		var tier := floori(i*0.5)
		var s := 1.0 if i%2==0 else -1.0
		var beat := clock*1.3-tier*0.63
		var bank := 0.085*sin(beat)+charge*0.065-damage*(0.035+0.026*s)
		if tier==2:
			bank = maxf(bank,-0.07)
		wings[i].rotation = Vector3(0.05*cos(beat),s*(0.16*sin(beat+0.7)+damage*0.075),s*bank)
	for i in 2:
		var side := 1.0 if i==0 else -1.0
		gears[i].rotation.z = side*clock*(0.48+damage*0.22)
		masks[i].position = FACE+Vector3(side*(damage*0.19+charge*0.12),pulse*0.15,0)
		masks[i].rotation = Vector3(0.06*sin(clock)-charge*0.16,side*(0.04*damage+0.07*charge),-side*0.035*damage)
	for i in 3:
		var turn := 1.0 if i%2==0 else -1.0
		crowns[i].rotation = Vector3(0.08*sin(clock*0.6+i)+damage*0.12*i,0.12*cos(clock*0.5+i),turn*clock*(0.22-i*0.056))
	iris.rotation.z = clock*0.31
	iris.scale = Vector3.ONE*(1.0+charge*0.08+pulse*0.015)
	pupil.scale = Vector3(1.0-0.43*charge,1.0+pulse*0.06,1.0)
	pupil.position.x = sin(clock*0.96)*0.27*(1.0-charge)

# Small and enlarged Records views share this vector portrait. Draw directly
# in target coordinates to preserve the menu's existing canvas transform.
static func icon(target:CanvasItem,pos:Vector2,size:float,known:bool):
	var u := size/100.0
	var dark := NIGHT if known else Color.BLACK
	var ivory := BONE if known else Color.BLACK
	var metal := GOLD if known else Color.BLACK
	var shadow := SHADE if known else Color.BLACK
	var hot := Color("ff4856") if known else Color.BLACK
	var face := pos-Vector2.DOWN*14*u
	var core := pos+Vector2.DOWN*15*u
	for i in 2:
		var radius := (24.0+5.0*i)*u
		target.draw_arc(face,radius,PI*0.81,PI*2.19,40,metal,maxf(1,1.3*u),true)
	for s in [-1,1]:
		var across:Vector2 = Vector2.RIGHT*u*s
		var down := Vector2.DOWN*u
		for tier in 3:
			var start := pos+across*9+down*(tier*9-6)
			var joint := start+across*15+down*(tier*9-10)
			for i in 5:
				var tip := [Vector2(18+i*6,-37+i*5),Vector2(42+minf(i,2)*2,-9+i*5),
					Vector2(41-i*5,15+i*5)][tier] as Vector2
				var end := pos+across*tip.x+down*tip.y
				var base := start.lerp(joint,0.22+0.12*i)
				var mid := base.lerp(end,0.51)
				var v := base.direction_to(end).orthogonal()*u*3.1
				target.draw_colored_polygon([base,mid+v,end,mid-v],shadow)
				target.draw_colored_polygon([base,mid+v,end],ivory)
			target.draw_line(start,joint,metal,3*u,true)
			target.draw_circle(joint,2.4*u,hot)
		target.draw_colored_polygon([face+down*16,face+across*12,
			face+across*14-down*20,face+across*4-down*9,face-down*12],metal)
		target.draw_colored_polygon([face+down*14,face+across*10,face+across*8-down*10,
			face-down*8],ivory)
		target.draw_colored_polygon([face+down*2,face+across*11-down*3,face+across*7+down*4],dark)
		target.draw_circle(pos+across*15+down*4,5.6*u,metal)
		target.draw_circle(pos+across*15+down*4,3.8*u,dark)
		target.draw_circle(pos+across*15+down*4,1.9*u,hot)
	target.draw_colored_polygon([core+Vector2.DOWN*25*u,core+Vector2.LEFT*10*u,
		core+Vector2.RIGHT*10*u],metal)
	target.draw_circle(core,17*u,dark)
	target.draw_circle(core,15*u,metal)
	target.draw_circle(core,13*u,hot)
	target.draw_circle(core,9*u,ivory)
	target.draw_colored_polygon([core+Vector2.UP*9*u,core+Vector2.RIGHT*4*u,
		core+Vector2.DOWN*9*u,core+Vector2.LEFT*4*u],dark)
