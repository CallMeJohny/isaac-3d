extends RefCounted

# A shrine is rolled once at boss clearance. Its appearance affects later
# floors even if the player takes the hatch without entering the new door.
var last_depth := 0
var first_skipped := false
var bought := false
var hurt := false
var boss_hurt := false
var resolved := false

func snapshot() -> Dictionary:
	return {last_depth=last_depth,first_skipped=first_skipped,bought=bought,
		hurt=hurt,boss_hurt=boss_hurt,resolved=resolved}

func restore(data: Dictionary):
	var saved: Dictionary = data.get("shrines",{})
	last_depth = saved.get("last_depth",0)
	first_skipped = saved.get("first_skipped",false)
	bought = saved.get("bought",false)
	hurt = saved.get("hurt",false)
	boss_hurt = saved.get("boss_hurt",false)
	resolved = saved.get("resolved",false)
	if data.has("plan") and saved.is_empty():
		# Older runs only stored the current floor. Keep any existing door
		# and its purchases without treating found relics as paid deals.
		for cell in data.plan.values():
			if cell.has("angel_roll"):
				resolved = true
			if cell.get("mode","") in ["Angel Room","Devil Room"]:
				last_depth = data.depth
				resolved = true
				if cell.mode=="Devil Room":
					first_skipped = not cell.done
					bought = cell.get("stock",[]).any(func(s):return s.cost==0)

func descend():
	hurt = false
	boss_hurt = false
	resolved = false

func damage(in_boss_fight: bool):
	hurt = true
	boss_hurt = boss_hurt or in_boss_fight

func eligible(depth: int) -> bool:
	return depth>=2 and depth<=8 and not resolved

# Return unconditional Angel and Devil probabilities in that order.
func odds(depth: int,items: Array) -> Vector2:
	if not eligible(depth):
		return Vector2.ZERO
	var chance := 0.01
	if not hurt:
		chance += 0.99
	if not boss_hurt:
		chance += 0.35
	if last_depth>0:
		match depth-last_depth:
			1: chance *= 0.25
			2: chance *= 0.5
	chance = minf(1.0,chance)
	if not last_depth or bought:
		return Vector2(0,chance)
	if first_skipped:
		return Vector2(chance,0)
	var angel := 0.5+0.25*(int("Halo Shard" in items)-int("Black Seal" in items))
	return Vector2(angel,1.0-angel)*chance

func reveal(g,roll: float) -> String:
	if not eligible(g.depth):
		return ""
	var result: String = g.Plan.reveal_shrine(g.dungeon,g.here,roll,odds(g.depth,g.items),g.items)
	resolved = true
	if result!="":
		first_skipped = last_depth==0 and result=="devil"
		last_depth = g.depth
	return result
