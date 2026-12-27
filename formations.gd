extends RefCounted

# Every family contributes one room to a floor. A digit is the preferred
# position for a wave slot. Mirroring moves enemies and terrain together.
# R = breakable cover, + = low step, o = chasm, ^ = teeth.
const TILE := preload("hazards.gd").TILE
const TITLES := [
	"The Arcade","Broken Ranks","The Parapet",
	"Split River","Twin Wells","The Causeway",
	"Scissor Gate","The Anvil","The Breach",
	"Needle Eye","The Bellows","Last Stitch",
	"Dry Dock","The Narrows","The Landing",
	"Night Watch","The Chancel","The Crossing"
]
const SCALES := [
	1.24,1.35,1.43, 1.42,1.31,1.63, 1.45,1.34,1.37,
	1.29,1.50,1.34, 1.60,1.32,1.50, 1.23,1.44,1.62
]
const DESIGNS := [
	["..4...5..",".R.R.R.R.","2...1...3",".R.R.R.R.","..6...7.."],
	[".........","..RR..+3.","6...1...7",".2+..RR..","..5....4."],
	["..2.1.3..","..R+.+R..","4.......5",".+..6..+.","...7....."],

	["..2...3..",".ooo.ooo.","4...1...5","..R...R..",".6.....7."],
	[".6..2..7.","..oo.oo..","4...1...5","..oo.oo..",".+.3...+."],
	["4.o...o.5",".Ro.2.oR.","1.......3",".+o...o+.","6.o...o.7"],

	["..4...2..","..R..+R..","1.R...R.3","..R+..R..",".5..6..7."],
	["..2...3..",".R+...+R.","4...1...5","...R.R...","..6...7.."],
	[".2..4..6.",".RRR.....","7...1...5",".....RRR.",".+..3..+."],

	[".2.....3.","..^^.^^..","4...1...5","...R.R...","..6...7.."],
	[".4..2..5.","..R...R..","6.+.1.+.7","..^...^..","..3...R.."],
	[".6..3..4.","..^..+R..","2...1...5","..R+..^..",".7......."],

	[".4..1..5.",".ooo..R..","6.......7","..R..ooo.","..2...3.."],
	["..2...3..","..o..Ro..","4.o...o.5","..+...o..",".6..1..7."],
	["..4...5..",".+...oo..","2.R.1.R.3","..oo...+.","..6...7.."],

	["...1.....","..+...R..","4...5...3","..R...+..",".6..2..7."],
	[".2..1..3.",".R..+..R.","...4.5...","..^^.^^..",".6.....7."],
	[".5..3..7.","..o..RR..","1.o...o.2","..RR..o..",".6..4...+"]
]

static func assign(cell:Dictionary,id:int):
	cell.formation = id
	var s:float = SCALES[id]
	# Keep the wall scale and the playable boundaries in lockstep.
	cell.shape = Vector3(s,1,s) if cell.variant%8<4 else Vector3(0.6*s,1,s/0.6)

static func point(cell:Dictionary,dims:Vector3,x:int,z:int) -> Vector3:
	var across := (x-4)*TILE*(-1 if cell.variant&1 else 1)
	var along := (z-2)*TILE*(-1 if cell.variant&2 else 1)
	return Vector3(along,0,across) if dims.z>dims.x else Vector3(across,0,along)

static func formation(cell:Dictionary,dims:Vector3) -> Array:
	var result := []
	result.resize(7)
	var design:Array = DESIGNS[cell.formation]
	for z in design.size():
		for x in design[z].length():
			var tile:String = design[z][x]
			if tile.is_valid_int():
				result[tile.to_int()-1] = point(cell,dims,x,z)
	return result

static func layout(game,cell:Dictionary) -> Array:
	var objects := []
	var design:Array = DESIGNS[cell.formation]
	for z in design.size():
		for x in design[z].length():
			var mark:String = design[z][x]
			if mark not in ["R","+","o","^"]:
				continue
			var pos := point(cell,game.dims,x,z)
			# Some depth-specific columns occupy the outer sockets.
			var clearance:float = game.architecture.scale.x*0.77+1.07
			if game.features.barriers.any(func(b):return b.grow(1.06).has_point(pos)):
				continue
			if game.obstacles.any(func(p):return Vector2(p.x-pos.x,p.z-pos.z).length()<clearance):
				continue
			var kind = {"R":"rock","+":"platform","o":"pit","^":"spikes"}[mark]
			var height := 1.95 if mark=="R" else (0.82 if mark=="+" else 0.0)
			objects.append({kind=kind,pos=pos,height=height})
	return objects
