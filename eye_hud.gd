extends "res://hud.gd"

var readout := ["0","0","00:00","0",true]

func live(damage:float,rate:float,seconds:float,xp:int, grounded:bool) -> void:
	var fresh := [str(snappedf(damage,0.01)),str(snappedf(rate,0.01)),"%02d:%02d" % [floori(seconds/60),int(seconds)%60],str(xp),grounded]
	var game = get_parent()
	var vitality = game.vitality
	fresh.append_array([game.omens.curse,game.omens.status(game),game.omens.pocket])
	fresh.append_array([ceili(game.skill_left),game.kills,game.taken,int(game.dealt),game.reflect>0,game.sun_time>0,game.still>0])
	# Snapshot armor order even if swapping heart types doesn't change HP.
	fresh.append_array([vitality.golden,vitality.eternal])
	fresh.append_array(vitality.armor)
	if ("Vital Sight" in game.items and not game.foes.is_empty()) or "Siege Core" in game.items:
		canvas.queue_redraw()
	if fresh!=readout:
		readout = fresh
		canvas.queue_redraw()

func _paint():
	if stats.is_empty():
		return
	var game = get_parent()
	var details = game.ledger.record.details
	if "Vital Sight" in game.items:
		for enemy in game.foes:
			if enemy.k in game.BOSSES or not enemy.vulnerable:
				continue
			var focus = enemy.node.position+Vector3.UP*enemy.r
			if game.cam.is_position_behind(focus):
				continue
			var step = focus-game.cam.position
			if game.Impact.trace(game,game.cam.position,step,0.01,false).t<1.0:
				continue
			var center = game.cam.unproject_position(focus+Vector3.UP*(enemy.r+0.38))
			var width = clampf(380.0/maxf(1,step.length()),39,87)
			var box = Rect2(center-Vector2(width/2,3),Vector2(width,5))
			canvas.draw_rect(box.grow(2),INK)
			_bar(box,clampf(float(enemy.hp)/enemy.max_hp,0,1),BLOOD)
	if "Siege Core" in game.items and game.cooldown>0:
		_bar(Rect2(603,383,74,4),clampf(1-game.cooldown*game.rate(),0,1),Color("8deafa"))
	if game.reflect>0 or game.sun_time>0 or game.still>0:
		var color = Color("98ebff") if game.reflect>0 else Color("deaeff")
		for side in [-1,1]:
			var a = PI/2*side
			canvas.draw_arc(Vector2(640,360),31,a-0.72,a+0.72,24,color,2,true)
		var effect = "Reprisal" if game.reflect>0 else ("Time stopped" if game.sun_time>0 else "Vesper")
		_label(effect,Vector2(640,419),175,14,color)
	var shift := _vitals(game.vitality,details)
	if details:
		if game.shrines.eligible(game.depth):
			var odds = game.shrines.odds(game.depth,game.items)*100
			_plate(Rect2(24,183,276,36))
			_label("Angel %s%%    /    Devil %s%%"%[String.num(odds.x,4),String.num(odds.y,4)],Vector2(162,201),258,15,GOLD)
		canvas.draw_line(Vector2(39,634),Vector2(321,634),BRASS)
		_plate(Rect2(24,493-shift,312,39))
		_label("%d kills    /    %d dealt    /    %d taken"%[game.kills,int(game.dealt),game.taken],Vector2(180,512-shift),292,15,MUTED)
	var y = (561 if details else 612)-shift
	_plate(Rect2(24,y-20,312,40))
	var status = "Ready" if game.skill_left<=0 else "%ds"%ceili(game.skill_left)
	_label("RMB   /   "+game.V.SKILL[game.role]+"   /   "+("Reflect" if game.reflect>0 else status),Vector2(180,y),292,16,GOLD if game.skill_left<=0 else MUTED)
	for i in (4 if details else 0):
		var x := 69.0+74*i
		_label(["DMG / HIT","VOLLEYS/S","TIME","XP"][i],Vector2(x,650),70,12,GOLD)
		_label(readout[i],Vector2(x,673),68,18,IVORY)
	if not readout[4]:
		_label("AIRBORNE",Vector2(180,472-shift),125,14,GOLD)
	_plate(Rect2(24,24,176,50))
	_label("ROOMS   %d  /  %d" % [stats[2],stats[3]],Vector2(112,49),155,18,IVORY)
	var unique := []
	for j in range(stats[7].size()-1,-1,-1):
		var gift: String = stats[7][j]
		if gift not in unique:
			unique.append(gift)
	var omens = game.omens
	var cursed:bool = omens.curse!=""
	if cursed:
		_plate(Rect2(1000,244,256,58))
		var ink := Color("ff947c") if omens.warning>0 or omens.shift<=3 else Color("daa8ff")
		_label("CURSE   /   "+omens.curse.to_upper(),Vector2(1128,261),238,16,ink)
		_label(readout[6],Vector2(1128,284),230,15,IVORY)
	else:
		_plate(Rect2(1100,246,156,28))
		_label("I   /   STATS",Vector2(1178,260),145,14,GOLD)
	if omens.pocket!="":
		_plate(Rect2(352,632,276,64))
		var rune:bool = omens.RUNES.has(omens.pocket)
		var tint := Color("95ebff") if rune else GOLD
		_label("F   /   "+("RUNE" if rune else "CARD")+"   •   "+omens.pocket,Vector2(490,651),258,16,tint)
		_label(omens.describe(omens.pocket),Vector2(490,676),254,15,IVORY)
	for i in unique.size():
		var p := Vector2(1237-(i%6)*43,(331 if cursed else 305)+floori(i/6.0)*43)
		var title: String = unique[i]
		var count = stats[7].count(title)
		_plate(Rect2(p-Vector2(17,17),Vector2(34,34)))
		game.ledger.icon(title,p,28,true,canvas)
		if count>1:
			canvas.draw_circle(p+Vector2(11,11),8,INK)
			_label(str(count),p+Vector2(11,11),18,12,IVORY)
	if stats[5]!="":
		_plate(Rect2(466,75,348,46))
		_label(stats[5],Vector2(640,91),300,15,IVORY)
		_bar(Rect2(486,104,308,5),stats[6],BLOOD)

