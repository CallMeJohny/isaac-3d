extends "res://hud.gd"

func _paint():
	if stats.is_empty():
		return
	_plate(Rect2(24,612,312,84))
	for i in stats[1]:
		_heart(Vector2(48+i*24,638),10.5,i<stats[0])
	_label("DASH",Vector2(75,671),76,14,GOLD)
	_bar(Rect2(122,668,191,6),stats[4],GOLD)
	_plate(Rect2(24,24,176,50))
	_label("ROOMS   %d  /  %d" % [stats[2],stats[3]],Vector2(112,49),155,18,IVORY)
	var unique = []
	for gift in stats[7]:
		if gift not in unique:
			unique.append(gift)
	for i in unique.size():
		var p := Vector2(1088,44+i*46)
		var title:String = unique[i]
		var count = stats[7].count(title)
		_plate(Rect2(p-Vector2(23,19),Vector2(190,38)))
		_icon(p,title)
		_label(title.to_upper()+(" ×%d" % count if count>1 else ""),p+Vector2(87,0),138,15,IVORY)
	if stats[5]!="":
		_plate(Rect2(466,75,348,46))
		_label(stats[5],Vector2(640,91),300,15,IVORY)
		_bar(Rect2(486,104,308,5),stats[6],BLOOD)

func _icon(p:Vector2,title:String) -> void:
	var c := Color(preload("relics.gd").HUES.get(title,"ffcf79"))
	match title:
		"Split":
			for s in [-1,1]:
				canvas.draw_line(p+Vector2(0,10),p+Vector2(8*s,-8),c,3,true)
				_diamond(p+Vector2(s*8,-7),5,c)
		"Brimstone":
			canvas.draw_circle(p+Vector2(0,3),9,c)
			canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-9,2),p+Vector2(-7,-8),p+Vector2(-3,-3),p+Vector2(2,-13),p+Vector2(9,3)]),c)
			_diamond(p+Vector2(0,5),5,GOLD)
		"Frost":
			for i in 6:
				var ray := Vector2.UP.rotated(TAU*i/6)
				canvas.draw_line(p,p+ray*13,c,2,true)
				for s in [-1,1]:
					canvas.draw_line(p+ray*6,p+ray*10+ray.orthogonal()*s*4,c,1.8,true)
		"Thorn":
			canvas.draw_line(p+Vector2(-6,11),p+Vector2(6,-11),c,3,true)
			for i in 3:
				var q := p+Vector2(-2,4)*(i-1)
				canvas.draw_line(q,q+Vector2(-5,-6),c,2,true)
				canvas.draw_line(q,q+Vector2(8,-1),c,2,true)
		"Leech":
			for s in [-1,1]:
				canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(2*s,-8),p+Vector2(11*s,-8),p+Vector2(6*s,7)]),c)
				canvas.draw_circle(p+Vector2(6*s,10),2,BLOOD)
		"Echo":
			for radius in [3,7,11]:
				canvas.draw_arc(p,radius,0,TAU,32,c,1.7,true)
		"Clot":
			for i in 7:
				canvas.draw_circle(p+Vector2.UP.rotated(i*TAU/7)*7,5,c)
			canvas.draw_circle(p,6,Color("971430"))
			canvas.draw_circle(p+Vector2(-4,-6),2,IVORY)
		"Bile":
			canvas.draw_circle(p+Vector2(0,4),8,c)
			canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-7,1),p+Vector2(0,-12),p+Vector2(7,1)]),c)
			canvas.draw_circle(p+Vector2(-4,2),2,IVORY)
