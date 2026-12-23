extends "res://hud.gd"

var readout := ["0","0","00:00","0",true]

func live(damage:float,rate:float,seconds:float,xp:int, grounded:bool) -> void:
	var fresh := [str(snappedf(damage,0.01)),str(snappedf(rate,0.01)),"%02d:%02d" % [floori(seconds/60),int(seconds)%60],str(xp),grounded]
	var game = get_parent()
	fresh.append_array([game.omens.curse,game.omens.status(game),game.omens.pocket])
	fresh.append_array([ceili(game.skill_left),game.kills,game.taken,int(game.dealt),game.reflect>0,game.sun_time>0,game.still>0])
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
	_plate(Rect2(24,590,312,106) if details else Rect2(24,642,312,54))
	var step := minf(24,286.0/maxi(1,stats[1]))
	for i in stats[1]:
		_heart(Vector2(180+(i-(stats[1]-1)*0.5)*step,614 if details else 669),step*0.43,i<stats[0])
	if details:
		if "Halo Shard" in game.items or "Black Seal" in game.items:
			var odds = game.Plan.chances(game.items)*100
			_plate(Rect2(24,183,276,36))
			_label("Angel %d%%    /    Devil %d%%"%[roundi(odds.x),roundi(odds.y)],Vector2(162,201),258,15,GOLD)
		canvas.draw_line(Vector2(39,634),Vector2(321,634),BRASS)
		_plate(Rect2(24,493,312,39))
		_label("%d kills    /    %d dealt    /    %d taken"%[game.kills,int(game.dealt),game.taken],Vector2(180,512),292,15,MUTED)
	var y = 561 if details else 612
	_plate(Rect2(24,y-20,312,40))
	var status = "Ready" if game.skill_left<=0 else "%ds"%ceili(game.skill_left)
	_label("RMB   /   "+game.V.SKILL[game.role]+"   /   "+("Reflect" if game.reflect>0 else status),Vector2(180,y),292,16,GOLD if game.skill_left<=0 else MUTED)
	for i in (4 if details else 0):
		var x := 69.0+74*i
		_label(["DMG / HIT","VOLLEYS/S","TIME","XP"][i],Vector2(x,650),70,12,GOLD)
		_label(readout[i],Vector2(x,673),68,18,IVORY)
	if not readout[4]:
		_label("AIRBORNE",Vector2(180,472),125,14,GOLD)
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
