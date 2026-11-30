extends Node2D

var stuff = []
var ropes = []
var bouncers = []
var clicked = false
var justclicked = false
var justreleased = false

var inventory = false

var holding = null

func _ready():
	stuff.append(get_children()[0])
	stuff.append(get_children()[1])
	#stuff.append(get_children()[-2])
	stuff.append(get_children()[-4])
	stuff.append(get_children()[-5])
	stuff.append(get_children()[-2])
	bouncers.append(get_children()[-2])
	
	ropes.append(get_children()[0])
	
	#$Inventory.add_item(Platform.new())
	var r = Rope.new()
	r.length = 400
	$Camera2D/Inventory.add_item(r)
	
	var p = Platform.new()
	#p.width = 50
	#p.height = 50
	$Camera2D/Inventory.add_item(p)
	
	$Camera2D/Inventory.add_item($Pin)
	
	
func _process(dt):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if not clicked:
			clicked = true
			justclicked = true
		else:
			justclicked = false
		justreleased = false
	else:
		if clicked:
			clicked = false
			justreleased = true
		else:
			justreleased = false
		justclicked = false
	
	if justreleased:
		if inventory:
			$Camera2D/Inventory.release()
			inventory = false
		elif holding != null:
			holding.release()
			holding = null
	if justclicked:
		var globalpos = get_global_mouse_position()
		inventory = $Camera2D/Inventory.process_click(globalpos)
		if not inventory:
			for thing in stuff:
				if thing.has_method("process_click"):
					if thing.process_click(globalpos):
						holding = thing
						break
		else:
			print('invie!!')
	else:
		if inventory:
			$Camera2D/Inventory.mouseupdate(get_global_mouse_position())
		elif holding != null:
			holding.mouseupdate(get_global_mouse_position())
	
	if Input.is_action_just_pressed("f"):
		freeze_objects()
	if Input.is_action_just_pressed("u"):
		unfreeze_objects()

func freeze_objects():
	for thing in stuff:
		if thing is Rope:
			continue
		thing.freeze()
	print('here')
		
func unfreeze_objects():
	for thing in stuff:
		thing.unfreeze()
	print('here')
	
func set_inventory_rect(p1, p2):
	$Camera2D/Inventory.position = p1
	$Camera2D/Inventory/botright.position = p2 - p1
