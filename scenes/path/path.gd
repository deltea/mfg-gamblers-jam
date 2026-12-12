@tool
@abstract class_name Path extends LogicPiece
## A LogicPiece that uses a Path3D + PathFollow3D to make an
## anchor position that things can be attached to, which moves along a
## track somehow.

@export_group("Conditions")
@export_multiline() var move_forwards:String
@export_multiline() var move_backwards:String

## The current state of the movement conditions.
var _moving_forwards:bool:
	set = set_moving_forwards,
	get = is_moving_forwards
var _moving_backwards:bool:
	set = set_moving_backwards,
	get = is_moving_backwards

## Setters & Getters!
func set_moving_forwards(to) -> void:
	_moving_forwards = to
func set_moving_backwards(to) -> void:
	_moving_backwards = to
func is_moving_forwards() -> bool:
	return _moving_forwards
func is_moving_backwards() -> bool:
	return _moving_backwards

## This node, the Path3D.
var _path:Path3D
## The position along the path.
var _follow:PathFollow3D 

func setup_dependencies() -> void:
	for child in get_children(): 
		if child is PathFollow3D and not _follow:
			_follow = child
	
	var a = self
	_path = a

func _ready() -> void:
	if not Engine.is_editor_hint(): 
		super()
	setup_dependencies()

func _physics_process(_delta: float) -> void:
	_ensure_path3d()
	_update_followers()

func recalculate() -> void:
	_moving_forwards  = calculate(move_forwards, _is_valid)
	_moving_backwards = calculate(move_backwards, _is_valid)

## -- Helper Functions -- ##

## Since this is not necessarily '_moving_forwards or _moving_backwards'
## let the subclass define it.
@abstract func is_moving() -> bool

## The state is just if the anchor is moving.
func calculate_state() -> bool: 
	return is_moving()

## The current position along this path.
func get_anchor() -> Vector3:
	return _follow.global_position

## Update all the PathFollow's children in the phys frame. Fixes AnimatableBodies.
func _update_followers() -> void:
	for child in _follow.get_children():
		if child is Node3D:
			child.global_position = get_anchor()

## Given a cutoff (how fast it goes down), a scope (the minimum), and a position,
## all 0-1, provides a function 0-1 with cutoffs at the ends.
## https://www.desmos.com/calculator/7idvfxf3u6
static func smooth(position:float, cutoff:float, scope:float) -> float:
	
	# Catch, since otherwise we'll divide by zero.
	if cutoff == 0.0: return 1.0
	
	var a := scope * 2.0
	var b := absf(a / cutoff)
	var c := absf(2.0 * (position - 0.5))
	
	var d := 0.5 * ( (-b * c) + b - a + 2.0 )
	
	return min(d, 1.0)

## -- Fixing Inheritance -- ## 

## Ensure this node is a Path3D
func _ensure_path3d() -> void:
	
	## Replace with a Path3D if just a normal Node.
	if Engine.is_editor_hint():
		if not is_instance_of(self, Path3D):
			print("REPLACING ", self)
			_replace_with_path()

## Replace this node with one that is a Path3D
## (It should be one).
func _replace_with_path() -> void:
	
	var tree := get_tree()
	var root := tree.edited_scene_root
	
	# Make the Path3D.
	var new_path = Path3D.new()
	
	new_path.set_script(get_script())
	
	new_path.name = name
	new_path.set_deferred("owner", root)
	
	# Make the PathFollow3D
	var new_follow := PathFollow3D.new()
	
	new_follow.name = "PathFollow3D"
	new_follow.set_deferred("owner", root)
	
	new_path.add_child(new_follow)
	
	# Remove the history from the failed Node (this)
	var unre := EditorInterface.get_editor_undo_redo()
	
	unre.clear_history(unre.get_object_history_id(self))
	
	# Replace the node and open it in the Inspector.
	replace_by(new_path)
	
	EditorInterface.edit_node(new_path)
	
	EditorInterface.save_scene()
	
	var update_tree := EditorInterface.reload_scene_from_path.bind(new_path.get_tree().edited_scene_root.scene_file_path)
	tree.process_frame.connect(update_tree, CONNECT_ONE_SHOT)
	
	queue_free()
