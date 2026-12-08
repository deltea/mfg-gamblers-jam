class_name Crank extends Node3D
## A crank the player can attach to CrankPoints to crank them.

## The crank point this crank is currently attached to.
var _crank_point :CrankPoint

# The plane representing the turning space.
var _plane :Plane

# Returns whether this crank is attached to a given CrankPoint.
func is_attached_to(to :CrankPoint):
	return _crank_point == to

func attach(to :CrankPoint) -> void:
	
	# Update the parent.
	var old_parent := get_parent()
	var new_parent := to
	
	if old_parent == null:
		new_parent.add_child(self)
	elif old_parent != new_parent:
		reparent(new_parent)
	
	# Update the transform and crank point.
	_crank_point = to
	global_transform = to.global_transform
	show()
	
	# Update the plane.
	_plane = Plane(global_basis.y, global_position)

func detach() -> void:
	
	_crank_point = null
	
	hide()

var _cranking := false
var _player :Player
func on_interaction(player :Player, start :bool) -> void:
	
	_player = player
	_cranking = start
	
func _input(event: InputEvent) -> void:
	
	if not _cranking: return
	if not _player: return
	
	var new_pos =  _plane.intersects_ray(_player.get_look_origin(), _player.get_look_dir())
	
	if new_pos:
		print("S!")
		$Indicator.global_position = new_pos
		
		# Update the target basis for crank rotation.
		_crank_point.target_basis = Basis.looking_at(new_pos - global_position, _crank_point.basis.y)
		
		$Indicator2.global_position = global_position + (global_basis.x)
	else:
		$Indicator.global_position = _player.get_look_origin() + (_player.get_look_dir() * 0.4)
