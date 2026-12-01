extends Node2D

var t = 0
var first = true

var done
var donet

var keythrow = false

func _ready():
	$Gameplay.set_inventory_rect($tl.position, $br.position)
	$Gameplay.set_inventory_rc(2, 3)
	$Gameplay.add_to_inventory($Platform)
	$Gameplay.add_to_inventory($Pin)
	$Gameplay.add_to_inventory($Pin2)
	$Gameplay.add_to_inventory($Pin3)
	$Gameplay.add_to_inventory($Rope)
	$Gameplay.add_to_inventory($Rope2)
	$Gameplay/Camera2D.position = Vector2(100, -300)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	$Gameplay/Camera2D.hide()
	$Gameplay/Camera2D.input_disabled = true
	
func _process(dt):
	t += dt
	if t > 0.5 and not keythrow:
		$Key.unfreeze()
		$Key.linear_velocity = Vector2(250, -450)
		keythrow = true
	if t > 0.8 and t < 1.7:
		var y = lerp(0.0, -150.0, (t - 0.8) / 0.9)
		var x = lerp(0.0, 160.0, (t - 0.8) / 0.9)
		$Wall.position.y = y
		$Topwall.position.x = x
	if t > 7 and first:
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
			
