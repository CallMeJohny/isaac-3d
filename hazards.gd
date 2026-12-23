extends RefCounted

const M = preload("models.gd")
const STEEL := "483947"
const HEAT := "ff4824"
static var abyss_material: ShaderMaterial

# Trace to the nearest wall of the opening. The glowing fractures
# disappear into darkness below, distinguishing pits from the exit ladder.
const ABYSS := """
shader_type spatial;
render_mode unshaded;
uniform vec2 extent;
varying vec3 origin;
varying vec3 ray;
void vertex() {
	origin = VERTEX;
	ray = VERTEX - (inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz;
}
void fragment() {
	vec2 boundary = (extent - sign(ray.xz)*origin.xz)/max(abs(ray.xz),vec2(0.00001));
	vec3 p = origin + ray*min(boundary.x,boundary.y);
	float depth = clamp(-p.y,0.0,12.0);
	float u = boundary.x<boundary.y ? p.z : p.x;
	float seam = sin(u*14.0+sin(depth*5.0+u)*0.55+sin(depth*19.0)*0.14);
	float crack = 1.0-smoothstep(0.0,0.14,abs(seam));
	float glow = 0.62+0.28*sin(TIME*2.7+u*3.0-depth*5.0);
	vec3 basalt = vec3(0.24,0.15,0.18)*(0.72+seam*0.28);
	vec3 ember = vec3(1.0,0.22,0.03)*glow*(crack+exp(-depth*5.0)*0.8);
	ALBEDO = vec3(0.018,0.008,0.025)+(basalt+ember)*exp(-depth*1.35);
}
"""

const TILE := 2.12

# Combine exact neighbours into runs first, then join equal runs across rows.
# The resulting rectangle drives both the physical edge and the parallax shader.
static func merge(tiles:Array) -> Array:
	var result := []
	for tile in tiles:
		result.append({kind=tile.kind,pos=tile.pos,half=Vector2.ONE*TILE/2,
			cells=[tile.pos],phase=tile.get("phase",-1)})
	for axis in 2:
		var changed := true
		while changed:
			changed = false
			for i in result.size():
				var a = result[i]
				for j in range(i+1,result.size()):
					var b = result[j]
					var diff = Vector2(a.pos.x-b.pos.x,a.pos.z-b.pos.z).abs()
					if a.kind!=b.kind or a.phase!=b.phase or diff[1-axis]>0.01:
						continue
					if absf(diff[axis]-a.half[axis]-b.half[axis])>0.01 or absf(a.half[1-axis]-b.half[1-axis])>0.01:
						continue
					a.pos = a.pos.lerp(b.pos,b.half[axis]/(a.half[axis]+b.half[axis]))
					a.half[axis] += b.half[axis]
					a.cells.append_array(b.cells)
					result.remove_at(j)
					changed = true
					break
				if changed:
					break
	for area in result:
		area.half -= Vector2.ONE*0.12
	return result

static func contains(area,p:Vector3,margin:=0.0) -> bool:
	var half:Vector2 = area.get("half",Vector2(0.94,0.94))
	return absf(p.x-area.pos.x)<=half.x+margin and absf(p.z-area.pos.z)<=half.y+margin

static func _rim(parent:Node3D,pos:Vector3,half:Vector2):
	var root = M.pivot(parent,pos.x,pos.y+0.09,pos.z)
	for i in 4:
		var rail = M.pivot(root,0,0,0)
		rail.rotation.y = PI*0.5*i
		var length = half[i%2]*2
		var edge = half[1-i%2]
		M.box(rail,STEEL,0,-0.025,edge+0.06,length+0.24,0.13,0.12)
		M.box(rail,HEAT,0,0.044,edge,length,0.012,0.032,1.1)
		M.box(rail,"957260",length*0.5+0.05,0.04,edge+0.05,0.15,0.042,0.15)
		for j in roundi(length/0.53):
			M.box(rail,"fd973b",j*0.53-length/2+0.26,0.045,edge+0.066,0.07,0.014,0.07,0.53).rotation.y = PI*0.25
	return root

static func pit(parent:Node3D,pos:Vector3,half:=Vector2(0.94,0.94)):
	var root = _rim(parent,pos,half)
	root.name = "Chasm"
	if not abyss_material:
		abyss_material = ShaderMaterial.new()
		abyss_material.shader = Shader.new()
		abyss_material.shader.code = ABYSS
	var face := MeshInstance3D.new()
	var surface := PlaneMesh.new()
	surface.size = half*2.0
	face.mesh = surface
	face.material_override = abyss_material.duplicate()
	face.material_override.set_shader_parameter("extent",half)
	root.add_child(face)
	return root

static func spikes(parent:Node3D,pos:Vector3,half:=Vector2(0.94,0.94)):
	var root = _rim(parent,pos,half)
	M.box(root,"231e2a",0,-0.022,0,half.x*2,0.06,half.y*2)
	var teeth = M.pivot(root,0,0.01,0)
	var cols = roundi(half.x*2/0.49)
	var rows = roundi(half.y*2/0.49)
	var tooth = CylinderMesh.new()
	tooth.top_radius = 0
	tooth.bottom_radius = 0.145
	tooth.height = 0.66
	tooth.radial_segments = 6
	# All teeth use two draw calls, including a full-width trap.
	for tip in 2:
		var group = MultiMeshInstance3D.new()
		var set_mesh = MultiMesh.new()
		set_mesh.transform_format = MultiMesh.TRANSFORM_3D
		set_mesh.mesh = tooth
		set_mesh.instance_count = cols*rows
		var material = StandardMaterial3D.new()
		material.albedo_color = Color("ff4325" if tip else "e5dace")
		material.emission_enabled = true
		material.emission = material.albedo_color
		material.emission_energy_multiplier = 0.75 if tip else 0.12
		group.material_override = material
		group.multimesh = set_mesh
		teeth.add_child(group)
		for row in rows:
			var z = ((row+0.5)/rows*2-1)*half.y
			if not tip:
				M.box(root,"8c2518",0,0.01,z,half.x*2,0.016,0.16,0.73)
			for col in cols:
				var x = ((col+0.5)/cols*2-1)*half.x
				var scale = 0.86 if (col+row)%2 else 1.0
				var basis = Basis.IDENTITY.scaled(Vector3(1,scale,1)*(0.37 if tip else 1.0))
				var y = (0.562 if tip else 0.33)*scale
				set_mesh.set_instance_transform(row*cols+col,Transform3D(basis,Vector3(x,y,z)))
	return teeth