# Each heart is drawn in a 20-unit local frame. Gold is an outline on
# occupied slots, while the winged eternal seal has its own slot.
static var CUT := PackedVector2Array([
	Vector2(0,-5),Vector2(3,-8),Vector2(7,-8),Vector2(10,-5),
	Vector2(10,-1),Vector2(8,2),Vector2(0,10),Vector2(-8,2),
	Vector2(-10,-1),Vector2(-10,-5),Vector2(-7,-8),Vector2(-3,-8)])
static var RIM := PackedVector2Array([
	Vector2(0,-5),Vector2(3,-8),Vector2(7,-8),Vector2(10,-5),
	Vector2(10,-1),Vector2(8,2),Vector2(0,10),Vector2(-8,2),
	Vector2(-10,-1),Vector2(-10,-5),Vector2(-7,-8),Vector2(-3,-8),Vector2(0,-5)])
static var FACET := PackedVector2Array([
	Vector2(-8,2),Vector2(0,1),Vector2(10,-3),Vector2(10,-1),Vector2(8,2),Vector2(0,10)])
static var FISSURE := PackedVector2Array([
	Vector2(1,-5),Vector2(-2,0),Vector2(2,0),Vector2(-1,6)])

func _jewel(p: Vector2, scale: float, kind: String, coated: bool):
	canvas.draw_set_transform(p,0,Vector2.ONE*scale)
	var fill := Color("d82c47")
	var glint := Color("ffbc73")
	match kind:
		"empty":
			fill = Color("37222d")
		"Soul Heart":
			fill = Color("55dcff")
			glint = Color("eaffff")
		"Black Heart":
			fill = Color("362557")
			glint = Color("ce8fff")
		"Eternal Heart":
			fill = Color("ffe8ec")
			glint = Color.WHITE
			for side in [-1,1]:
				for i in 3:
					canvas.draw_line(Vector2(side*8,-2+i*2.7),Vector2(side*(16-i*1.6),-6+i*3.4),IVORY,2.4,true)
			canvas.draw_arc(Vector2(0,-9),4,0,TAU,16,Color("ffdc86"),1.8,true)
	canvas.draw_colored_polygon(CUT,fill)
	canvas.draw_colored_polygon(FACET,fill.darkened(.31))
	if kind=="Black Heart":
		canvas.draw_polyline(RIM,Color("926aac"),1.12,true)
		canvas.draw_polyline(FISSURE,glint,2.04,true)
	elif kind=="empty":
		canvas.draw_polyline(RIM,Color("84606b"),1.16,true)
	elif kind=="Soul Heart":
		_diamond(Vector2.ZERO,3.54,glint)
		canvas.draw_line(Vector2(-5,0),Vector2(5,0),glint,1.32,true)
	else:
		canvas.draw_line(Vector2(-7,-3),Vector2(-4,-5.3),glint,2.3,true)
	if coated:
		canvas.draw_polyline(RIM,Color("ffc34e"),2.32,true)
		canvas.draw_line(Vector2(-7,-8),Vector2(-3,-8),Color("fff2bd"),2.23,true)
		_diamond(Vector2(0,-6),2.72,Color("fff2bd"))
	canvas.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func _vitals(vitality,details: bool) -> int:
	var hp: int = stats[0]
	var cap: int = stats[1]
	var armor: Array = vitality.armor
	var eternal: bool = vitality.eternal
	var gold: int = vitality.golden
	var start := hp+armor.size()-gold
	var slots := cap+armor.size()+int(eternal)
	var rows := 1 if slots<=12 else 2
	var shift := 15*(rows-1)
	var top := (590 if details else 642)-shift
	_plate(Rect2(24,top,312,696-top))
	# Keep short armor rows together. Long runs wrap red containers first.
	var first := slots if rows==1 else maxi(12,ceili(slots*.5))
	if rows==2 and cap<=12:
		first = cap
	var spacing := minf(25.,278./maxi(1,maxi(first,slots-first)))
	var scale := minf(.98,spacing*.0395)
	for i in slots:
		var second := i>=first
		var col := i-first if second else i
		var count := slots-first if second else first
		var x := 180+(col-(count-1)*.5)*spacing
		var y := (614 if details else 669) if rows==1 else top+(41 if second else 18)+(0 if details else 5)
		var kind := "red" if i<hp else "empty"
		var coated := i<hp and i>=start
		if i>=cap+armor.size():
			kind = "Eternal Heart"
		elif i>=cap:
			kind = armor[i-cap]
			coated = hp+i-cap>=start
		var seal := kind=="Eternal Heart"
		_jewel(Vector2(roundf(x),y),scale*(.73 if seal else 1.),kind,coated)
	return shift
