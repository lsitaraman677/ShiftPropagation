extends Node2D

const prefix = "res://levels/scenes/"
const suffix = ".tscn"
const levels = ["level1", "level2", "level3", "level4", "level5", "level6"]
var scenes = []
var names = ["Trash", "Trash2", "Trash3", "Trash4", "Trash5", "Trash6"]

var rows = 2
var cols = 3

var offperc = 0.1

var curl = null
var buttons = []

func _ready():
	
	for l in levels:
		scenes.append(load(prefix + l + suffix))
	
	var tl = $topleft.position
	var br = $bottomright.position
	
	var xstep = (br.x - tl.x) / cols
	var ystep = (br.y - tl.y) / rows
	
	for i in range(len(levels)):
		var r = i / cols
		var c = i % cols
		var topcorn = Vector2(c * xstep, r * ystep)
		var pos = topcorn + offperc * Vector2(xstep, ystep)
		var w = xstep * (1 - 2*offperc)
		var h = ystep * (1 - 2*offperc)
		var cb = Button.new()
		cb.position = pos
		cb.size = Vector2(w, h)
		cb.text = names[i]
		cb.pressed.connect(func(): loadlevel(i))
		add_child(cb)
		buttons.append(cb)
		
func loadlevel(i):
	curl = scenes[i].instantiate()
	add_child(curl)
	for b in buttons:
		b.hide()
		
func end_level():
	remove_child(curl)
	curl.queue_free()
	for b in buttons:
		b.show()
	
func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		end_level()
