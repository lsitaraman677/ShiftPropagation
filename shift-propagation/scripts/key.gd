extends RigidBody2D

@warning_ignore_start("native_method_override")

func freeze_body():
	self.freeze = true
	
func unfreeze():
	self.freeze = false
	
func reachedgoal(other):
	return $Area2D.overlaps_area(other)
	

func get_rigid_body():
	return self

func zero_vels() -> void:
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2.ZERO)
	PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_ANGULAR_VELOCITY, 0.0)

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
	
