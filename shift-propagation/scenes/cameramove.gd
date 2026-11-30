extends Camera2D

var vel = Vector2.ZERO
var force = 6000
var dampfact = 6

func _process(dt):
	
	var vec = Vector2.ZERO
	if Input.is_action_pressed("up"):
		vec += Vector2.UP
	if Input.is_action_pressed("down"):
		vec += Vector2.DOWN
	if Input.is_action_pressed("left"):
		vec += Vector2.LEFT
	if Input.is_action_pressed("right"):
		vec += Vector2.RIGHT
	
	vel += (vec * force - vel * dampfact) * dt
	
	position += vel * dt
