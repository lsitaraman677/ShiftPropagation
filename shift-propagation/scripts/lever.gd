extends Node2D

func _ready():
	set_center()

func set_center():
	$Sprite2D.hide()
	$Sprite2D2.show()
	$Sprite2D3.hide()
	
func set_left():
	$Sprite2D.show()
	$Sprite2D2.hide()
	$Sprite2D3.hide()
	
func set_right():
	$Sprite2D.hide()
	$Sprite2D2.hide()
	$Sprite2D3.show()
