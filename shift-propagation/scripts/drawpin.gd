extends Node2D

func _process(dt):
	queue_redraw()
	
func _draw():
	var r = get_parent().shape.radius
	draw_circle(Vector2.ZERO, r, Color.SANDY_BROWN)
	
