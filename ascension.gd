extends RefCounted

const M = preload("models.gd")
const GOLD = "edaf52"
const IVORY = "fff4d8"
const IRON = "413945"

# Intersect the view ray with the pit walls so the shaft has parallax even
# though each floor is a continuous mesh. Local coordinates span -1.2 to 1.2.
const SHAFT = """
shader_type spatial;
render_mode unshaded;
varying vec3 local_pos;
varying vec3 ray;
void vertex() {
	local_pos = VERTEX;
	ray = VERTEX - (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD,1.0)).xyz;
}
void fragment() {
	vec2 side = mix(vec2(-1.0), vec2(1.0), step(vec2(0.0),ray.xz));
	vec2 hit = (vec2(1.2) - side*local_pos.xz) / max(abs(ray.xz),vec2(0.00001));
	vec3 p = local_pos + ray*min(hit.x,hit.y);
	float depth = max(-p.y,0.0);
	float x = hit.x<hit.y ? p.z : p.x;
	float row = depth*3.0;
	vec2 brick = vec2(x*1.6+floor(row)*0.5,row);
	vec2 edge = abs(fract(brick)-0.5);
	float mortar = smoothstep(0.43,0.49,max(edge.x,edge.y));
	float tint = 0.75+0.25*sin(dot(floor(brick),vec2(12.1,48.3)));
	vec3 stone = vec3(0.39,0.17,0.11)*tint*(1.0-mortar*0.8);
	if (hit.y<hit.x && side.y<0.0) {
		if (abs(abs(x)-0.41)<0.043 || (abs(x)<0.43 && fract(row)<0.16)) {
			stone = vec3(0.93,0.54,0.22);
		}
	}
	float ember = 0.07+0.016*sin(TIME*3.2);
	ALBEDO = stone*exp(-depth*0.83)+vec3(ember,0.009,0.004)*smoothstep(1.0,5.0,depth);
}
"""

static func _light(parent: Node3D, hue: String, height: float, reach: float) -> void:
	var light := OmniLight3D.new()
	parent.add_child(light)
	light.position.y = height
	light.light_color = Color(hue)
	light.omni_range = reach
	light.light_energy = 2.6

static func hatch(parent: Node3D, immediate := false) -> Node3D:
	var root := M.pivot(parent,0,0.075,0)
	root.name = "Trapdoor"
	var pit := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(2.4,2.4)
	pit.mesh = plane
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = SHAFT
	pit.material_override = mat
	root.add_child(pit)
	for i in 4:
		var rail := M.pivot(root,0,0,0)
		rail.rotation.y = i*PI/2
		M.box(rail,IRON,0,0,1.31,2.62,0.15,0.24)
		M.box(rail,"ff8537",0,0.08,1.21,2.42,0.027,0.043,1.4)
		for j in 7:
			M.part(rail,GOLD,(j-3)*0.4,0.076,1.33,0.045,0.03,0.045)
	for side in [-1,1]:
		var hinge := M.pivot(root,side*1.21,0.13,0)
		for i in 5:
			M.box(hinge,"704332" if i%2 else "553126",-side*0.6,0,(i-2)*0.47,1.19,0.11,0.46)
		for z in [-0.85,0.85]:
			M.box(hinge,IRON,-side*0.6,0,z,1.2,0.165,0.19)
			M.part(hinge,GOLD,0,0,z,0.1,0.1,0.24)
			for x in [0.19,0.56,0.99]:
				M.part(hinge,GOLD,-side*x,0,z,0.054,0.108,0.054)
		for j in 2:
			for sign_z in [-1,1]:
				M.box(hinge,"ffb65c",-side*(0.39+j*0.36),-0.059,sign_z*0.17,0.049,0.024,0.44,1.1).rotation.y = side*sign_z*0.66
		var angle: float = -side*PI*0.98
		if immediate:
			hinge.rotation.z = angle
		else:
			hinge.create_tween().tween_property(hinge,"rotation:z",angle,0.78).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_light(root,"ff7630",0.48,4.2)
	return root

