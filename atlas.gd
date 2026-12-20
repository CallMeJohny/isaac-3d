extends "res://hud.gd"

var layout := {}
var expanded := false
var direction := 0.0

func show_plan(plan,cell,yaw,big):
	layout = plan
	here = cell
	expanded = big
	direction = yaw
	canvas.queue_redraw()

func _paint():
	if layout.is_empty():
		return
	var center = Vector2(640,350) if expanded else Vector2(1148,598)
	if expanded:
		canvas.draw_rect(Rect2(0,0,1280,720),Color("0b0509e7"))
		_plate(Rect2(211,43,858,634))
		_label("DEPTH MAP",Vector2(640,89),700,30,GOLD)
		_label("North ↑    M  Market     S  Sacrifice     V  Vault     R  Rest",Vector2(640,133),460,15,MUTED)
		_label("Gold  •  Altar       Red  •  Boss       Green  •  Cleared",Vector2(640,595),780,18,IVORY)
		_label("M   /   Close map",Vector2(640,635),480,16,GOLD)
	else:
		_plate(Rect2(1040,505,216,191))
		_label("M   /   MAP",Vector2(1148,677),185,14,GOLD)
		center.y -= 11
	var low = Vector2.ZERO
	var high = Vector2.ZERO
	for cell in layout:
		low = low.min(Vector2(cell))
		high = high.max(Vector2(cell))
	var step = minf(110 if expanded else 44,(400.0 if expanded else 143.0)/maxf(high.x-low.x+1,high.y-low.y+1))
	var offset = center-(high+low)*step*0.5
	for cell in layout:
		var p = offset+Vector2(cell)*step
		for d in [Vector2i.RIGHT,Vector2i.DOWN]:
			if layout.has(cell+d):
				canvas.draw_line(p,p+Vector2(d)*step,BRASS,step*0.1)
	for cell in layout:
		var node = layout[cell]
		var p = offset+Vector2(cell)*step
		var r = Rect2(p-Vector2.ONE*step*0.32,Vector2.ONE*step*0.64)
		var boss = node.type in [3,6] and not node.done
		canvas.draw_rect(r,Color("236454") if node.done else (Color("87172a") if boss else Color("443441")))
		canvas.draw_rect(r,IVORY if cell==here else BRASS,false,2 if cell==here else 1)
		if boss:
			for side in [-1,1]:
				var v = Vector2(side,1)*step*0.16
				canvas.draw_line(p-v,p+v,IVORY,2)
		if node.mode!="" and cell!=here:
			_label({"Blood Market":"M","Sacrifice":"S","Locked Vault":"V","Rest Chamber":"R"}[node.mode],p,step*0.65,20 if expanded else 11,IVORY)
		if node.gift!="":
			_diamond(p+Vector2(0.25,-0.25)*step,step*0.13,GOLD)
		if cell==here:
			var nose = Vector2.UP.rotated(-direction)*step*0.29
			var wing = nose.orthogonal()*0.61
			canvas.draw_colored_polygon(PackedVector2Array([p+nose,p-nose*0.62+wing,p-nose*0.62-wing]),Color("83faff"))
