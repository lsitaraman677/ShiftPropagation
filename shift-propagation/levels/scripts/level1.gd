extends Node2D

var t = 0
var first = true

var done
var donet

func _ready():
	$Gameplay.set_inventory_rect($tl.position, $br.position)
	$Gameplay.set_inventory_rc(1, 1)
	$Gameplay.add_to_inventory($Bouncer)
	var goodluck = $goodluck
	remove_child(goodluck)
	$Gameplay/Camera2D.add_child(goodluck)
	goodluck.modulate = Color(1.0, 1.0, 1.0, 0.0)
	for i in $Text.get_children():
		i.modulate = Color(1.0, 1.0, 1.0, 0.0)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	$Key.unfreeze()
	$Gameplay/Camera2D.hide()
	$Gameplay/Camera2D.input_disabled = true
	
	
func _process(dt):
	t += dt
	if t > 1.5 and t < 2:
		$Text/Label5.modulate = Color(1.0, 1.0, 1.0, 2*(t-1.5))
	elif t > 4 and t < 4.5:
		$Text/Label5.modulate = Color(1.0, 1.0, 1.0, 1-2*(t - 4))
	elif t > 4.5 and t < 5.5:
		$Text/Label5.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Text/Label.modulate = Color(1.0, 1.0, 1.0, 2*(t-4.5))
	elif t > 8.5 and t < 9:
		$Text/Label.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-8.5))
	elif t > 9 and t < 9.5:		
		$Text/Label.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Text/Label2.modulate = Color(1.0, 1.0, 1.0, 2*(t-9))
	elif t > 11 and t < 11.5:
		$Text/Label4.modulate = Color(1.0, 1.0, 1.0, 2*(t-11))
	elif t > 15 and t < 15.5:
		$Text/Label2.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-15))
		$Text/Label4.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-15))
	elif t > 15.5 and t < 16:
		$Gameplay/Camera2D.input_disabled = false
		$Text/Label2.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Text/Label4.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Text/Label3.modulate = Color(1.0, 1.0, 1.0, 2*(t-15.5))
	elif t > 20.5 and t < 21:
		$Text/Label3.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-20.5))
	elif t > 21 and t < 21.5:
		$Text/Label3.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Gameplay/Camera2D/goodluck.modulate = Color(1.0, 1.0, 1.0, 2*(t-21))
	elif t > 23 and t < 23.5:
		$Gameplay/Camera2D/goodluck.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-23))
	elif t > 23.5 and t < 23.6:
		$Gameplay/Camera2D/goodluck.modulate = Color(1.0, 1.0, 1.0, 0.0)
	
	
	
	if t > 4.5 and first:
		$Gameplay/Camera2D.show()
		#$Gameplay/Camera2D.input_disabled = false
		first = false
	if not first and not done:
		if $Goal/Area2D.overlaps_area($Key/Area2D):
			$Gameplay.freeze_objects()
			$Gameplay/Camera2D.hide()
			$Gameplay/Camera2D.input_disabled = true
			$Gameplay/Camera2D.slide_to($Goal.global_position)
			done = true
			donet = t
	if done:
		if (t - donet) > 5.0:
			get_parent().end_level()
			
