extends Node2D

var t = 0
var first = true

var done
var donet

var keythrow
var keypassed

func _ready():
	$Gameplay.set_inventory_rect($tl.position, $br.position)
	$Gameplay.set_inventory_rc(1, 2)
	$Gameplay.add_to_inventory($Bouncer)
	$Gameplay.add_to_inventory($Platform)
	$Label.modulate = Color(1.0, 1.0, 1.0, 0.0)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	$Gameplay/Camera2D.hide()
	$Gameplay/Camera2D.input_disabled = true
	
func _process(dt):
	t += dt
	
	if t > 6 and $Key.position.x > -175:
		keypassed = true
		
	if t > 60 and t < 60.5 and not keypassed:
		$Label.modulate = Color(1.0, 1.0, 1.0, 2*(t-60))
		
	if t > 68 and t < 68.5 and not keypassed:
		$Label.modulate = Color(1.0, 1.0, 1.0, 1-2*(t-68))
		
	if t > 68.5 and t < 68.6:
		$Label.modulate = Color(1.0, 1.0, 1.0, 0.0)
	
	if t > 0.5 and not keythrow:
		$Key.unfreeze()
		$Key.linear_velocity = Vector2(-300, -240)
		keythrow = true
	if t > 6.0 and first:
		$Gameplay/Camera2D.show()
		$Gameplay/Camera2D.input_disabled = false
		$Key.freeze_body()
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
			
