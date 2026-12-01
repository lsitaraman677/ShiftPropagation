extends Node

const noforcefrozen: String = '''
extends RigidBody2D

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
'''

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(node: Node) -> void:
	if node is ColorRect:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
