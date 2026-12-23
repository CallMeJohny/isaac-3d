extends RefCounted

const M = preload("models.gd")
const STONE = "413748"
const IRON = "211e2c"
const BRASS = "ae733e"
const AMBER = "ffb447"
const JADE = "54ffc5"

# Arrange groups in a local frame along the longer pair of walls. Keep groups
# intact when a support column forces one of them farther down the wall.
class FloorPlan:
	const TILE := preload("hazards.gd").TILE
	var pieces := []
	var columns: Array
	var margin: Vector3
	var u: Vector3
	var v: Vector3
	var end: float
	var side: float

	func _init(dims: Vector3, obstacles: Array, variant: int, bay_scale: float):
		columns = obstacles
		var trim := Vector3.ONE*bay_scale if bay_scale>0 else dims
		margin = trim*0.85 + Vector3.ONE*1.08
		u = Vector3.RIGHT if dims.x*10>=dims.z*6 else Vector3.BACK
		v = Vector3.BACK if u.x else Vector3.RIGHT
		var bounds := dims*Vector3(10,0,6)
		end = bounds.dot(u)-1.15-1.08*trim.dot(u)
		side = bounds.dot(v)-1.15-1.08*trim.dot(v)
		if variant & 1:
			u = -u
		if variant & 2:
			v = -v

	func fits(p: Vector3) -> bool:
		if absf(p.x)<2.4 or absf(p.z)<2.4:
			return false
		for column in columns:
			if absf(column.x-p.x)<margin.x and absf(column.z-p.z)<margin.z:
				return false
		for piece in pieces:
			if absf(piece.pos.x-p.x)<2.1 and absf(piece.pos.z-p.z)<2.1:
				return false
		return true

	func group(a: int, b: int, pattern: Array, outer: bool = false) -> bool:
		# Snap whole formations to the same grid, leaving two clear central lanes.
		# Prefer the inner lane for strips and the wall for corner formations.
		var square := pattern.size()==4
		var width := 2 if square else pattern.size()
		var rows := floori(side/TILE-0.5)
		var cols := floori(end/TILE-0.5)
		var first_row := 2 if square else 1
		for row in range(first_row,rows+1):
			var z := (rows+first_row-row if outer else row)
			for col in range(width,cols+1):
				var x := (cols+width-col if outer else col)
				if try_group(a,b,pattern,width,x,z):
					return true
		return false

	func try_group(a:int,b:int,pattern:Array,width:int,x:int,z:int) -> bool:
		var positions := []
		for j in pattern.size():
			var p := (u*a*(x+0.5-j%width)+v*b*(z+0.5-floori(float(j)/width)))*TILE
			if not fits(p):
				return false
			positions.append(p)
		for j in pattern.size():
			var k = pattern[j]
			if k is float:
				pieces.append({kind="platform",pos=positions[j],height=k})
			else:
				pieces.append({kind=k,pos=positions[j],height=1.1 if k=="rock" else 0.0})
		return true

	func corner(a: int, b: int, kind: String):
		if not group(a,b,[kind,kind,kind,kind],true):
			if not group(a,b,[kind,kind,kind],true):
				group(a,b,[kind,kind],true)

	func switch(a: int, b: int, stairs: bool):
		var height := 2.15 if stairs else 1.16
		var pos := u*a*3.4+v*b*minf(2.85 if u.z else 4.0,side)
		if stairs:
			pieces.append({kind="platform",pos=pos,height=1.0})
			pos += u*a*2.8
		pieces.append({kind="platform",pos=pos,height=height})
		pieces.append({kind="plate",pos=pos+Vector3.UP*height,height=height})

