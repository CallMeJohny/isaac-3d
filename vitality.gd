extends RefCounted

# Red HP and paid costs stay on the player. These layers belong to one run.
const MAX_ARMOR := 6
const MAX_RED := 32
const HEARTS := ["Heart","Double Heart","Soul Heart","Black Heart","Golden Heart","Eternal Heart"]
const EFFECT := {
	"Soul Heart":"Temporary protection",
	"Black Heart":"Bursts when broken",
	"Golden Heart":"Spills coins when broken",
	"Eternal Heart":"Pair it or descend for a heart container"
}

var armor: Array = []
var golden := 0
var eternal := false

func total(g) -> int:
	return maxi(0,g.hp)+armor.size()

func snapshot(g) -> Dictionary:
	# A paid trade can reduce red capacity without dealing damage.
	golden = mini(golden,total(g))
	return {armor=armor.duplicate(),golden=golden,eternal=eternal}

func restore(g,data: Dictionary):
	var saved: Dictionary = data.get("vitality",{})
	armor.clear()
	for kind in saved.get("armor",[]):
		if kind in ["Soul Heart","Black Heart"] and armor.size()<MAX_ARMOR:
			armor.append(kind)
	golden = clampi(saved.get("golden",0),0,total(g))
	eternal = saved.get("eternal",false)

# Use a different pair of digits from the original room/chest reward roll.
# Saved drops already contain the chosen variant and are never rolled again.
static func drop(roll: int) -> String:
	if roll<55: return "Heart"
	if roll<70: return "Double Heart"
	if roll<84: return "Soul Heart"
	if roll<91: return "Black Heart"
	if roll<96: return "Golden Heart"
	return "Eternal Heart"

func can_take(g,kind: String) -> bool:
	match kind:
		"Heart","Double Heart": return g.hp<g.cap
		"Soul Heart","Black Heart": return armor.size()<MAX_ARMOR
		"Golden Heart": return golden<total(g)
		"Eternal Heart": return g.cap<MAX_RED
	return true

func descend(g):
	if eternal:
		eternal = false
		if g.cap<MAX_RED:
			g.cap += 1
			g.hp += 1

func collect(g,kind: String):
	var effect: String = EFFECT.get(kind,"")
	match kind:
		"Heart","Double Heart":
			var healing := 2 if kind=="Double Heart" else 1
			if "Rose Quartz" in g.items:
				healing *= 2
			var restored := mini(g.cap-g.hp,healing)
			g.hp += restored
			if kind=="Double Heart":
				effect = "Restored %d HP"%restored
		"Soul Heart","Black Heart": armor.append(kind)
		"Golden Heart": golden += 1
		"Eternal Heart":
			if eternal:
				descend(g)
				effect = "Gained a heart container"
			else:
				eternal = true
	if effect!="":
		g.hint = kind+"   /   "+effect
		g.hint_until = g.elapsed+2

# Return only damage that penetrates to red HP. The outermost occupied
# health slots carry the gold coatings, including any temporary armor.
func absorb(g,amount: int) -> int:
	var origin: Vector3 = g.cam.position if g.flight else g.cam.position*Vector3(1,0,1)
	var broken := mini(golden,amount)
	golden -= broken
	if g.flight:
		g.coins += broken*3*(2 if "Reservoir" in g.items else 1)
	else:
		for i in broken*3:
			var offset := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/(broken*3))*1.8
			g.spawn_loot(origin+offset,"Coin")
	while amount>0 and not armor.is_empty():
		var black = armor.pop_back()=="Black Heart"
		amount -= 1
		if black:
			var damage = 8+g.depth*2
			if g.flight:
				if not g.foes.is_empty() and g.foes[0].vulnerable:
					g.wound(g.foes[0],damage)
			else:
				g.burst(origin,7.0,damage)
			g.spark(origin+Vector3.UP,Color("ba78ff"),2.8)
		else:
			g.spark(origin+Vector3.UP,Color("86d8ff"),0.7)
	return amount
