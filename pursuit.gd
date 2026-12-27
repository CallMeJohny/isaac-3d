extends RefCounted

# A chamber shares one native pathfinding grid. Breaking a rock changes the
# obstacle count and invalidates both the grid and the short-lived waypoints.
const STEP := 0.5
const Hazards = preload("hazards.gd")

var grid := AStarGrid2D.new()
var rocks: Array[Vector3] = []
var gaps: Array[AABB] = []
var walls: Array[AABB] = []

func _init(g):
	var edge := Vector2i(floori((g.bounds.x-0.8)/STEP),floori((g.bounds.z-0.8)/STEP))
	grid.region = Rect2i(-edge,edge*2+Vector2i.ONE)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for h in g.features.hazards:
		var half: Vector2 = h.get("half",Vector2(0.94,0.94))
		var p := Vector2(h.pos.x,h.pos.z)
		var lo := Vector2i(((p-half-Vector2.ONE*0.42)/STEP).ceil())
		var hi := Vector2i(((p+half+Vector2.ONE*0.42)/STEP).floor())
		grid.fill_solid_region(Rect2i(lo,hi-lo+Vector2i.ONE).intersection(grid.region))
		var extent := Vector3(half.x+0.28,5,half.y+0.28)
		gaps.append(AABB(Vector3(p.x,0,p.y)-extent,extent*2))
	for box in g.features.barriers:
		var b:AABB = box.grow(0.58)
		var lo := Vector2i((Vector2(b.position.x,b.position.z)/STEP).ceil())
		var hi := Vector2i((Vector2(b.end.x,b.end.z)/STEP).floor())
		grid.fill_solid_region(Rect2i(lo,hi-lo+Vector2i.ONE).intersection(grid.region))
		walls.append(b)
	for rock in g.obstacles:
		var radius: float = 0.5+(0.85 if g.features.solids.has(rock) else g.architecture.scale.x*0.77)
		rocks.append(Vector3(rock.x,radius,rock.z))
		var center := Vector2(rock.x,rock.z)
		var reach := ceili((radius+0.15)/STEP)
		var origin := Vector2i((center/STEP).round())
		for x in range(origin.x-reach,origin.x+reach+1):
			for z in range(origin.y-reach,origin.y+reach+1):
				if grid.is_in_bounds(x,z) and center.distance_to(Vector2(x,z)*STEP)<radius+0.15:
					grid.set_point_solid(Vector2i(x,z))

func _cell(p: Vector3) -> Vector2i:
	var point := Vector2(p.x,p.z)/STEP
	var origin := Vector2i(point.round()).clamp(grid.region.position,grid.region.end-Vector2i.ONE)
	if not grid.is_point_solid(origin):
		return origin
	# A player can stand on a rock or jump over a pit. Find walkable ground nearby.
	var best := origin
	var distance := INF
	for ring in range(1,9):
		for x in range(origin.x-ring,origin.x+ring+1):
			for z in range(origin.y-ring,origin.y+ring+1):
				var cell := Vector2i(x,z)
				if not grid.is_in_boundsv(cell) or grid.is_point_solid(cell):
					continue
				var d := point.distance_squared_to(Vector2(cell))
				if d<distance:
					distance = d
					best = cell
		if distance<INF:
			break
	return best

func _visible(a: Vector3,b: Vector3) -> bool:
	for wall in walls:
		if wall.intersects_segment(a,b)!=null:
			return false
	for gap in gaps:
		if gap.intersects_segment(a,b)!=null:
			return false
	var start := Vector2(a.x,a.z)
	var end := Vector2(b.x,b.z)
	for rock in rocks:
		var center := Vector2(rock.x,rock.z)
		if Geometry2D.get_closest_point_to_segment(center,start,end).distance_to(center)<rock.y-0.001:
			return false
	return true

func _towards(a: Vector3,b: Vector3) -> Vector3:
	if _visible(a,b):
		return Vector3.INF
	var path := grid.get_id_path(_cell(a),_cell(b),true)
	for i in range(mini(path.size()-1,7),0,-1):
		var next := Vector3(path[i].x*STEP,a.y,path[i].y*STEP)
		if i==1 or _visible(a,next):
			return next
	return Vector3.INF

static func _safe(g,p: Vector3) -> bool:
	for h in g.features.hazards:
		if Hazards.contains(h,p,0.18):
			return false
	return true

static func _for_room(g):
	var nav = g.arena.get_meta(&"pursuit",false)
	if not nav or nav.rocks.size()!=g.obstacles.size() or nav.gaps.size()!=g.features.hazards.size():
		nav = new(g)
		g.arena.set_meta(&"pursuit",nav)
	return nav

# The unattended campaign test has no map awareness of its own.
# Give it a walkable route through the same battlefield as the ground units.
static func waypoint(g,goal: Vector3) -> Vector3:
	var pos:Vector3 = g.cam.position*Vector3(1,0,1)
	var next:Vector3 = _for_room(g)._towards(pos,goal*Vector3(1,0,1))
	return goal if next==Vector3.INF else next

static func move(g,e,feet: Vector3,v: Vector3,dt: float):
	var nav = _for_room(g)
	var pos: Vector3 = e.node.position
	var speed := v.length()
	# Keep strafing, retreat and committed charges intact. Only redirect pursuit.
	if speed>0 and speed<6 and v.dot(pos.direction_to(feet))>speed*0.35:
		if e.get("route_id",0)!=nav.get_instance_id() or g.elapsed>=e.repath or pos.distance_squared_to(e.waypoint)<0.05:
			e.waypoint = nav._towards(pos,feet)
			e.route_id = nav.get_instance_id()
			e.repath = g.elapsed+0.32
		if e.waypoint!=Vector3.INF:
			v = pos.direction_to(e.waypoint)*speed
	var limit: Vector3 = g.bounds+Vector3(-0.8,3,-0.8)
	var next: Vector3 = g.wall_limit(pos+v*dt,0.5).clamp(-limit,limit)
	if not _safe(g,next):
		# Slide along a lip instead of stepping into the void during a dash.
		var slide := Vector3(pos.x,pos.y,next.z)
		if not _safe(g,slide):
			slide = Vector3(next.x,pos.y,pos.z)
		next = g.wall_limit(slide,0.5).clamp(-limit,limit)
		if not _safe(g,next):
			next = pos
	e.node.position = next
	g.keep_view_clear(e,feet)
	if e.node.position!=next and not _safe(g,e.node.position):
		# The normal separation push ignored a pit. Try the sides of the player.
		var away: Vector3 = e.node.position-feet
		e.node.position = next
		for step in [-1,1,-2,2,-3,3,4]:
			var p := feet+away.rotated(Vector3.UP,step*PI/4)
			if p.abs().x<=limit.x and p.abs().z<=limit.z and _safe(g,p) and p.is_equal_approx(g.wall_limit(p,0.5)):
				e.node.position = p
				break