static func layout(id: int, dims: Vector3, obstacles: Array = [], variant := 0, bay_scale := 0.0) -> Array:
	var f := FloorPlan.new(dims,obstacles,variant,bay_scale)
	match id:
		0: # Barricades with exposed flanks
			for s in [-1,1]:
				f.group(s,s,["rock",0.85,"rock"],true)
				f.group(s,-s,["spikes","spikes"])
		1: # Opposing collapsed corners
			for s in [-1,1]:
				f.corner(s,s,"pit")
				f.group(s,-s,[1.2,"rock"])
		2: # Spike strips along both long walls
			for s in [-1,1]:
				if not f.group(s,s,["spikes","spikes","spikes"]):
					f.group(s,s,["spikes","spikes"],true)
				f.group(s,-s,[0.85,"spikes"],true)
		3: # A broken causeway along one side
			f.corner(1,-1,"pit")
			f.group(-1,-1,["pit",1.15,"pit"],true)
			for s in [-1,1]:
				f.group(s,1,["rock","rock"])
		4: # Spiked corner and raised cover
			f.corner(1,1,"spikes")
			f.group(-1,-1,[0.85,1.25,0.85],true)
			for s in [-1,1]:
				f.group(s,-s,["pit","rock"],true)
		5:
			for s in [-1,1]:
				f.switch(s,s,false)
				f.group(s,-s,["spikes" if s==1 else "pit","rock"],true)
		6:
			f.switch(1,-1,true)
			f.group(-1,1,["spikes","spikes"],true)
			f.group(-1,-1,["rock","rock"])
			f.group(1,1,["pit","pit"],true)
	return f.pieces

static func _drum(parent: Node3D, y: float, radius: float, h: float, color: String, glow := 0.0) -> Node3D:
	var drum := M.part(parent,color,0,y,0,1,1,1,glow)
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 8
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = h
	drum.mesh = mesh
	drum.rotation.y = PI/8
	return drum

static func platform(parent: Node3D, pos: Vector3, height: float) -> Node3D:
	var base := M.pivot(parent,pos.x,pos.y,pos.z)
	_drum(base,height*0.5,0.73,height-0.18,STONE)
	_drum(base,0.095,0.85,0.19,IRON)
	_drum(base,0.2,0.77,0.046,BRASS)
	_drum(base,height-0.165,0.77,0.05,AMBER,0.46)
	_drum(base,height-0.08,0.85,0.16,BRASS)
	_drum(base,height-0.011,0.77,0.023,STONE)
	if height>1.5:
		_drum(base,height*0.5,0.755,0.09,IRON)
	for i in 4:
		var side := M.pivot(base,0,0,0)
		side.rotation.y = i*PI/2
		M.box(side,IRON,0,height*0.5,0.681,0.46,height-0.43,0.041)
		for sign_x in [-1,1]:
			M.box(side,BRASS,sign_x*0.235,height*0.5,0.71,0.047,height-0.4,0.064)
			M.box(side,AMBER,sign_x*0.077,height-0.35,0.717,0.19,0.046,0.026,0.6).rotation.z = -sign_x*0.56
	return base

static func plate(parent: Node3D, pos: Vector3, pressed: bool) -> Node3D:
	var root := M.pivot(parent,pos.x,pos.y,pos.z)
	var color := JADE if pressed else AMBER
	var y := 0.063 if pressed else 0.138
	_drum(root,0.023,0.75,0.046,IRON)
	_drum(root,y-0.022,0.67,0.055,color,0.95)
	_drum(root,y,0.57,0.033,"1a4943" if pressed else "542d25")
	# Amber downward arrows become a mint diamond when latched.
	for i in 4:
		var quadrant := M.pivot(root,0,y+0.022,0)
		quadrant.rotation.y = i*PI/2
		if pressed:
			M.box(quadrant,color,0,0,0.229,0.49,0.014,0.066,0.86)
		else:
			for sign_x in [-1,1]:
				M.box(quadrant,color,sign_x*0.085,0,0.335,0.23,0.014,0.067,0.85).rotation.y = -sign_x*0.7
	M.box(root,color,0,y+0.026,0,0.19,0.021,0.19,1.15).rotation.y = PI/4
	return root
