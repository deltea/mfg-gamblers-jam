@tool
class_name ContinuousPath extends Path
## A path where its anchor moves continuously along it depending on the conditions.

## Controls for the speed, acceleration, friction of the anchor's movement.
@export_group("Controls")
@export var acceleration := 7.0 ## How fast to speed up, in units per second.
@export var friction     := 9.0 ## How fast to slow down, in units per second.
@export var max_speed    := 7.0  ## How fast this path's anchor can move, at its peak, in units per second.
var _current_speed := 0.0 ## The current speed this is moving.
var dir_flip := 1

## Controls for the end-to-end speed cutoff 
var smooth_cutoff := 0.3 ## How fast the speed cuts off at the ends.
var smooth_scope := 0.9 ## The minimum speed cutoff at either end.

## Whether the input direction will flip when it reaches the end. Allows for a single
## input to make the anchor move both ways.
var invert_at_end := false 

func _ready() -> void:
	super()
	_path.curve_changed.connect(notify_property_list_changed)
	

func _physics_process(delta: float) -> void:
	super(delta)
	
	if Engine.is_editor_hint(): return
	
	if not (_follow and _path): return
	
	var dir := get_move_direction()
	
	_current_speed = move_toward(_current_speed, max_speed * dir, (acceleration if dir else friction) * delta)
	
	#print("S: ", _current_speed)
	
	var new_progress:float
	
	# If the curve's not closed, do a bunch of extra stuff.
	if _path.curve and not _path.curve.closed:
		
		# Smoothing the speed at the ends.
		var speed := _current_speed * smooth(_follow.progress_ratio, smooth_cutoff, smooth_scope)
		
		new_progress = _follow.progress + (speed * dir_flip * delta)
		
		# Clamping so the platform doesn't teleport.
		new_progress = clampf(new_progress, 0.0, _path.curve.get_baked_length())
		
		# Inverting the direction at the ends
		if invert_at_end and (new_progress == 0.0 or new_progress == _path.curve.get_baked_length()):
			dir_flip *= -1
	
	
	else:
		new_progress = _follow.progress + (_current_speed * delta)

	_follow.progress = new_progress

## -- Helper Functions / Definitions -- ##

## A sign int of the move direction (-1, 0, 1)
func get_move_direction() -> int:
	
	var dir := 0
	
	if is_moving_forwards():
		dir += 1
	if is_moving_backwards():
		dir -= 1
	
	return dir

## Okay, this one *is* just if it's moving forwards or backwards.
func is_moving() -> bool:
	return is_moving_forwards() or is_moving_backwards()

## -- Custom property stuff for settings only applicable with the curve open. -- ##

func _get_property_list() -> Array[Dictionary]:
	
	var properties: Array[Dictionary] = []
	
	if _path.curve and not _path.curve.closed:
		
		properties.append({
			"name": "Speed Cutoff",
			"type": TYPE_NIL,
			"usage": PROPERTY_USAGE_GROUP,
			"hint_string": "smooth_"
		})
		
		for property in ["smooth_cutoff", "smooth_scope"]:
			properties.append({
				"name": property,
				"type": TYPE_FLOAT,
				"hint": PROPERTY_HINT_RANGE,
				"hint_string": "0.0,1.0",
			})
		
		properties.append({
			"name": "",
			"type": TYPE_NIL,
			"usage": PROPERTY_USAGE_GROUP,
		})
		
		properties.append({
			"name": "invert_at_end",
			"type": TYPE_BOOL,
		})

	return properties
func _property_can_revert(property:StringName) -> bool:
	## Tell the inspector these have default values.
	if ["smooth_cutoff", "smooth_scope", "invert_at_end"].has(property): return true
	return false
func _property_get_revert(property:StringName): 
	
	## Define the default values.
	match property:
		"smooth_cutoff": return 0.3
		"smooth_scope": return 0.9
		"invert_at_end": return true
	
	return null
