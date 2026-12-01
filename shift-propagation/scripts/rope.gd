@tool
class_name Rope
extends Node2D

var display_only = false

var curpoints := PackedVector2Array()
var prevpoints := PackedVector2Array()
var paused := false

var holding: Node2D = null
var anchoridx: int = 0
var startclickloc: Vector2
var startpos: Vector2

var forcefact = 1000
var velfact = 10

var goalpos = null
var stretched = false

var curlength = 0

@export var length: float = 200.0:
	set(value):
		length = value
		if Engine.is_editor_hint():
			_rebuild_preview()

@export var numpoints: int = 30:
	set(value):
		numpoints = max(2, value)
		_rebuild_preview()

@export var iters: int = 60
@export var colcheckfreq: int = 2
@export var damping: float = 0.98
## Controls how aggressively existing stretch is pulled back per frame (0.1 to 0.4).
@export_range(0.05, 0.5, 0.01) var baumgarte: float = 0.2

@export var ropewidth: float = 12.0:
	set(value):
		ropewidth = value
		if query and query.shape:
			query.shape.radius = ropewidth * 0.5
		queue_redraw()

@export var endpointrad: float = 12.0:
	set(value):
		endpointrad = value
		queue_redraw()

var g: float
var anchor1: Node2D
var anchor2: Node2D

var object1: Node2D = null:
	set(newval):
		object1 = newval
		updateexcludes()

var object2: Node2D = null:
	set(newval):
		object2 = newval
		updateexcludes()

var query: PhysicsShapeQueryParameters2D


func _ready() -> void:
	
	z_index = 1
	
	g = ProjectSettings.get_setting("physics/2d/default_gravity")
	
	anchor1 = Node2D.new()
	anchor2 = Node2D.new()
	
	_init_points()
	
	var circ := CircleShape2D.new()
	circ.radius = ropewidth * 0.5
	query = PhysicsShapeQueryParameters2D.new()
	query.shape = circ
	query.collision_mask = 1 << 1
		
	updateexcludes()
	queue_redraw()
	
	if Engine.is_editor_hint():
		set_physics_process(false)
		set_process_input(false)
		set_process(false)


#func _exit_tree() -> void:
	#if is_instance_valid(anchor1) and not anchor1.is_inside_tree():
		#anchor1.queue_free()
	#if is_instance_valid(anchor2) and not anchor2.is_inside_tree():
		#anchor2.queue_free()


func _init_points() -> void:
	curpoints.clear()
	prevpoints.clear()
	var loc := global_position
	var seglen := length / (numpoints - 1)
	var lastang := 0.0
	for i in range(numpoints):
		curpoints.append(loc)
		prevpoints.append(loc)
		var ang := lastang + 2.0 * (randf() - 0.5) * 0.5 * PI
		loc += Vector2(cos(ang), sin(ang)) * seglen
		lastang = ang
		
	anchor1.global_position = curpoints[0]
	anchor2.global_position = curpoints[curpoints.size() - 1]


func _rebuild_preview() -> void:
	if not is_node_ready():
		return
	_init_points()
	queue_redraw()


func unfreeze() -> void:
	paused = false


func freeze_body() -> void:
	paused = true


