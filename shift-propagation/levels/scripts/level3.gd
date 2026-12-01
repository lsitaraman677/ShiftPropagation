extends Node2D

var t = 0
var first = true

var done
var donet

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Gameplay.set_inventory_rect($tl.position, $br.position)
	$Gameplay.set_inventory_rc(1, 2)
	$Gameplay.add_to_inventory($Bouncer)
	$Gameplay.add_to_inventory($Rope)
	#$Gameplay.add_to_inventory($Shifter)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	$Key.unfreeze()
	$Gameplay/Camera2D.hide()
	$Gameplay/Camera2D.input_disabled = true
	$Key.linear_velocity = Vector2(500,-100)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(dt):
	t += dt
	if t > 1.5 and first:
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
