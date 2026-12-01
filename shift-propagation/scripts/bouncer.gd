@tool
class_name Bouncer
extends Node2D

var display_only = false

var curpoints := PackedVector2Array()
var prevpoints := PackedVector2Array()
var paused := false

# True once unfreeze() has been called (start button pressed).
# While true, the bouncer never turns red.
var sim_running := false

var startclickloc: Vector2
var startpos: Vector2

@export var posfact = 1000
@export var velfact = 2

@export var anchor: Vector2:
	set(val):
		anchor = val
		_rebuild_preview()
var anchoridx: int = 0

var stretch = 0.5

const COL_NORMAL := Color(0.0, 0.0, 0.0)
const COL_INTERSECT := Color(0.8, 0.0, 0.0)

var col = COL_NORMAL

# Turn red whenever the bouncer overlaps another body (before the sim starts)
@export var highlight_overlap: bool = true

@export var numpoints: int = 30:
	set(value):
		numpoints = max(2, value)
		_rebuild_preview()

@export var iters: int = 60
@export var colcheckfreq: int = 2
@export var damping: float = 0.98

@export var ropewidth: float = 12.0:
	set(value):
		ropewidth = value
		if query and query.shape:
			query.shape.radius = ropewidth * 0.5
		queue_redraw()

@export var endpointrad: float = 12.0:
	set(value):
		endpointrad = value
		_rebuild_preview()
		queue_redraw()
		
var a2d
var colshape

var query: PhysicsShapeQueryParameters2D


func _ready() -> void:
	
	var circ := CircleShape2D.new()
	circ.radius = ropewidth * 0.5
	query = PhysicsShapeQueryParameters2D.new()
	query.shape = circ
	query.collision_mask = (1 << 1) + 1
	
	a2d = Area2D.new()
	add_child(a2d)
	colshape = CollisionShape2D.new()
	a2d.add_child(colshape)
	colshape.shape = RectangleShape2D.new()
	colshape.shape.size = Vector2(anchor.length() + 2*endpointrad, 2*endpointrad)
	colshape.position = anchor * 0.5
	colshape.rotation = atan2(anchor.y, anchor.x)
	
	_init_points()
	
	queue_redraw()
	
	if Engine.is_editor_hint():
		set_physics_process(false)
		set_process_input(false)
		set_process(false)


func _init_points() -> void:
	curpoints.clear()
	prevpoints.clear()
	for i in range(numpoints):
		var loc = lerp(Vector2.ZERO, anchor, float(i)/(numpoints-1))
		curpoints.append(loc)
		prevpoints.append(loc)
		
func _rebuild_preview() -> void:
	if not is_node_ready():
		return
	_init_points()
	if not colshape.shape:
		colshape.shape = RectangleShape2D.new()
	colshape.shape.size = Vector2(anchor.length() + 2*endpointrad, 2*endpointrad)
	colshape.position = anchor * 0.5
	colshape.rotation = atan2(anchor.y, anchor.x)
	queue_redraw()

func unfreeze() -> void:
	paused = false
	sim_running = true
	# Never red once the simulation has started
	if col != COL_NORMAL:
		col = COL_NORMAL
		queue_redraw()

func freeze_body() -> void:
	paused = true
	sim_running = false

func _update_color() -> void:
	var new_col: Color = COL_NORMAL
	if highlight_overlap and not sim_running and a2d != null and not valid_pos():
		new_col = COL_INTERSECT
	if new_col != col:
		col = new_col
		queue_redraw()

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		set_process_input(false)
		set_process(false)
		return
		
	if not paused:
		var n := curpoints.size()
		var before_update := curpoints.duplicate()
		
		for i in range(n):
			var diff = curpoints[i] - prevpoints[i]
			curpoints[i] += diff * damping

		curpoints[0] = Vector2.ZERO
		curpoints[n - 1] = anchor
		
		var space_state := get_world_2d().direct_space_state
		
		# 2. Distance & collision constraints
		for i in range(iters):
			for j in range(n - 1):
				var i1: int
				var i2: int
				if i % 2 == 0:
					i1 = j
					i2 = i1 + 1
				else:
					i1 = n - j - 1
					i2 = i1 - 1
				var p1 := curpoints[i1]
				var p2 := curpoints[i2]
				var diff := p2 - p1
				curpoints[i1] += diff * stretch * 0.5
				curpoints[i2] -= diff * stretch * 0.5
			curpoints[0] = Vector2.ZERO
			curpoints[-1] = anchor
			if (i % colcheckfreq == 0) or (i == iters - 1):
				for j in range(1, n - 1):
					var gpos = to_global(curpoints[j])
					query.transform.origin = gpos
					var info = space_state.get_rest_info(query)
					if info:
						var body = instance_from_id(info.collider_id)
						var diff = gpos - info.point
						var l = diff.length()
						if l < ropewidth * 0.5:
							var pushdist = ropewidth * 0.5 - l
							var unit = info.normal
							curpoints[j] += pushdist * unit
							if i == iters - 1:
								if body is RigidBody2D and l > 2:
									var vel = get_point_vel(body, info.point).dot(-unit)
									var forcemag = posfact * pushdist
									if vel > 0:
										forcemag += vel * velfact
									body.apply_force(-unit * forcemag, info.point - body.global_position)
		
		prevpoints = before_update
	
	_update_color()
	queue_redraw()



func _draw() -> void:
	
	if display_only or Engine.is_editor_hint():
		draw_line(Vector2.ZERO, anchor, col, ropewidth, true)
	else:
		draw_polyline(curpoints, col, ropewidth, true)

	draw_circle(Vector2.ZERO, endpointrad, col)
	draw_circle(anchor, endpointrad, col)

func get_point_vel(obj: RigidBody2D, pt: Vector2) -> Vector2:
	var offset := pt - obj.global_position
	return obj.linear_velocity + obj.angular_velocity * Vector2(-offset.y, offset.x)

func process_click(clickloc: Vector2) -> bool:
	var a1gpos = global_position
	var a2gpos = to_global(anchor)
	if (clickloc - a1gpos).length() < endpointrad:
		anchoridx = 1
		startpos = position
		startclickloc = clickloc
		return true
	elif (clickloc - a2gpos).length() < endpointrad:
		anchoridx = 2
		startclickloc = clickloc
		startpos = anchor
		return true
	return false

func mouseupdate(loc: Vector2) -> void:
	if anchoridx == 1:
		position = startpos + loc - startclickloc
	elif anchoridx == 2:
		anchor = startpos + loc - startclickloc
	_update_color()
		
func release():
	if not valid_pos():
		if anchoridx == 1:
			position = startpos
		elif anchoridx == 2:
			anchor = startpos
	anchoridx = 0
	col = COL_NORMAL
	queue_redraw()
	
func get_bound_rect():
	var minx
	var maxx
	var miny
	var maxy
	if anchor.x > 0:
		minx = 0
		maxx = anchor.x
	else:
		minx = anchor.x
		maxx = 0
	if anchor.y > 0:
		miny = 0
		maxy = anchor.y
	else:
		miny = anchor.y
		maxy = 0
	return [minx, miny, (maxx - minx), (maxy - miny)]
	
func valid_pos(dummy = 0, dumm2 = 0):
	var bodies = a2d.get_overlapping_bodies()
	return len(bodies) == 0

func disable_collision():
	display_only = true
	
func enable_collision():
	display_only = false

func zero_vels():
	prevpoints = curpoints.duplicate()
