extends Node2D

var t = 0
var first = true

var done
var donet

var keythrow = false

func _ready():
	$Gameplay.set_inventory_rect($tl.position, $br.position)
	$Gameplay.set_inventory_rc(1, 1)
	$Gameplay.add_to_inventory($Platform)
	var goodluck = $goodluck
	remove_child(goodluck)
	$Gameplay/Camera2D.add_child(goodluck)
	goodluck.modulate = Color(1.0, 1.0, 1.0, 0.0)
	for i in $Text.get_children():
		i.modulate = Color(1.0, 1.0, 1.0, 0.0)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	$Gameplay/Camera2D.hide()
	$Gameplay/Camera2D.input_disabled = true
	
func _process(dt):
	t += dt
	if t > 1.5 and t < 2:
		$Text/Label5.modulate = Color(1.0, 1.0, 1.0, 2*(t-1.5))
	elif t > 6 and t < 6.5:
		$Text/Label5.modulate = Color(1.0, 1.0, 1.0, 1-2*(t - 6))
	elif t > 6.5 and t < 7.5:
		$Text/Label5.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Text/Label.modulate = Color(1.0, 1.0, 1.0, 2*(t-6.5))
	elif t > 11.5 and t < 12:
		$Key.freeze_body()
		$Text/Label.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-11.5))
	elif t > 12 and t < 12.5:		
		$Text/Label.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Text/Label2.modulate = Color(1.0, 1.0, 1.0, 2*(t-12))
	elif t > 17 and t < 17.5:
		$Text/Label4.modulate = Color(1.0, 1.0, 1.0, 2*(t-17))
	elif t > 22 and t < 22.5:
		$Text/Label2.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-22))
		$Text/Label4.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-22))
	elif t > 22.5 and t < 23:
		$Gameplay/Camera2D.input_disabled = false
		$Text/Label2.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Text/Label4.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Text/Label3.modulate = Color(1.0, 1.0, 1.0, 2*(t-22.5))
	elif t > 29.5 and t < 30:
		$Text/Label3.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-29.5))
	elif t > 30 and t < 30.5:
		$Text/Label3.modulate = Color(1.0, 1.0, 1.0, 0.0)
		$Gameplay/Camera2D/goodluck.modulate = Color(1.0, 1.0, 1.0, 2*(t-30))
	elif t > 34 and t < 34.5:
		$Gameplay/Camera2D/goodluck.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-34))
	elif t > 34.5 and t < 34.6:
		$Gameplay/Camera2D/goodluck.modulate = Color(1.0, 1.0, 1.0, 0.0)
	
	if t > 0.5 and not keythrow:
		$Key.unfreeze()
		$Key.linear_velocity = Vector2(-240,-400)
		keythrow = true
	
	if t > 6.5 and first:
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
			
