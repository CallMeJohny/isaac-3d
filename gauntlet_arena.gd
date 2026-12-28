extends RefCounted

const TILE := preload("hazards.gd").TILE

# These are world units in the 33 x 19.8 challenge hall. The columns stand at
# (+/-10.97, +/-5.53). Both centre lanes stay open, with another path behind
# each flank. Keep the saved rock keys on exact quarter-unit coordinates.
static func layout(game,cell:Dictionary) -> Array:
	var pieces := []
	if game.dims.x<1.6 or game.dims.z<1.6:
		return pieces
	var seed_id := int(cell.get("variant",0))
	var flip := -1 if seed_id & 8 else 1
	match posmod(seed_id,6):
		0: # Crossfire. Each firing position has an exposed rear approach.
			for s in [-1,1]:
				_rock(pieces,s*6.5,s*3.25)
				_rock(pieces,s*8.75,s*3.25)
				_strip(pieces,"spikes",s*6.5,-s*5.5,Vector3.RIGHT*s)
		1: # Causeways. Two narrow crossings between parallel trenches.
			for s in [-1,1]:
				for z in [-3.75,3.75]:
					_strip(pieces,"pit",s*6.5,z,Vector3.RIGHT*s)
				_rock(pieces,s*13.5,-s*5.5)
		2: # Overlook. Leap to a perch or circle behind it on the open side.
			for s in [-1,1]:
				_perch(pieces,s*6.5,-flip*3.25)
				_strip(pieces,"spikes",s*8.75,-flip*3.25,Vector3.FORWARD*flip)
				_rock(pieces,s*6.5,flip*5.5)
		3: # Breach. Break through one barricade or take the opposite flank.
			for s in [-1,1]:
				_rock(pieces,flip*6.5,s*3.25)
				_rock(pieces,flip*6.5,s*5.5)
				_strip(pieces,"pit",-flip*8.5,s*3.75,Vector3.BACK*s)
			_perch(pieces,-flip*3.5,flip*7.25)
		4: # Switchback. Offset trenches leave opposite corners safe to turn.
			for s in [-1,1]:
				_strip(pieces,"pit",s*6.5,s*3.75,Vector3.BACK*s)
				_rock(pieces,s*8.75,-s*3.25)
				_perch(pieces,s*3.5,-s*7.25)
		5: # Gallery. The outer spike beds discourage camping behind pillars.
			for s in [-1,1]:
				_strip(pieces,"spikes",s*13.5,s*3.25,Vector3.BACK*s)
				_rock(pieces,s*3.5,s*7.25)
				_rock(pieces,s*6.5,-s*3.25)
	return pieces

static func _rock(pieces:Array,x:float,z:float):
	pieces.append({kind="rock",pos=Vector3(x,0,z),height=1.75})

static func _perch(pieces:Array,x:float,z:float):
	pieces.append({kind="platform",pos=Vector3(x,0,z),height=1.0})

static func _strip(pieces:Array,kind:String,x:float,z:float,direction:Vector3):
	# Exact tile spacing lets Hazards.merge build a single continuous rim.
	for i in 2:
		pieces.append({kind=kind,pos=Vector3(x,0,z)+direction*TILE*i,height=0.0})
