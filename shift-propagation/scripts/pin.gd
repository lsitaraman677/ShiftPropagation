@tool
extends Node2D

@export var rad = 100.0:
	set(val):
		rad = val
		updatecircs()

var startpos = null
var startclick = null

func updatecircs():
	
	$StaticBody2D/CollisionShape2D.shape.radius = rad
	$Area2D/CollisionShape2D.shape.radius = rad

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
	if valid_pos():
		modulate = Color(1.0, 1.0, 1.0)
	else:
		modulate = Color(1.0, 0.6, 0.6)
	
func release():
	if not valid_pos():
		global_position = startpos
	modulate = Color(1.0, 1.0, 1.0)
	startpos = null
	startclick = null

func valid_pos():
	for r in get_parent().ropes:
		if (r.curlength - r.length) > 20:
			return false
	var bodies = $Area2D.get_overlapping_bodies()
	return len(bodies) < 2

func freeze():
	pass
	
func unfreeze():
	pass
