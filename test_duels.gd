extends SceneTree
# Real-time renderer and ordinary physics. Only the player's inputs are scripted.
class Pilot extends "res://fps.gd":
	var strafe := 0
	var walk := 0
	var mobile := true
	var next_jump := 2.8

	func axis(a,_b):
		if a==KEY_SPACE:
			return int(signf(cos(elapsed*.78))) if mobile else 0
		return strafe if a==KEY_D else walk

	func _physics_process(dt):
		if state=="play" and foes.size()>0 and not passage.active() and not (flight and flight.cinematic()):
			var target = foes[0]
			for f in foes:
				if f.vulnerable and (not target.vulnerable or f.node.position.distance_to(cam.position)<target.node.position.distance_to(cam.position)):
					target = f
			var delta = target.node.position+Vector3.UP*target.r-cam.position
			# Cap turning speed and introduce a little aim error.
			var yaw = atan2(-delta.x,-delta.z)+0.031*sin(elapsed*3.1)
			cam.rotation.y = rotate_toward(cam.rotation.y,yaw,dt*4.8)
			pitch = move_toward(pitch,asin(delta.normalized().y),dt*2.7)
			strafe = int(signf(cos(elapsed*1.83))) if mobile else 0
			walk = (1 if delta.length()<4 else (-1 if delta.length()>8 else 0)) if mobile else 0
			if flight:
				walk = -1 if delta.length()<34 else (1 if delta.length()>54 else 0)
			if not flight and mobile and elapsed>next_jump and lift==0:
				next_jump = elapsed+2.25
				jump_queued = true
			if cooldown<=0.10:
				trigger = true
			if mobile and skill_left<=0 and elapsed>1.5:
				V.activate(self)
		super._physics_process(dt)

func _initialize():
	run.call_deferred()

func run():
	var g = Pilot.new()
	root.add_child(g)
	g.testing = true
	if "--scaled" in OS.get_cmdline_user_args():
		g.settings.change(70,"scale",g)
	print("3D scale ",root.scaling_3d_scale)
	print("Renderer ",RenderingServer.get_video_adapter_name()," / ",root.size)
	var scenarios = [
		[0,1,"puppet",[],false],
		[0,1,"puppet",[],true],
		[1,3,"warden",["Split","Fang","Quicksilver"],true],
		[2,5,"toll",["Mirror Seed","Chain","Fang","Split","Quicksilver"],true],
		[3,7,"full",["Bile","Deadeye","Fang","Mercy Star","Glass Choir","Orbit"],true],
		[4,7,"full",["Fang","Quicksilver","Mirror Seed","Grave Compass","Split","Chain"],true],
		[5,7,"heart",["Split","Fang","Quicksilver","Forked Tongue","Chain","Mirror Seed","Frost","Glass Choir","Echo"],true]]
	if "--relics" in OS.get_cmdline_user_args():
		scenarios = [
			[0,3,"warden",["Vital Sight","Siege Core","Pulse Pearl","Ratchet"],true],
			[1,3,"warden",["Ember Veil","Titan Root","Red Oath","Second Heart"],true],
			[2,5,"toll",["Wind Spur","Mouse Tail","Pulse Pearl","Ratchet","Vital Sight"],true]]
	if "--dream" in OS.get_cmdline_user_args():
		scenarios = [
			[6,8,"synapse",["Split","Fang","Echo","Dawn Lance","Ratchet","Wind Spur","Grace Thread","Red Oath","Frost"],true],
			[7,9,"reflection",["Fang","Echo","Glass Choir","Hellmouth","Split","Ratchet","Grace Thread","Quicksilver","Red Oath","Ward Bell"],true],
			[8,9,"reflection",["Fang","Chain","Clot","Echo","Twins","Red Oath","Ratchet","Vital Sight","Quicksilver","Dawn Lance"],true]]
	if "--formations" in OS.get_cmdline_user_args():
		scenarios = [
			[0,1,"The Arcade",[],true],
			[1,2,"Scissor Gate",["Spring Nail","Fang"],true],
			[2,5,"The Narrows",["Fang","Split","Ratchet","Frost"],true],
			[4,9,"The Crossing",["Fang","Split","Chain","Ratchet","Pulse Pearl","Frost","Vital Sight"],true]]
	if "--challenge" in OS.get_cmdline_user_args():
		scenarios = [
			[0,1,"Challenge Room",[],true],
			[4,4,"Challenge Room",["Prism Shell","Spring Nail","Briar Hook","Frost","Rime Bell","Ratchet"],true],
			[2,8,"Challenge Room",["Spindle","Wax Spine","Ash Tail","Chill Wire","Viper Egg","Salt Scab","Fang","Split"],true]]
	if "--sky" in OS.get_cmdline_user_args():
		scenarios = [[0,10,"custodian",["Ratchet","Split","Fang","Deadeye","Chain","Glass Choir","Echo","Frost","Quicksilver","Red Lens"],true]]
	for scenario in scenarios:
		seed(41+scenario[1])
		g.mobile = scenario[4]
		g.next_jump = 2.8
		if scenario[2]=="full":
			g.start_lab(scenario[0],scenario[1],"",scenario[3])
			g.here = g.dungeon.keys().filter(func(k):return g.dungeon[k].type==6)[0]
			g.room = 6
			g.chamber()
		else:
			g.start_lab(scenario[0],scenario[1],scenario[2],scenario[3])
		if scenario[2]=="Challenge Room":
			var cell = g.dungeon[g.here]
			if cell.get("guardians",false):
				g.hp = 1
			var bait = cell.prizes[0] if g.spoils.trays.size() else cell.chests[0]
			if bait.get("kind")=="Golden":
				g.keys = maxi(g.keys,1)
			g.cam.position = bait.pos+Vector3.UP*g.eye_height()
			g.requested = true
			g.interact(bait.pos)
			g.requested = false
			assert(g.dungeon[g.here].stage==1)
		assert(not g.auto_run and g.lab)
		var timings = []
		var draws = 0
		var last = Time.get_ticks_usec()
		while not g.foes.is_empty() and g.state=="play" and g.elapsed<(130 if g.flight else 38):
			await process_frame
			var now = Time.get_ticks_usec()
			if g.elapsed>1 and g.state=="play" and not g.foes.is_empty() and not (g.flight and g.flight.cinematic()):
				timings.append((now-last)/1000.0)
				draws = maxi(draws,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
			last = now
		timings.sort()
		assert(timings.size()>0)
		print("RESULT %s mobile=%s t=%.1fs hp=%d/%d taken=%d dealt=%.1f kills=%d frames=%d avg=%.1f fps p95=%.1fms draws=%d"%[g.V.NAMES[g.role]+" "+scenario[2],scenario[4],g.elapsed,g.hp,g.cap,g.taken,g.dealt,g.kills,timings.size(),1000.0*timings.size()/timings.reduce(func(a,b):return a+b),timings[int(0.95*timings.size())],draws])
		if scenario[2]=="Challenge Room":
			print("Challenge stage ",g.dungeon[g.here].stage," / 4 (4 = cleared)")
		if g.flight:
			print("Flight phase ",g.flight.phase," released ",g.flight.leaving)
			while g.state=="play" and g.flight.leaving:
				await process_frame
		g.state = "pause"
		await process_frame
	for voice in g.score.players+g.score.voices:
		voice.stop()
	await create_timer(0.35).timeout
	quit()
