@tool
extends Node2D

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
		$RigidBody2D/CollisionShape2D.shape.size = Vector2(width, height)
		$RigidBody2D/ColorRect.size = Vector2(width, height)
		$RigidBody2D/ColorRect.position = -Vector2(width, height) * 0.5
		$RigidBody2D/Area2D/CollisionShape2D.shape.size = Vector2(width, height)

func _ready():
	$RigidBody2D.freeze_mode = RigidBody2D.FREEZE_MODE_STATIC
	$RigidBody2D/CollisionShape2D.shape.size = Vector2(width, height)
	$RigidBody2D/ColorRect.size = Vector2(width, height)
	$RigidBody2D/ColorRect.position = -Vector2(width, height) * 0.5
	$RigidBody2D/Area2D/CollisionShape2D.shape.size = Vector2(width, height)

func process_click(clickloc):
	if is_point_in_collision_shape(clickloc, $RigidBody2D/CollisionShape2D):
		startclick = clickloc
		startpos = global_position
		$RigidBody2D.freeze = true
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
		#$RigidBody2D.freeze = false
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

func freeze():
	#pass
	$RigidBody2D.freeze = true
	
func unfreeze():
	#pass
	$RigidBody2D.freeze = false
	
func is_valid_pos(ropes = null, bouncers = null):
	if ropes == null:
		ropes = get_parent().ropes
	if bouncers == null:
		bouncers = get_parent().bouncers
	for r in ropes:
		if (r.curlength - r.length) > 20:
			return false
	for b in bouncers:
		if $RigidBody2D/Area2D.overlaps_area(b.a2d):
			return false
	var bodies = $RigidBody2D/Area2D.get_overlapping_bodies()
	return len(bodies) < 2
	
func iambox():
	pass
	
func disable_collision():
	$RigidBody2D.collision_layer = 0

func enable_collision():
	$RigidBody2D.collision_layer = 1
	