func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		set_process_input(false)
		set_process(false)
		return
		
	if not paused:
		var n := curpoints.size()
		var seglen := length / (n - 1)
		var before_update := curpoints.duplicate()
		
		# 1. Verlet integration
		for i in range(n):
			var diff = curpoints[i] - prevpoints[i]
			curpoints[i] += diff * damping + Vector2(0, 1) * g * dt * dt
				
		var a1_pos := anchor1.global_position
		var a2_pos := anchor2.global_position
		if holding != null:
			if anchoridx == 1:
				a1_pos = goalpos
			else:
				a2_pos = goalpos
		curpoints[0] = a1_pos
		curpoints[n - 1] = a2_pos
		
		var space_state := get_world_2d().direct_space_state
		
		# 2. Distance & collision constraints
		for i in range(iters):
			for j in range(n - 1):
				var i1: int
				var i2: int
				if i % 2 == 0:
					i1 = j
					i2 = i1 + 1
				else:
					i1 = n - j - 1
					i2 = i1 - 1
				var p1 := curpoints[i1]
				var p2 := curpoints[i2]
				var diff := p2 - p1
				var l := diff.length()
				if l > seglen:
					var nudge := (l - seglen) * 0.5
					var unit := diff / l
					curpoints[i1] = p1 + unit * nudge
					curpoints[i2] = p2 - unit * nudge
			
			if holding != null:
				if anchoridx == 1:
					curpoints[n - 1] = a2_pos
				else:
					curpoints[0] = a1_pos
			else:
				curpoints[0] = a1_pos
				curpoints[n - 1] = a2_pos
			
			if (i % colcheckfreq == 0) or (i == iters - 1):
				for j in range(1, n - 1):
					query.transform.origin = curpoints[j]
					var info = space_state.get_rest_info(query)
					if info:
						var body = instance_from_id(info.collider_id)
						if body == object1 or body == object2:
							continue
						var diff = curpoints[j] - info.point
						var l = diff.length()
						if l < ropewidth * 0.5:
							var pushdist = ropewidth * 0.5 - l
							var unit = info.normal
							curpoints[j] += pushdist * unit
							if i == iters - 1:
								if body is RigidBody2D and l > 2:
									var vel = get_point_vel(body, info.point).dot(-unit)
									var r = info.point - body.global_position
									var inv_m = 1.0 / body.mass
									var state = PhysicsServer2D.body_get_direct_state(body.get_rid())
									var inv_i = state.inverse_inertia
									var rcn = r.cross(-unit)
									var k = inv_m + rcn * rcn * inv_i
									var goalvel = pushdist * 0.1 / dt
									body.apply_impulse(-unit * (goalvel - vel) / k, info.point - body.global_position)
							
					#var contacts := space_state.collide_shape(query, 1)
					#if contacts.size() >= 2:
						#curpoints[j] += contacts[1] - contacts[0]
						#
		
		# 3. Shared two-body effective-mass impulse constraint
		_apply_rope_impulse(a1_pos, a2_pos, dt)
		
		if holding != null:
			var dist
			if anchoridx == 1:
				dist = (curpoints[0] - goalpos).length()
			else:
				dist = (curpoints[-1] - goalpos).length()
			if dist < 10:
				stretched = false
		
		prevpoints = before_update
	
	queue_redraw()


func _apply_rope_impulse(a1_pos: Vector2, a2_pos: Vector2, dt: float) -> void:
	

	var n := curpoints.size()
	var total_len := 0.0
	for i in range(n - 1):
		total_len += (curpoints[i + 1] - curpoints[i]).length()

	curlength = total_len

	var stretch_px := total_len - length
	
	#if stretch_px < 1.0:
		#stretched = false
	
	if stretch_px <= 5.0:
		return
		
	if stretch_px > 10.0:
		stretched = true

	var rb1 := object1 as RigidBody2D
	var rb2 := object2 as RigidBody2D
	if rb1 == null and rb2 == null:
		return

	# Pull directions pointing inward along the rope from each anchor
	var dir1 := (curpoints[1] - curpoints[0]).normalized()
	var dir2 := (curpoints[n - 2] - curpoints[n - 1]).normalized()

	var k1 := 0.0
	var vel1 := 0.0
	var r1 := Vector2.ZERO
	if rb1 != null:
		r1 = a1_pos - rb1.global_position
		vel1 = get_point_vel(rb1, a1_pos).dot(dir1)
		var inv_m1 := 1.0 / rb1.mass
		var state1 := PhysicsServer2D.body_get_direct_state(rb1.get_rid())
		var inv_i1 := state1.inverse_inertia if state1 != null else 0.0
		var rcn1 := r1.cross(dir1)
		k1 = inv_m1 + rcn1 * rcn1 * inv_i1

	var k2 := 0.0
	var vel2 := 0.0
	var r2 := Vector2.ZERO
	if rb2 != null:
		r2 = a2_pos - rb2.global_position
		vel2 = get_point_vel(rb2, a2_pos).dot(dir2)
		var inv_m2 := 1.0 / rb2.mass
		var state2 := PhysicsServer2D.body_get_direct_state(rb2.get_rid())
		var inv_i2 := state2.inverse_inertia if state2 != null else 0.0
		var rcn2 := r2.cross(dir2)
		k2 = inv_m2 + rcn2 * rcn2 * inv_i2

	var total_k := k1 + k2
	if total_k <= 0.0:
		return

	var effective_mass := 1.0 / total_k
	# Negative rel_vel means the two ends are separating along the rope
	var rel_vel := vel1 + vel2
	var bias := (baumgarte / dt) * stretch_px
	var impulse_mag := (-rel_vel + bias) * effective_mass

	if impulse_mag > 0.0:
		if rb1 != null:
			rb1.apply_impulse(dir1 * impulse_mag, r1)
		if rb2 != null:
			rb2.apply_impulse(dir2 * impulse_mag, r2)


