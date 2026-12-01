@tool
extends RigidBody2D

var startpos = null
var startclick = null

@export var width = 100:
	set(val):
		width = val
		updaterects()
@export var height = 100:
	set(val):
		height = val
		updaterects()

func updaterects():
	if is_node_ready():
		$CollisionShape2D.shape.size = Vector2(width, height)
		$ColorRect.size = Vector2(width, height)
		$ColorRect.position = -Vector2(width, height) * 0.5
		$Area2D/CollisionShape2D.shape.size = Vector2(width, height)

func _ready():
	freeze_mode = RigidBody2D.FREEZE_MODE_STATIC
	updaterects()

func process_click(clickloc):
	if is_point_in_collision_shape(clickloc, $CollisionShape2D):
		startclick = clickloc
		startpos = global_position
		freeze = true
		return true
	return false
	
func mouseupdate(loc):
	if startpos != null:
		global_position = startpos + loc - startclick
		if not is_valid_pos():
			modulate = Color(1.0, 0.6, 0.6)
		else:
			modulate = Color(1.0, 1.0, 1.0)
	
func release():
	if not is_valid_pos():
		global_position = startpos
	#else:
		#freeze = false
	startpos = null
	startclick = null
	modulate = Color(1.0, 1.0, 1.0)
	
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
	freeze = true
	
func unfreeze():
	freeze = false
	
func is_valid_pos(ropes = null, bouncers = null):
	if ropes == null:
		ropes = get_parent().ropes
	if bouncers == null:
		bouncers = get_parent().bouncers
	for r in ropes:
		if (r.curlength - r.length) > 10:
			return false
	for b in bouncers:
		if $Area2D.overlaps_area(b.a2d):
			return false
	var bodies = $Area2D.get_overlapping_bodies()
	return len(bodies) < 2
	
func iambox():
	pass
	
func disable_collision():
	collision_layer = 0

func enable_collision():
	collision_layer = 1
	
func zero_vel():
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0

@warning_ignore_start("native_method_override")

func apply_central_force(force: Vector2) -> void:
	if freeze:
		return
	super.apply_central_force(force)

func apply_force(force: Vector2, pos: Vector2 = Vector2.ZERO) -> void:
	if freeze:
		return
	super.apply_force(force, pos)

func apply_torque(torque: float) -> void:
	if freeze:
		return
	super.apply_torque(torque)

func apply_central_impulse(impulse: Vector2 = Vector2.ZERO) -> void:
	if freeze:
		return
	super.apply_central_impulse(impulse)

func apply_impulse(impulse: Vector2, pos: Vector2 = Vector2.ZERO) -> void:
	if freeze:
		return
	super.apply_impulse(impulse, pos)

func apply_torque_impulse(torque: float) -> void:
	if freeze:
		return
	super.apply_torque_impulse(torque)

func add_constant_central_force(force: Vector2) -> void:
	if freeze:
		return
	super.add_constant_central_force(force)

func add_constant_force(force: Vector2, pos: Vector2 = Vector2.ZERO) -> void:
	if freeze:
		return
	super.add_constant_force(force, pos)

func add_constant_torque(torque: float) -> void:
	if freeze:
		return
	super.add_constant_torque(torque)

func get_rigid_body():
	return self
	
func zero_vels() -> void:
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2.ZERO)
	PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_ANGULAR_VELOCITY, 0.0)
