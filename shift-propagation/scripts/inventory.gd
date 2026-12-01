extends Node2D

@export var nodename: String

@export var rows: int = 1
@export var cols: int = 3

var holding = null
var off = null
var cent = null
var startloc = null
var startpos = null
var startscale = null

var boxperc = 0.84

var xp
var yp

var prerect

var items = []
var itembools = []
var holdingidx = -1

func _ready():
	pass

func add_item(newnode):
	var botright = get_node(nodename)
	var wf = (botright.global_position.x - global_position.x) / cols
	var hf = (botright.global_position.y - global_position.y) / rows
	var w = wf * boxperc * boxperc
	var h = hf * boxperc * boxperc
	var parent = newnode.get_parent()
	if parent:
		parent.remove_child(newnode)
	add_child(newnode)
	newnode.position = Vector2(400, 400)
	newnode.freeze_body()
	newnode.disable_collision()
	prerect = newnode.get_bound_rect() # x, y, w, h
	var scalew = w / prerect[2]
	var scaleh = h / prerect[3]
	var scaleboth = scalew
	if scaleh < scalew:
		scaleboth = scaleh
	print(prerect)
	print(w, ' ', h)
	print(scaleboth)
	if scaleboth < 1:
		newnode.scale = Vector2(scaleboth, scaleboth)
	else:
		scaleboth = 1
	
	var curi = len(items)
	var x = (curi % cols) * wf + global_position.x + wf * 0.5
	var y = (curi / cols) * hf + global_position.y + hf * 0.5
	var xmidr = (prerect[0] + prerect[2]*0.5) * scaleboth
	var ymidr = (prerect[1] + prerect[3]*0.5) * scaleboth
	xp = x - xmidr
	yp = y - ymidr
	newnode.global_position = Vector2(xp, yp)
	
	items.append(newnode)
	itembools.append(true)
	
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
	#draw_circle(Vector2(xp, yp) - global_position, 5.0, Color(0, 0, 0))
	#draw_rect(Rect2(prerect[0], prerect[1], prerect[2], prerect[3]), Color(0, 0, 0), false, 3)
	
func clearbox(i):
	items[i].visible = false
	
func showall():
	for i in range(len(items)):
		items[i].visible = true
	
func process_click(clickloc):
	var loc = clickloc - global_position
	var botright = get_node(nodename)
	var wf = (botright.global_position.x - global_position.x) / cols
	var hf = (botright.global_position.y - global_position.y) / rows
	var r = int(loc.y / hf)
	var c = int(loc.x / wf)
	if loc.x < 0 or loc.y < 0 or r >= rows or c >= cols:
		return false
	var idx = r * cols + c
	if idx >= len(items) or not itembools[idx]:
		return false
	holding = items[idx]
	holdingidx = idx
	startpos = holding.position
	startscale = holding.scale
	cent = Vector2(c*wf, r*hf) + 0.5 * Vector2(wf, hf)
	off = (holding.position - cent) / holding.scale.x
	holding.scale = Vector2.ONE
	startloc = loc
	if holding.has_method("iampin"):
		holding.enable_collision()
	return true
	
func mouseupdate(mouseloc):
	var loc = mouseloc - global_position
	var newcent = cent + loc - startloc
	holding.position = newcent + off
	var parent = get_parent().get_parent()
	if holding.valid_pos(parent.ropes, parent.bouncers):
		holding.modulate = Color(1.0, 1.0, 1.0, 0.5)
	else:
		holding.modulate = Color(1.0, 0.6, 0.6, 0.5)
		
func release():
	var parent = get_parent().get_parent()
	if holding.valid_pos(parent.ropes, parent.bouncers):
		holding.modulate = Color(1.0, 1.0, 1.0)
		var globalpos = holding.global_position
		remove_child(holding)
		parent.add_child(holding)
		parent.stuff.append(holding)
		holding.global_position = globalpos
		holding.enable_collision()
		if holding is Rope:
			holding.unfreeze()
			parent.ropes.append(holding)
		elif holding is Bouncer:
			parent.bouncers.append(holding)
		itembools[holdingidx] = false
	else:
		holding.scale = startscale
		holding.position = startpos
		holding.modulate = Color(1.0, 1.0, 1.0)
		holding.disable_collision()
		
func start_pressed():
	get_parent().get_parent().start_clicked()