func _draw() -> void:
	
	if curpoints.size() < 2:
		return
		
	var localposes := PackedVector2Array()
	if display_only:
		localposes = curpoints
	else:
		for p in curpoints:
			localposes.append(to_local(p))
		
	var col = Color(1.0, 1.0, 1.0)
	if (curlength - length) > 10:
		col = Color(1.0, 0.4, 0.4)

	if object1 == null:
		draw_circle(localposes[0], endpointrad, col)
	else:
		draw_circle(localposes[0], endpointrad, Color.GREEN)
	if object2 == null:
		draw_circle(localposes[localposes.size() - 1], endpointrad, col)
	else:
		draw_circle(localposes[localposes.size() - 1], endpointrad, Color.GREEN)
	draw_polyline(localposes, col, ropewidth, true)


func updateexcludes() -> void:
	if query == null:
		return
	var arr: Array[RID] = []
	if object1 != null:
		arr.append(object1.get_rid())
	if object2 != null:
		arr.append(object2.get_rid())
	query.exclude = arr


func get_point_vel(obj: RigidBody2D, pt: Vector2) -> Vector2:
	var offset := pt - obj.global_position
	return obj.linear_velocity + obj.angular_velocity * Vector2(-offset.y, offset.x)


func process_click(clickloc: Vector2) -> bool:
	if (clickloc - anchor1.global_position).length() < endpointrad:
		holding = anchor1
		startpos = anchor1.global_position
		var parent := anchor1.get_parent()
		if parent != null:
			parent.remove_child(anchor1)
		object1 = null
		anchor1.global_position = startpos
		startclickloc = clickloc
		anchoridx = 1
		goalpos = startpos
		return true
	elif (clickloc - anchor2.global_position).length() < endpointrad:
		holding = anchor2
		startpos = anchor2.global_position
		var parent := anchor2.get_parent()
		if parent != null:
			parent.remove_child(anchor2)
		object2 = null
		anchor2.global_position = startpos
		startclickloc = clickloc
		anchoridx = 2
		goalpos = startpos
		return true
	return false


func mouseupdate(loc: Vector2) -> void:
	if holding != null:
		var pregoal = startpos + loc - startclickloc
		if anchoridx == 1:
			var diff = pregoal - curpoints[0]
			var l = diff.length()
			if stretched:
				goalpos = curpoints[0] + 20 * diff / l
				#diff = (pregoal - curpoints[0]).length()
				#if diff < 10:
					#stretched = false
			else:
				goalpos = pregoal
			anchor1.global_position = curpoints[0]
		else:
			var diff = pregoal - curpoints[-1]
			var l = diff.length()
			if stretched:
				goalpos = curpoints[-1] + 20 * diff / l
				#diff = (pregoal - curpoints[-1]).length()
				#if diff < 10:
					#stretched = false
			else:
				goalpos = pregoal
			anchor2.global_position = curpoints[-1]


func release() -> void:
	if holding == null:
		return
	var space_state := get_world_2d().direct_space_state
	query.transform.origin = holding.global_position
	query.shape.radius = endpointrad
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.collision_mask = -1
	query.exclude = [] # Allow attaching both anchors to the same body if needed
	var results := space_state.intersect_shape(query)
	
	# Restore rope collision radius
	query.shape.radius = ropewidth * 0.5
	query.collision_mask = 1 << 1
	
	if results.size() > 0:
		var result: Node2D = results[0].collider
		var globalpos := holding.global_position
		result.add_child(holding)
		holding.global_position = globalpos
		if anchoridx == 1:
			object1 = result
		else:
			object2 = result
	else:
		if anchoridx == 1:
			object1 = null
		elif anchoridx == 2:
			object2 = null
		updateexcludes()
	holding = null
	
func get_bound_rect():
	var p1 = curpoints[0]
	var minx = p1.x
	var maxx = p1.x
	var miny = p1.y
	var maxy = p1.y
	for p in curpoints:
		if p.x > maxx:
			maxx = p.x
		elif p.x < minx:
			minx = p.x
		if p.y > maxy:
			maxy = p.y
		elif p.y < miny:
			miny = p.y
	return [minx, miny, (maxx - minx), (maxy - miny)]
	
func valid_pos(dummy1=0, dummy2=0):
	return true
	
func start_display():
	display_only = false
	for i in range(len(curpoints)):
		curpoints[i] += global_position
		prevpoints[i] += global_position
	anchor1.global_position = curpoints[0]
	anchor2.global_position = curpoints[-1]

func disable_collision():
	display_only = true

func enable_collision():
	start_display()
	
func set_points(val):
	curpoints = val.duplicate()
	zero_vels()
	
func zero_vels():
	prevpoints = curpoints.duplicate()
	
func increase_length():
	length += 5

func decrease_length():
	length -= 5
