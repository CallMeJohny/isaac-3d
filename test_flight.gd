extends SceneTree

# Drive the same axes as the keyboard while advancing physics deterministically.
class Pilot extends "res://fps.gd":
	var held_key := KEY_NONE

	func axis(a,b):
		return int(held_key==a)-int(held_key==b)

var g

func _initialize():
	run.call_deferred()

func frames(count:int,hold:=KEY_NONE):
	g.held_key = hold
	for i in count:
		g._physics_process(1.0/60)
	g.held_key = KEY_NONE

func press(code:Key):
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = true
	g._input(key)

func arrival():
	g.begin(0)
	g.depth = 8
	g.descend()
	g.here = g.dungeon.keys().filter(func(k):return g.dungeon[k].type==6)[0]
	g.room = 6
	g.chamber()
	assert(g.foes.front().k=="reflection")
	g.foes.front().hp = 0
	frames(60)
	assert(g.next_depth and g.ledger.record.wins==0)
	g.interact(Vector3.RIGHT*3)
	g.interact(Vector3.ZERO)
	assert(g.falling>0)
	frames(40)
	assert(g.passage.active() and g.depth==10)
	frames(140)
	assert(not g.passage.active() and g.flight.cinematic())
	assert(g.dungeon.size()==1 and g.room==6 and g.here==Vector2i.ZERO)
	assert(g.foes.size()==1 and g.foes[0].k=="custodian" and not g.unlocked)
	assert(g.exits.is_empty() and not g.map_ui.visible and not g.gun.visible)
	assert(g.score.track==g.score.FLOORS[9] and g.score.players[0].bus=="Open Sky")
	var bombs = g.bombs
	press(KEY_B)
	assert(g.bombs==bombs)
	frames(360)
	assert(not g.flight.cinematic() and g.gun.visible)
	press(KEY_M)
	assert(g.state=="play" and not g.map_ui.visible)
	press(KEY_ESCAPE)
	var t = g.flight.clock
	frames(10)
	assert(g.state=="pause" and g.flight.clock==t)
	press(KEY_ESCAPE)
	frames(1)
	assert(g.state=="play" and g.flight.clock>t and not g.map_ui.visible)
	var life = g.foes[0].hp
	press(KEY_B)
	frames(60)
	assert(g.bombs==bombs-1 and life-g.foes[0].hp>=38)
	g.resume_save()
	assert(g.depth==10 and g.flight.cinematic() and g.foes[0].hp==life)
	assert(g.bombs==bombs-1 and g.read_save().depth==10)
	press(KEY_ENTER)
	assert(not g.flight.cinematic() and g.cam.position==g.flight.START)
	print("PASS: ward hatch, sky arrival, intro, pause, bomb and checkpoint")
	return true

func pilot():
	# Disable only the automatic scheduler. Exercise each hazard on its own.
	var sky = g.flight
	sky.attack_in = 120
	var hp = g.hp
	sky._ring(g)
	frames(300)
	assert(g.hp==hp-1 and sky.waves.is_empty())
	sky._ring(g)
	frames(300,KEY_SPACE)
	assert(g.hp==hp-1 and sky.waves.is_empty() and g.cam.position.y==75)
	frames(330,KEY_CTRL)
	assert(g.cam.position.y==9)
	sky._lance(g)
	frames(60)
	assert(g.hp==hp-1 and not sky.beams.is_empty())
	frames(60)
	assert(g.hp==hp-2 and sky.beams.is_empty())
	sky._lance(g)
	frames(120,KEY_D)
	assert(g.hp==hp-2 and sky.beams.is_empty())
	frames(300,KEY_S)
	var pos = g.cam.position
	assert(pos.z>sky.START.z and is_equal_approx(Vector2(pos.x,pos.z).length(),sky.LIMIT))
	print("PASS: free flight, bounds, telegraphs, damage and evasive movement")
	return true

func victory():
	var enemy = g.foes.front()
	var kills = g.kills
	for phase in [2,3]:
		enemy.hp = enemy.max_hp*(0.6 if phase==2 else 0.25)
		frames(1)
		assert(g.flight.phase==phase)
	g.flight._salvo(g)
	assert(not g.shots.is_empty())
	g.wound(enemy,enemy.hp)
	frames(1)
	assert(g.flight.leaving and g.foes.is_empty() and g.shots.is_empty())
	assert(g.kills==kills+1 and g.state=="play" and g.ledger.record.wins==0)
	frames(250)
	assert(g.state=="story" and g.seals==1 and g.read_save().is_empty())
	g.ledger.load_records()
	assert(g.ledger.record.wins==1 and g.ledger.record.depth==10)
	g.story.skip()
	assert(g.state=="end")
	press(KEY_R)
	assert(g.state=="play" and g.depth==1 and not g.flight)
	assert(g.gun.visible and g.map_ui.visible and g.altitude==0 and g.hp==g.cap)
	print("PASS: all phases, release, recorded victory and grounded restart")
	return true

func lab_loss():
	var save = FileAccess.get_file_as_bytes(g.save_path)
	var records = FileAccess.get_file_as_bytes(g.ledger.file_path)
	g.start_lab(0,1,"custodian",["Split"])
	assert(g.depth==10 and g.lab)
	press(KEY_SPACE)
	g.hp = 1
	g.flight._lance(g)
	frames(120)
	assert(g.state=="end" and g.hp<=0 and not g.flight.visible and g.ledger.record.wins==1)
	press(KEY_R)
	assert(g.depth==10 and g.flight.cinematic() and g.hp==g.cap and "Split" in g.items)
	assert(save==FileAccess.get_file_as_bytes(g.save_path))
	assert(records==FileAccess.get_file_as_bytes(g.ledger.file_path))
	print("PASS: lethal ray, Lab save and Records isolation")
	return true

func run():
	g = Pilot.new()
	root.add_child(g)
	g.set_physics_process(false)
	g.save_path = "res://.godot/flight-test.save"
	g.ledger.file_path = "res://.godot/flight-test.cfg"
	var empty := ConfigFile.new()
	empty.set_value("stats","runs",0)
	assert(empty.save(g.ledger.file_path)==OK)
	g.ledger.load_records()
	seed(921)
	if not arrival() or not pilot() or not victory() or not lab_loss():
		quit(1)
		return
	print("PASS: flight")
	quit()
