extends Node2D

var t = 0
var first = true

var done
var donet

var keythrow = false

func _ready():
	$Gameplay.set_inventory_rect($tl.position, $br.position)
	$Gameplay.set_inventory_rc(1, 1)
	$Gameplay.add_to_inventory($Bouncer)
	for i in $Text.get_children():
		i.modulate = Color(1.0, 1.0, 1.0, 0.0)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	$Gameplay/Camera2D.hide()
	$Gameplay/Camera2D.input_disabled = true
	
func _process(dt):
	t += dt
	
	if t > 8.5 and t < 9:
		$Text/Label5.modulate = Color(1.0, 1.0, 1.0, 2*(t-8.5))
	
	if t > 0.5 and not keythrow:
		$Key.unfreeze()
		$Key.linear_velocity = Vector2(-400,-100)
		keythrow = true
	
	if t > 8.5 and first:
		$Gameplay/Camera2D.show()
		$Key.freeze_body()
		$Gameplay/Camera2D.input_disabled = false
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
			
