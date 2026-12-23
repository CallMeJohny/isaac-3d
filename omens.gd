extends RefCounted

const M = preload("models.gd")
const CURSES = ["Black Mist","Dislocation"]
const CARDS = {"The Chalice":"Restore 2 hearts","The Bastion":"5 seconds of protection","The Locksmith":"Gain 2 keys"}
const RUNES = {"Stillness":"Freeze foes for 5 seconds","Absolution":"Lift this floor's curse","Reversal":"Reflect hostile shots"}
const GLYPHS = {
	"The Chalice":[[-3,4,3,4],[-3,4,-2,0],[3,4,2,0],[-2,0,2,0],[0,0,0,-4],[-2,-4,2,-4]],
	"The Bastion":[[-3,4,3,4],[-3,4,-3,-1],[3,4,3,-1],[-3,-1,0,-4],[3,-1,0,-4],[0,2,0,-1]],
	"The Locksmith":[[-2,2,0,4],[0,4,2,2],[2,2,0,0],[0,0,-2,2],[0,0,0,-4],[0,-4,2,-4],[0,-2,1,-2]],
	"Stillness":[[0,-5,0,5],[-3,2,3,-2],[-3,-2,3,2]],
	"Absolution":[[0,-5,0,5],[-3,2,0,-1],[3,2,0,-1],[-2,-2,2,-2]],
	"Reversal":[[-3,0,0,3],[0,3,0,-3],[0,-3,3,0],[-3,0,-1,0],[3,0,1,0]]
}
var curse := ""
var warning := 0.0
var shift := 0.0
var pocket := ""
var pickup:Node3D
var fog:Environment
var density := 0.0

func floor_start(game, data:Dictionary):
	var seed_value:int = game.dungeon[Vector2i.ZERO].get("variant",0)
	var roll := seed_value%100
	var chosen := ""
	if game.depth==2 or (game.depth>2 and roll<40):
		chosen = CURSES[(seed_value/100)%2]
	curse = data.get("curse",chosen)
	warning = 4.0
	pocket = data.get("pocket",pocket)
	if not CARDS.has(pocket) and not RUNES.has(pocket):
		pocket = ""
	if data.has("plan"):
		return
	var pool := CARDS.keys()+RUNES.keys()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var home = game.dungeon[Vector2i.ZERO]
	home.sigil = pool.pop_at(rng.randi_range(0,pool.size()-1))
	# Offer two more distinct consumables as room-clear rewards.
	var choices:Array = game.dungeon.values().filter(func(c):return c!=home and c.mode=="" and c.type!=6)
	for i in mini(choices.size(),2):
		var cell = choices.pop_at(rng.randi_range(0,choices.size()-1))
		cell.sigil = pool.pop_at(rng.randi_range(0,pool.size()-1))

func enter(environment:Environment):
	pickup = null
	fog = environment
	density = fog.fog_density
	shift = 15.0

func tick(game,dt:float):
	if curse=="":
		return
	if warning>0:
		warning = maxf(0,warning-dt)
		return
	if curse=="Black Mist":
		var target := 0.065 if "Lantern" in game.items else 0.116
		fog.fog_density = move_toward(fog.fog_density,target,dt*0.075)
	elif not game.unlocked and not game.foes.is_empty() and not game.features.puzzle and game.sun_time<=0:
		shift = maxf(0,shift-dt)
		if shift==0 and game.altitude<=0 and game.lift<=0:
			shift = 15.0
			teleport(game)

func teleport(game) -> bool:
	var start:Vector3 = game.cam.position*Vector3(1,0,1)
	for i in 16:
		var p := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/16)*minf(6.5,minf(game.bounds.x,game.bounds.z)-2.5)
		if p.distance_to(start)<5 or not game.wall_limit(p,1.1).is_equal_approx(p):
			continue
		if game.features.hazards.any(func(h):return game.features.Hazards.contains(h,p,1.3)):
			continue
		if game.foes.any(func(e):return (e.node.position*Vector3(1,0,1)).distance_to(p)<e.r+3.0):
			continue
		if game.shots.any(func(s):return s.node.position.distance_to(p+Vector3.UP)<3.2):
			continue
		if game.effects.markers.any(func(m):return m.position.distance_to(p)<2.6):
			continue
		if game.effects.ring and game.effects.ring.visible and absf(p.length()-game.effects.ring.scale.x)<2.0:
			continue
		game.cam.position = p+Vector3.UP*game.eye_height()
		game.guard = maxf(1.25,game.guard)
		game.wash.color = Color("7e5dbe59")
		game.score.effect("crystal")
		return true
	return false

func status(game) -> String:
	if curse=="":
		return ""
	if warning>0:
		return "%s in %ds" % ["Fog" if curse=="Black Mist" else "Curse active",ceili(warning)]
	if curse=="Dislocation" and not game.unlocked and not game.foes.is_empty():
		return "Teleport   •   %ds" % ceili(shift)
	return "Reduced sight" if curse=="Black Mist" else "Teleport in combat"

