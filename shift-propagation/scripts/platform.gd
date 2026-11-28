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

var collisionshape
var colorrect

func _ready():
	
	var rigidbody = RigidBody2D.new()
	var dummystatic = StaticBody2D.new()
	add_child(rigidbody)
	add_child(dummystatic)
	collisionshape = CollisionShape2D.new()
	collisionshape.shape = RectangleShape2D.new()
	collisionshape.shape.size = Vector2(width, height)
	colorrect = ColorRect.new()
	colorrect.position = -0.5 * Vector2(width, height)
	colorrect.size = Vector2(width, height)
	rigidbody.add_child(collisionshape)
	rigidbody.add_child(colorrect)
	var pivot = PinJoint2D.new()
	pivot.node_a = rigidbody.get_path()
	pivot.node_b = dummystatic.get_path()
	add_child(pivot)
	
	queue_redraw()
	
func _process(dt):
	if Engine.is_editor_hint():
		return
	queue_redraw()
	
func _draw():
	draw_circle(Vector2.ZERO, height*0.25, Color.BLACK)
	
func update():
	if not is_node_ready():
		return
	
	collisionshape.shape.size = Vector2(width, height)
	colorrect.position = -0.5 * Vector2(width, height)
	colorrect.size = Vector2(width, height)
	
	queue_redraw()
	
	
