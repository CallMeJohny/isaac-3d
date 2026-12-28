extends RefCounted

# Fractions along the whole physics step. The nearest contact wins.
static func sphere(start:Vector3,step:Vector3,center:Vector3,r:float) -> float:
	var rel = start-center
	var c = rel.length_squared()-r*r
	if c<=0:
		return 0
	var a = step.length_squared()
	var b = step.dot(rel)
	var disc = b*b-a*c
	if b>=0 or disc<0 or a<0.0000001:
		return INF
	return (-b-sqrt(disc))/a

static func trace(g,start:Vector3,step:Vector3,r:float,mine:bool):
	var hit = {t=INF,normal=Vector3.ZERO,kind="",point=start+step}
	var limit = Vector3(g.bounds.x,94.0 if g.flight else 6*g.architecture.scale.y,g.bounds.z)
	for axis in 3:
		if absf(step[axis])<0.000001:
			continue
		var sign_d = signf(step[axis])
		var edge = 0.0 if axis==1 and sign_d<0 else limit[axis]*sign_d
		var t = maxf(0,(edge-sign_d*r-start[axis])/step[axis])
		if t<=1.0 and t<hit.t:
			var normal = Vector3.ZERO
			normal[axis] = -sign_d
			hit = {t=t,normal=normal,kind="floor" if axis==1 else "wall",point=start+step*t}
	for o in g.obstacles:
		var radius = (0.85 if g.features.solids.has(o) else g.architecture.scale.x*0.68)+r
		var offset = Vector3(start.x-o.x,0,start.z-o.z)
		var drift = Vector3(step.x,0,step.z)
		if absf(offset.x)>radius+absf(step.x) or absf(offset.z)>radius+absf(step.z):
			continue
		var t = sphere(offset,drift,Vector3.ZERO,radius)
		if t>1.0:
			continue
		# An expanding shot may already touch the surface it just bounced off.
		if t==0 and start.y<=o.y+r and offset.dot(drift)>0:
			continue
		var normal = (offset+drift*t).normalized()
		if start.y+step.y*t>o.y+r:
			if step.y>=0:
				continue
			t = (o.y+r-start.y)/step.y
			if t>1.0 or (offset+drift*t).length_squared()>radius*radius:
				continue
			normal = Vector3.UP
		if t<hit.t:
			hit = {t=t,normal=normal if normal else -step.normalized(),kind="solid",point=start+step*t,block=o}
	for wall in g.features.barriers:
		var box = wall.grow(r)
		var point = box.intersects_segment(start,start+step)
		if point==null or step.is_zero_approx():
			continue
		var t = start.distance_to(point)/step.length()
		if t<hit.t:
			var delta = point-box.get_center()
			var axis = (delta.abs()/box.size).max_axis_index()
			var normal = Vector3.ZERO
			normal[axis] = signf(delta[axis])
			hit = {t=t,normal=normal,kind="partition",point=point}
	if mine:
		for target in g.features.targets:
			var t = sphere(start,step,target,0.54+r)
			if t<=1 and t<hit.t:
				hit = {t=t,normal=Vector3.UP,kind="switch",point=start+step*t,block=target}
	return hit

static func flash(g,point,normal,color):
	var fx = g.M.pivot(g.arena,point.x,point.y,point.z)
	for i in 4:
		var shard = g.M.part(fx,color,0,0,0,0.026,0.074,0.026,1.3,true)
		var v = (normal+Vector3(cos(i*2.4),sin(i*2.4),cos(i*4.8))*0.78)*0.28
		shard.rotation.z = i*1.9
		shard.create_tween().tween_property(shard,"position",v,0.16)
	var tween = fx.create_tween()
	tween.tween_property(fx,"scale",Vector3.ZERO,0.21).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(fx.queue_free)

static func resolve(g,shot,hit):
	var p = hit.point
	if hit.kind=="switch":
		g.features.shoot(g,hit.block)
		return true
	if hit.kind=="solid" and hit.block in g.features.rocks:
		g.features.strike(g,hit.block)
		if shot.get("cannon",false) and hit.block in g.features.rocks:
			g.features.strike(g,hit.block)
	else:
		g.score.effect("impact")
	flash(g,p,hit.normal,"9aefff")
	if "Kiln Brick" in g.items:
		g.burst(p,2.9,g.power()*shot.get("mult",1.0)*0.32)
		g.spark(p,Color.ORANGE_RED,0.6)
	if shot.bounce:
		shot.bounce = shot.get("extra_bank",false)
		shot.extra_bank = false
		shot.v = shot.v.bounce(hit.normal)
		shot.node.position = p+hit.normal*0.015
		preload("synergy.gd").bank(g,shot,hit.normal)
		if "Grave Compass" in g.items:
			g.track(shot,-1.01,1.0)
	elif "Mirror Seed" in g.items and not shot.get("returned",false):
		shot.returned = true
		shot.targets.clear()
		shot.mult = shot.get("mult",1.0)*0.55
		var returning = p.direction_to(shot.origin)
		shot.v = returning*shot.v.length() if returning else -shot.v
		shot.node.position = p+hit.normal*0.015
	else:
		return true
	shot.node.look_at(shot.node.position+shot.v,Vector3.RIGHT if absf(shot.v.normalized().y)>0.99 else Vector3.UP)
	return false
