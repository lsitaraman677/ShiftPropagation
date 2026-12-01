extends Node2D

var t = 0
var first = true

var done
var donet

var keythrow

func _ready():
	$Gameplay.set_inventory_rect($tl.position, $br.position)
	$Gameplay.set_inventory_rc(1, 2)
	$Gameplay.add_to_inventory($Bouncer)
	$Gameplay.add_to_inventory($Platform)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	$Gameplay/Camera2D.hide()
	$Gameplay/Camera2D.input_disabled = true
	
func _process(dt):
	t += dt
	if t > 0.5 and not keythrow:
		$Key.unfreeze()
		$Key.linear_velocity = Vector2(-300, -276)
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
			