func describe(title:String) -> String:
	return CARDS.get(title,RUNES.get(title,""))

func place(game,cell):
	if cell.get("sigil","")=="":
		return
	var rune := RUNES.has(cell.sigil)
	var tint := "95ebff" if rune else "ffcb71"
	pickup = M.pivot(game.arena,0,0,0)
	if game.here==Vector2i.ZERO:
		pickup.position.z = game.bounds.z-4.6
		pickup.position.x = -1.1
	var art = M.pivot(pickup,0,1.08,0)
	M.box(art,tint,0,0,0,0.55,0.55 if rune else 0.81,0.08,0.45).rotation.z = PI/4 if rune else 0
	M.box(art,"241b36",0,0,0,0.49,0.49 if rune else 0.75,0.09).rotation.z = PI/4 if rune else 0
	for side in [-1,1]:
		for stroke in GLYPHS[cell.sigil]:
			var a := Vector2(stroke[0],stroke[1])*0.046
			var b := Vector2(stroke[2],stroke[3])*0.046
			var mid := (a+b)*0.5
			M.box(art,tint,mid.x,mid.y,side*0.052,a.distance_to(b)+0.014,0.027,0.014,1.1).rotation.z = (b-a).angle()
		if not rune:
			for y in [-0.29,0.29]:
				M.box(art,tint,0,y,side*0.052,0.32,0.01,0.012,0.5)
				M.box(art,tint,0,y,side*0.055,0.049,0.049,0.012,0.9).rotation.z = PI/4
	var label := Label3D.new()
	pickup.add_child(label)
	label.position.y = 1.86
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.text = ("Rune   •   " if rune else "Card   •   ")+cell.sigil
	label.modulate = Color(tint)
	label.font = preload("marrow_incised.ttf")
	label.font_size = 34
	label.outline_size = 10
	label.visibility_range_end = 12.0
	art.create_tween().set_loops().tween_property(art,"rotation:y",TAU,5.0).from(0.0)
	var bob = art.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(art,"position:y",1.17,0.75)
	bob.tween_property(art,"position:y",1.02,0.75)

func interact(game,cell,feet:Vector3) -> bool:
	if not is_instance_valid(pickup) or feet.distance_to(pickup.position)>1.8:
		return false
	game.hint = ("E   Take   " if pocket=="" else "E   Swap   ")+cell.sigil+"   •   "+describe(cell.sigil)
	if game.requested and not game.auto_run:
		var old := pocket
		pocket = cell.sigil
		game.collect(pocket)
		cell.sigil = old
		pickup.queue_free()
		pickup = null
		place(game,cell)
		game.score.effect("item")
		game.remember()
	return true

func use(game):
	if pocket=="":
		return
	var blocked := ""
	match pocket:
		"The Chalice":
			if game.hp>=game.cap:
				blocked = "Already at full health"
			else:
				game.hp = mini(game.cap,game.hp+2)
		"The Bastion":
			game.guard = maxf(game.guard,5.0)
		"The Locksmith":
			game.keys += 2
		"Stillness":
			if game.foes.is_empty() or game.sun_time>0:
				blocked = "Wait for moving enemies"
			else:
				game.sun_time = 5.0
		"Absolution":
			if curse=="":
				blocked = "No curse to lift"
			else:
				curse = ""
				fog.fog_density = density
		"Reversal":
			if game.shots.is_empty() or game.foes.is_empty():
				blocked = "Wait for enemy fire"
			else:
				for s in game.shots:
					var target = game.foes[0]
					for e in game.foes:
						if e.node.position.distance_squared_to(s.node.position)<target.node.position.distance_squared_to(s.node.position):
							target = e
					var aim:Vector3 = target.node.position+Vector3.UP*target.r
					var origin:Vector3 = s.node.position
					var bolt = game.Pulse.projectile(game.arena,origin,game.items)
					var direction := origin.direction_to(aim)
					if direction==Vector3.ZERO:
						direction = Vector3.FORWARD
					game.bolts.append({node=bolt,v=direction*26,targets=[],bounce=false,origin=origin,life=3.0})
					s.node.queue_free()
				game.shots.clear()
	game.hint_until = game.elapsed+2
	if blocked!="":
		game.hint = blocked
		return
	var spent := pocket
	game.hint = pocket+"   •   "+describe(pocket)
	pocket = ""
	game.score.effect("active")
	if game.unlocked:
		game.remember()
	else:
		# Combat restarts at the original checkpoint. Persist spent consumables
		# and permanent gains without saving partially defeated enemies.
		game.checkpoint.pocket = ""
		game.checkpoint.curse = curse
		if spent=="The Locksmith":
			game.checkpoint.keys += 2
		game.save()
	game.refresh()
