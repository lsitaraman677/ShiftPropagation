@tool
extends Node2D

class_name Platform

@export var width = 100:
	set(val):
		width = val
		update()
@export var height = 20:
	set(val):
		height = val
		update()
@export_range(-360.0, 360.0, 0.1, "radians_as_degrees") var initialrot: float = 0.0:
	set(val):
		initialrot = val
		update()

@export var mass = 1

var pivot
var collisionshape
var colorrect
var rigidbody
var dummystatic
var a2d
var a2d_rect

var startpos
var startclick
var startrot
var piv

func _ready():
	rigidbody = RigidBody2D.new()
	rigidbody.freeze_mode = RigidBody2D.FREEZE_MODE_STATIC
	dummystatic = StaticBody2D.new()
	add_child(rigidbody)
	rigidbody.rotation = initialrot
	rigidbody.mass = mass
	add_child(dummystatic)

	collisionshape = CollisionShape2D.new()
	collisionshape.shape = RectangleShape2D.new()
	collisionshape.shape.size = Vector2(width, height)

	colorrect = ColorRect.new()
	colorrect.position = -0.5 * Vector2(width, height)
	colorrect.size = Vector2(width, height)
	var script = GDScript.new()
	script.source_code = """
@tool
extends ColorRect
func _draw():
	var height = get_parent().get_parent().height
	draw_circle(size * 0.5, height * 0.25, Color.BLACK)
	"""
	script.reload()
	colorrect.set_script(script)

	rigidbody.add_child(collisionshape)
	rigidbody.add_child(colorrect)

	pivot = PinJoint2D.new()
	add_child(pivot)
	pivot.node_a = pivot.get_path_to(rigidbody)
	pivot.node_b = pivot.get_path_to(dummystatic)

	if not Engine.is_editor_hint():
		var rigidbodyscript = GDScript.new()
		rigidbodyscript.source_code = Globals.noforcefrozen
		rigidbodyscript.reload()
		rigidbody.set_script(rigidbodyscript)

	a2d = Area2D.new()
	rigidbody.add_child(a2d)
	a2d_rect = CollisionShape2D.new()
	a2d_rect.shape = RectangleShape2D.new()
	a2d_rect.shape.size = Vector2(width, height)
	a2d.add_child(a2d_rect)

	colorrect.queue_redraw()
	queue_redraw()

	if Engine.is_editor_hint():
		set_physics_process(false)
		set_process_input(false)
		set_process(false)
	else:
		set_physics_process(true)
		set_process_input(true)
		set_process(true)

func _process(dt):
	if Engine.is_editor_hint():
		set_physics_process(false)
		set_process_input(false)
		set_process(false)
		return
	colorrect.queue_redraw()

func update():
	if not is_node_ready():
		return

	rigidbody.rotation = initialrot
	collisionshape.shape.size = Vector2(width, height)
	a2d_rect.shape.size = Vector2(width, height)
	colorrect.position = -0.5 * Vector2(width, height)
	colorrect.size = Vector2(width, height)

	colorrect.queue_redraw()
	queue_redraw()

func process_click(clickloc):
	if (clickloc - global_position).length() < width * 0.25:
		startpos = global_position
		startclick = clickloc
		startrot = global_rotation
		piv = false
		rigidbody.freeze = true
		return true
	else:
		if is_point_in_collision_shape(clickloc, collisionshape):
			startpos = global_position
			startclick = clickloc
			startrot = global_rotation
			piv = true
			rigidbody.freeze = true
			return true
		else:
			return false

func mouseupdate(loc):
	if piv:
		var curdiff = loc - global_position
		var ang = atan2(curdiff.y, curdiff.x)
		var startdiff = startclick - global_position
		var initialang = atan2(startdiff.y, startdiff.x)
		global_rotation = startrot + ang - initialang
	else:
		global_position = startpos + loc - startclick
	if valid_pos():
		modulate = Color(1.0, 1.0, 1.0)
	else:
		modulate = Color(1.0, 0.6, 0.6)

func release():
	if not valid_pos():
		global_position = startpos
		global_rotation = startrot
	modulate = Color(1.0, 1.0, 1.0)
	startpos = null
	startclick = null
	startrot = null

func is_point_in_collision_shape(global_pt: Vector2, col_shape: CollisionShape2D) -> bool:
	if col_shape.disabled or col_shape.shape == null:
		return false

	var parent := col_shape.get_parent()
	if not (parent is CollisionObject2D):
		return false

	var space_state := col_shape.get_world_2d().direct_space_state
	var query := PhysicsPointQueryParameters2D.new()
	query.position = global_pt
	query.collide_with_bodies = parent is PhysicsBody2D
	query.collide_with_areas = parent is Area2D
	query.collision_mask = parent.collision_layer

	var hits := space_state.intersect_point(query)
	for hit in hits:
		if hit.collider == parent and hit.shape == col_shape.get_index():
			return true
	return false

func freeze_body():
	rigidbody.freeze = true

func unfreeze():
	rigidbody.freeze = false

func get_bound_rect():
	var unit = Vector2(cos(rotation), sin(rotation))
	var p1 = Vector2.ZERO - 0.5 * (width + height) * unit
	var p2 = Vector2.ZERO + 0.5 * (width + height) * unit
	var minx
	var maxx
	var miny
	var maxy
	if p1.x > p2.x:
		minx = p2.x
		maxx = p1.x
	else:
		minx = p1.x
		maxx = p2.x
	if p1.y > p2.y:
		miny = p2.y
		maxy = p1.y
	else:
		miny = p1.y
		maxy = p2.y
	miny -= 0.5 * height
	maxy += 0.5 * height
	return [minx, miny, (maxx - minx), (maxy - miny)]

func valid_pos(ropes = null, bouncers = null):
	if ropes == null:
		ropes = get_parent().ropes
	if bouncers == null:
		bouncers = get_parent().bouncers
	for r in ropes:
		if (r.curlength - r.length) > 20:
			return false
	for b in bouncers:
		if a2d.overlaps_area(b.a2d):
			return false
	var bodies = a2d.get_overlapping_bodies()
	return len(bodies) < 2

func disable_collision():
	rigidbody.collision_layer = 0

func enable_collision():
	rigidbody.collision_layer = 1

func get_rigid_body():
	return rigidbody

func zero_vels():
	rigidbody.linear_velocity = Vector2.ZERO
	rigidbody.angular_velocity = 0.0
	PhysicsServer2D.body_set_state(rigidbody.get_rid(), PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2.ZERO)
	PhysicsServer2D.body_set_state(rigidbody.get_rid(), PhysicsServer2D.BODY_STATE_ANGULAR_VELOCITY, 0.0)
