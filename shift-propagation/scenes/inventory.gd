extends Node2D

@export var nodename: String

@export var rows: int = 1
@export var cols: int = 3

var boxperc = 0.84

var items = []

func _ready():
	pass

func add_item(classname, newnode):
	var botright = get_node(nodename)
	var wf = (botright.global_position.x - global_position.x) / cols
	var hf = (botright.global_position.y - global_position.y) / rows
	var w = wf * boxperc * boxperc
	var h = hf * boxperc * boxperc
	newnode.freeze()
	var prerect = newnode.get_bound_rect() # x, y, w, h
	var scalew = w / prerect[2]
	var scaleh = h / prerect[2]
	var scaleboth = scalew
	if scaleh < scalew:
		scaleboth = scaleh
	newnode.scale = Vector2(scaleboth, scaleboth)
	add_child(newnode)
	
	var curi = len(items)
	var x = (curi % cols) * wf + global_position.x
	var y = (curi / cols) * hf + global_position.y
	var xp = x + 0.5 * (wf - wf*boxperc*boxperc) - prerect[0] * scaleboth
	var yp = y + 0.5 * (hf - hf*boxperc*boxperc) - prerect[1] * scaleboth
	newnode.global_position = Vector2(xp, yp)
	
func _process(dt):
	queue_redraw()
	
func _draw():
	var botright = get_node(nodename)
	var wf = (botright.global_position.x - global_position.x) / cols
	var hf = (botright.global_position.y - global_position.y) / rows
	var w = wf * boxperc
	var h = hf * boxperc
	var offx = (wf - w) * 0.5
	var offy = (hf - h) * 0.5
	for r in range(rows):
		var y = r * hf + offy
		for c in range(cols):
			var x = c * wf + offx
			draw_rect(Rect2(x, y, w, h), Color(1, 1, 1, 0.5))
	draw_rect(Rect2(0, 0, wf * cols, hf * rows), Color(0, 0, 0), false, 3.0)
			
			
	
func clearbox(i):
	pass
	
	
