class_name Crank extends Node3D
## A crank the player can attach to CrankPoints to crank them.

## How far the player can get b4 the crank detaches.
@export var detach_distance := 7.5
## How far the player can crank the crank from.
@export var release_distance := 2.5

@onready var detection_collider :CollisionShape3D = $TurnDetector/CollisionShape3D
@onready var turn_point :Node3D = $TurnPoint

## The crank point this crank is currently attached to.
var _crank_point :CrankPoint

# The plane representing the turning space.
var _plane :Plane

# Equivalent to _crank_point.held, or should be.
var _cranking := false:
	set(to):
		if _crank_point:
			_crank_point.held = to
			_crank_point.inertia = 0
		_cranking = to
var _player :Player

# Returns whether this crank is attached to a given CrankPoint.
func is_attached(to :CrankPoint = null) -> bool:
	if to == null:
		return _crank_point != null
	return _crank_point == to

func attach(to :CrankPoint) -> void:
	
	if _crank_point: return
	
	# Update the parent.
	var old_parent := get_parent()
	var new_parent := to
	
	if old_parent == null:
		new_parent.add_child(self)
	elif old_parent != new_parent:
		reparent(new_parent)
	
	# Update the transform and crank point.
	_crank_point = to
	_cranking = _cranking # (updates held state to correct)
	global_transform = to.global_transform
	show()
	
	detection_collider.disabled = false

func detach() -> void:
	
	if not _crank_point: return
	
	_crank_point.held = false
	_crank_point = null
	
	detection_collider.disabled = true
	
	hide()

func _process(_delta: float) -> void:
	
	update_inertia()
	
	if _player:
		var dist := _player.global_position.distance_to(global_position)
		
		# No crankin' that solja boy from across the map. Let go of the crank
		# if too far.
		if _cranking and dist > release_distance:
			_cranking = false
		
		# Detach from the crank point if the player gets too far.
		if is_attached() and dist > detach_distance:
			detach()

# Turn on and off the turning toggle as the player commands.
func on_interaction(player :Player, start :bool) -> void:
	_player = player
	_cranking = start
	
func update_inertia() -> void:
	
	if not _cranking: return
	if not _player: return
	if not _crank_point: return
	
	# Update the plane.
	if _plane.get_center() != turn_point.global_position:
		_plane = Plane(global_basis.y, turn_point.global_position)
	
	## A point in space representing the target rotation.
	## Where the player's look direction intersects with a plane based
	## on the current rotation.
	var new_rot =  _plane.intersects_ray(_player.get_look_origin(), _player.get_look_dir())
	
	if new_rot:
		
		# Figure out the angle between the current rot and target rot.
		var v1 :Vector3 = (new_rot - turn_point.global_position).normalized()
		var v2 :Vector3 = -global_basis.z.normalized()
		var axis := v1.cross(v2).normalized()
		var angle := acos(v1.dot(v2))
		
		# The axis believes the angle is always negative, as it can be either
		# +y or -y in relation to the crank. Fix this by comparing to the actual
		# basis, and flip the sign if they're inequal to regain the sign information.
		# We can make this check *really* rough, since failing has a dist of ~2.0,
		# and succeeding has a dist of ~0.0
		var direction := 1.0 if axis.distance_to(global_basis.y) < 1.0 else -1.0
		
		# Pass off the angle to the crank point.
		_crank_point.inertia = angle * direction
		
		# Debug stuff.
		$Indicator. global_position = global_position + v1
		$Indicator2.global_position = global_position + v2
		$Indicator3.global_position = global_position + axis
		$Indicator4.global_position = global_position + v1.rotated(axis, angle / 2.)
	else:
		$Indicator.global_position = _player.get_look_origin() + (_player.get_look_dir() * 0.4)