static func _halo(parent: Node3D, radius: float, width: float, height: float) -> Node3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-width
	mesh.outer_radius = radius+width
	mesh.ring_segments = 8
	var ring := M.part(parent,"ffdc83",0,height,0,1,1,1,1.35)
	ring.mesh = mesh
	return ring

static func shrine(parent: Node3D) -> Node3D:
	var root := M.pivot(parent,0,0,0)
	root.name = "Sanctuary"
	_light(root,"fff0b9",2.5,8.0)
	# Four processional aisles leave every possible entrance unobstructed.
	for i in 4:
		var aisle := M.pivot(root,0,0,0)
		aisle.rotation.y = i*PI/2
		M.box(aisle,"224267",0,0.046,2.78,2.12,0.019,3.98)
		for side in [-1,1]:
			M.box(aisle,GOLD,side*0.95,0.061,2.78,0.044,0.011,3.98,0.3)
		var column := M.pivot(aisle,2.48,0,2.48)
		for level in [0.13,0.38,4.97,5.22]:
			M.box(column,IVORY,0,level,0,0.84,0.24,0.84,0.1)
			M.box(column,GOLD,0,level+0.115,0,0.91,0.05,0.91,0.25)
		for j in 8:
			var a := j*TAU/8
			M.box(column,IVORY,0.25*cos(a),2.68,0.25*sin(a),0.23,4.43,0.23,0.18).rotation.y = -a
		_halo(column,0.57,0.033,3.81).rotation.x = 0.32
	_halo(root,1.79,0.02,0.087)
	_halo(root,1.94,0.026,0.087)
	_halo(root,1.38,0.042,4.62)
	_halo(root,1.04,0.025,4.32)
	for i in 24:
		var spoke := M.pivot(root,0,0,0)
		spoke.rotation.y = i*TAU/24
		M.box(spoke,GOLD,0,0.078,1.87,0.076,0.013,0.076,0.8).rotation.y = PI/4
		M.part(spoke,IVORY,0,4.95,1.38,0.054,0.32 if i%2 else 0.58,0.054,0.48,true)
	for tier in [[0.10,1.48,0.2],[0.24,1.18,0.09],[0.52,0.87,0.48],[0.80,1.1,0.09],[0.90,1.25,0.11]]:
		M.box(root,IVORY if tier[2]>0.1 else GOLD,0,tier[0],0,tier[1],tier[2],tier[1],0.13)
	_halo(root,0.48,0.023,0.96)
	return root

static func gift(parent: Node3D,title="Seraph Feather") -> Node3D:
	var root := M.pivot(parent,0,0,0)
	var idol := M.pivot(root,0,1.61,0)
	if title!="Seraph Feather":
		var relics = preload("relics.gd")
		relics._sculpt(idol,title,relics.HUES[title])
		idol.scale = Vector3.ONE*1.65
		var bobber = idol.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		bobber.tween_property(idol,"position:y",1.84,1.0)
		bobber.tween_property(idol,"position:y",1.61,1.0)
		return root
	_halo(idol,0.31,0.029,0.43).rotation.x = 0.22
	for side in [-1,1]:
		var gem := M.part(idol,"7ef3ff",0,side*0.16,0,0.21,0.16,0.21,1.2,true)
		if side<0:
			gem.rotation.x = PI
		for i in 6:
			var feather := M.part(idol,IVORY,side*(0.29+0.066*i),-0.135+i*0.069,0,0.061,0.22+i*0.021,0.073,0.68)
			feather.rotation.z = -side*(1.24-i*0.081)
		M.part(idol,GOLD,side*0.26,0.05,0,0.084,0.23,0.104,0.55).rotation.z = -side*0.58
	_halo(idol,0.21,0.023,0)
	var bob := idol.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(idol,"position:y",1.77,1.25)
	bob.tween_property(idol,"position:y",1.61,1.25)
	idol.create_tween().set_loops().tween_property(idol,"rotation:y",TAU,8.0).from(0.0)
	return root
