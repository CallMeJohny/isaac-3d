extends RefCounted

# The old 4 and 5 slots stay stable so previously earned Wayfinder credit survives.
const M = preload("models.gd")
const T = preload("trials.gd")
const Board = preload("switchboard.gd")
const S = preload("sanctum.gd")
const TITLES = Board.TITLES
const WEIGHTS = [1,2,3,5,7]
const TARGETS = [9,10,11,12,13,14]
var pads = []
var seals = []
var marks = []
var selected = []
var kind = 4
var complete = false
var last_pad = -1
var target = 0
var charge = 0.0
var clock = 0.0
var dial
var readout
var route = []

func setup(g,f,cell):
	kind = cell.pattern
	complete = cell.done
	target = TARGETS[cell.variant%TARGETS.size()]
	var center = M.pivot(g.arena,0,0,0)
	var hue = "e9ad3c" if kind==4 else "75f3e5"
	S._ring(center,0.07,1.56,0.043,hue,0.7)
	S._ring(center,0.08,1.33,0.021,hue,0.9)
	for i in 12:
		var arm = M.pivot(center,0,0.065,0)
		arm.rotation.y = TAU*i/12
		M.box(arm,hue,0,0,1.45,0.09,0.018,0.09,1.0).rotation.y = PI/4
	var n = 5 if kind==4 else 4
	# Keep credit for seals from the two retired maze layouts.
	var credit = 0
	if not cell.has("rite_version"):
		credit = mini(3,f.progress.size() if kind==4 else floori(f.progress.size()/2.0))
		f.progress.clear()
		cell.rite_version = 1
	for j in n:
		var a = (j+0.5)*TAU/n+0.2*(cell.variant%3)
		var p = Vector3(sin(a)*7,0,cos(a)*4.65)
		pads.append(p)
		if j<credit:
			f.progress[p] = 1
		var on = complete or f.progress.has(p)
		if on:
			selected.append(j)
		seals.append(T.plate(g.arena,p,on))
		var label = Board.caption(g.arena,p+Vector3.UP*0.98,str(WEIGHTS[j]) if kind==4 else "")
		marks.append(label)
		var beam = M.pivot(center,0,0,0)
		beam.rotation.y = atan2(p.x,p.z)
		var span = p.length()-2.35
		M.box(beam,"b88657",0,0.035,1.57+span*0.5,0.041,0.008,span,0.37)
		S._ring(g.arena,0.055,0.97,0.024,hue,0.51).position += p
	readout = Board.caption(g.arena,Vector3.UP*2.35,"")
	if kind==4:
		for side in [-1,1]:
			var pan = M.pivot(center,side*0.93,1.1,0)
			S._ring(pan,0,0.37,0.03,hue,1.1)
			M.part(pan,"ad7043",0,-0.06,0,0.37,0.13,0.37)
			for k in [-1,1]:
				M.box(pan,hue,k*0.165,0.32,0,0.024,0.73,0.024,0.75).rotation.z = k*0.46
		M.box(center,hue,0,1.78,0,2.1,0.067,0.07,0.5)
		M.part(center,hue,0,1.78,0,0.14,0.27,0.14,1.5,true)
	else:
		dial = M.pivot(center,0,0.16,0)
		for s in [-1,1]:
			M.box(dial,"ff3f35",0,0,4.0*s,0.14,0.09,7.9,1.6)
			for i in 7:
				M.part(dial,"ff8052",0,0,(i+0.65)*s,0.09,0.22,0.09,1.1,true)
	complete = complete or (total()==target if kind==4 else selected.size()==pads.size())
	if not complete:
		f.plates.append(center)
	refresh()

func total():
	var weight = 0
	for j in selected:
		weight += WEIGHTS[j]
	return weight

func refresh():
	for j in pads.size():
		marks[j].modulate = Color(T.JADE if j in selected else T.AMBER)
	if kind==5:
		dial.visible = not complete
	readout.text = "" if complete else ("%d / %d"%[total(),target] if kind==4 else "%d / 4"%selected.size())

func press(g,j):
	var f = g.features
	var pos = pads[j]
	if j in selected:
		if kind==5:
			return
		selected.erase(j)
		f.progress.erase(pos)
	else:
		selected.append(j)
		f.progress[pos] = 1
	seals[j].queue_free()
	seals[j] = T.plate(g.arena,pos,j in selected)
	g.score.effect("plate")
	complete = total()==target if kind==4 else selected.size()==4
	if complete:
		f.plates.clear()
		g.spark(Vector3.UP,Color(T.JADE),2.0)
	refresh()
	f.save_progress(g)

func tick(g,feet,dt):
	if complete:
		return
	clock += dt
	var j = pads.find_custom(func(p):return feet.distance_to(p)<0.89)
	if g.lift!=0 or g.altitude>0.04:
		j = -1
	if kind==4:
		if j>=0 and j!=last_pad:
			press(g,j)
		g.hint = "Toggle weights   /   %d of %d   /   Step again to remove"%[total(),target]
	else:
		dial.rotation.y = clock*0.79
		var local = feet.rotated(Vector3.UP,-dial.rotation.y)
		if clock>1.8 and absf(local.x)<0.27 and absf(local.z)<7.96 and g.altitude<0.44:
			g.hit(1)
		if j!=last_pad:
			charge = 0
		if j>=0 and j not in selected:
			charge += dt
			marks[j].text = "%d%%"%mini(100,int(100*charge/0.85))
			if charge>=0.85:
				press(g,j)
				marks[j].text = ""
		if last_pad>=0 and last_pad!=j:
			marks[last_pad].text = ""
		g.hint = "Hold each seal   /   Jump the red sweep   /   %d of 4"%selected.size()
	last_pad = j

func demo_target(g):
	if kind==5:
		return pads.filter(func(p):return pads.find(p) not in selected)[0]
	if route.is_empty():
		for mask in 32:
			var answer = []
			var weight = 0
			for i in 5:
				if mask & (1<<i):
					weight += WEIGHTS[i]
					answer.append(i)
			if weight==target:
				for i in 5:
					if (i in selected)!=(i in answer):
						route.append(i)
				break
	var goal = pads[route.front()]
	if goal.distance_to(g.cam.position*Vector3(1,0,1))<0.72:
		route.pop_front()
	return goal
