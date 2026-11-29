extends Node2D

@export var rad = 100.0

var startpos = null
var startclick = null

func _ready():
	$StaticBody2D/CollisionShape2D.shape.radius = rad
	$Area2D/CollisionShape2D.shape.radius = rad

func process_click(clickloc):
	if (clickloc - global_position).length() < rad:
		startpos = global_position
		startclick = clickloc
		return true
	return false
	
func mouseupdate(loc):
	if startpos != null:
		global_position = startpos + loc - startclick
	var bodies = $Area2D.get_overlapping_bodies()
	if len(bodies) >= 2:
		modulate = Color(1.0, 0.7, 0.7)
	else:
		modulate = Color(1.0, 1.0, 1.0)
	
func release():
	var bodies = $Area2D.get_overlapping_bodies()
	if len(bodies) >= 2:
		global_position = startpos
	modulate = Color(1.0, 1.0, 1.0)
	startpos = null
	startclick = null
	
func freeze():
	pass
	
func unfreeze():
	pass
