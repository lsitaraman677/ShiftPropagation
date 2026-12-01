extends Node2D

var stuff = []
var ropes = []
var bouncers = []
var clicked = false
var justclicked = false
var justreleased = false
var running = false

var pos_cache = {}
var rope_cache = {}
var bouncer_cache = {}

var inventory = false

var holding = null

var first = true

func _ready():
	pass
	
func add_to_inventory(n):
	$Camera2D/Inventory.add_item(n)
	$Camera2D/Start.show()
	$Camera2D/Restart.hide()
	
func _process(dt):
	
	if first:
		freeze_objects()
		first = false
	
	if running:
		if Input.is_action_just_pressed("spacepressed"):
			await get_tree().process_frame
			if get_parent().get_node("Shifter").fact == 1.0:
				$Camera2D/lever.set_right()
			else:
				$Camera2D/lever.set_left()
			
	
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
		if inventory:
			$Camera2D/Inventory.mouseupdate(get_global_mouse_position())
		elif holding != null:
			holding.mouseupdate(get_global_mouse_position())
	
	if Input.is_action_just_pressed("f"):
		freeze_objects()
	if Input.is_action_just_pressed("u"):
		unfreeze_objects()

func freeze_objects():
	for thing in get_effective_stuff():
		if thing is Rope:
			thing.decrease_length()
			continue
		thing.freeze_body()
		
func unfreeze_objects():
	for thing in get_effective_stuff():
		thing.unfreeze()
		thing.zero_vels()
		if thing is Shifter:
			thing.fact = 0.0
		if thing is Rope:
			thing.increase_length()
			
func set_inventory_rect(p1, p2):
	$Camera2D/Inventory.position = p1
	$Camera2D/Inventory/botright.position = p2 - p1
	
func set_inventory_rc(r, c):
	$Camera2D/Inventory.rows = r
	$Camera2D/Inventory.cols = c
	
func cache_current_poses():
	pos_cache = {}
	rope_cache = {}
	bouncer_cache = {}
	for thing in get_effective_stuff():
		if thing is Rope:
			rope_cache[thing] = thing.curpoints.duplicate()
		elif thing is Bouncer:
			bouncer_cache[thing] = [thing.global_position, thing.anchor]
		else:
			var body = thing.get_rigid_body()
			pos_cache[thing] = [thing.global_position, thing.global_rotation, body.global_position, body.global_rotation]
			
func reset_poses():
	for thing in get_effective_stuff():
		if thing is Rope:
			thing.set_points(rope_cache[thing])
		elif thing is Bouncer:
			var cached = bouncer_cache[thing]
			thing.global_position = cached[0]
			thing.anchor = cached[1]
		else:
			var cached = pos_cache[thing]
			var body = thing.get_rigid_body()
			thing.global_position = cached[0]
			thing.global_rotation = cached[1]
			body.global_position = cached[2]
			body.global_rotation = cached[3]
				
func restart_clicked():
	freeze_objects()
	await get_tree().process_frame
	await get_tree().process_frame
	reset_poses()
	$Camera2D/Inventory.show()
	$Camera2D/Restart.hide()
	$Camera2D/Start.show()
	$Camera2D/lever.set_center()
	running = false
	
func start_clicked():
	cache_current_poses()
	$Camera2D/Inventory.hide()
	$Camera2D/Start.hide()
	$Camera2D/Restart.show()
	unfreeze_objects()
	running = true

func get_effective_stuff():
	var res = stuff.duplicate()
	for i in get_parent().get_children():
		if i.has_method("freeze_body"):
			res.append(i)
	return res
