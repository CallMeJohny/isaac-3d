extends RefCounted

static var contact: PlaneMesh
static var glass: ShaderMaterial

# Project soft contact onto the floor even when a flying model bobs.
static func shadow(parent:Node3D,radius:float):
	if not contact:
		contact = PlaneMesh.new()
		var material := ShaderMaterial.new()
		material.shader = Shader.new()
		material.shader.code = """
shader_type spatial;
render_mode unshaded, world_vertex_coords, depth_draw_never, shadows_disabled;
void vertex() {
	VERTEX.y = 0.045;
}
void fragment() {
	vec2 v = UV * 2.0 - 1.0;
	float falloff = max(0.0,1.0-dot(v,v));
	ALBEDO = vec3(0.022,0.008,0.034);
	ALPHA = 0.72*falloff*falloff;
}"""
		contact.material = material
	var disc = MeshInstance3D.new()
	disc.mesh = contact
	disc.scale = Vector3(radius*1.65,1,radius*1.38)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(disc)

static func vignette():
	if not glass:
		glass = ShaderMaterial.new()
		glass.shader = Shader.new()
		glass.shader.code = """
shader_type canvas_item;
render_mode unshaded;
void fragment() {
	vec2 d = UV*2.0-1.0;
	float rim = smoothstep(0.24,2.1,dot(d,d));
	COLOR = vec4(0.034,0.008,0.059,0.39*rim);
}"""
	var shade = ColorRect.new()
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.material = glass
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return shade
