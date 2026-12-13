class_name Player extends CharacterBody3D


const MOUSE_SENS = 4.0
const CRANK_MOUSE_SENS = 2.0
const DECELERATION = 100.0
const ACCELERATION = 100.0
const JUMP_HEIGHT = 1.8
const GRAVITY = 20.0

var WALK_SPEED = 4.0
var RUN_SPEED = 6.0
var MAX_SPEED = 0.0

const CRANK_SCENE := preload("uid://41kbsiavpcjv")


@onready var head: Node3D = $Head
@onready var cam: Camera = $Head/Camera
@onready var ray :RayCast3D = $Head/InteractionDetector
@onready var interact_indicator :InteractIndicator = $CanvasLayer/InteractIndicator

var mouse_delta := Vector2.ZERO
var is_grounded := false
var crank :Crank # The crank this player owns.

var walk_dist :Vector3

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Set up the crank.
	crank = CRANK_SCENE.instantiate()
	crank.on_interaction(self, false)
	
	if RoomManager.respawn_position != Vector3.INF:
		global_position = RoomManager.respawn_position


func _physics_process(dt: float) -> void:
	check_grounded()

	if not is_grounded:
		velocity.y -= GRAVITY * dt

	if Input.is_action_just_pressed("jump") and is_grounded:
		velocity.y = sqrt(2 * JUMP_HEIGHT * GRAVITY)
	if Input.is_action_pressed("sprint"):
		MAX_SPEED = RUN_SPEED
	else:
		MAX_SPEED = WALK_SPEED

	var input := Input.get_vector("left", "right", "forward", "backward")
	var dir = Vector3(input.x, 0, input.y).rotated(Vector3.UP, rotation.y).normalized()
	if dir:
		velocity.x = move_toward(velocity.x, dir.x * MAX_SPEED, ACCELERATION * dt)
		velocity.z = move_toward(velocity.z, dir.z * MAX_SPEED, ACCELERATION * dt)
	else:
		velocity.x = move_toward(velocity.x, 0, DECELERATION * dt)
		velocity.z = move_toward(velocity.z, 0, DECELERATION * dt)
	
	if is_on_floor() and dir:
		if walk_dist.distance_to(global_position) > 1.6:
			walk_dist = global_position
			$AudioStreamPlayer3D.play()
	else:
		walk_dist = global_position
	
	move_and_slide()


func check_grounded() -> void:
	if is_grounded != is_on_floor():
		if is_grounded:
			is_grounded = false
		else:
			is_grounded = true



func _input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if event is InputEventMouseButton:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
		# Pressing down; look for something to interact w/.
		if event.pressed:
			
			# Notify that script if it wants to know.
			if looking_at and looking_at.has_method("on_interaction"):
				looking_at.call("on_interaction", self, true)
				interactee = looking_at
				
		# Releasing. Tell whatever was pressed.
		else:
			
			if interactee:
				# We can be sure this has this method, because otherwise
				# it wouldn't be set as the interactee.
				interactee.call("on_interaction", self, false)
				interactee = null

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			
			var mouse_sens := MOUSE_SENS if not (crank and crank._cranking) else CRANK_MOUSE_SENS
			
			rotate_y(-event.relative.x * mouse_sens * 0.002)
			head.rotate_x(-event.relative.y * mouse_sens * 0.002)
			head.rotation.x = clamp(head.rotation.x, deg_to_rad(-90), deg_to_rad(90))
	
	
	update_looking_at()

# Some neat info about what the player's looking at.
var looking_at :Node # The node currently being looked at.
var look_indicator :Node3D
var interactee :Node # The node currently being interacted with.

func update_looking_at() -> void:
	if ray.is_colliding():
		
		# Figure out where it collides.
		looking_at = ray.get_collider()
		
		if look_indicator:
			look_indicator.hide()
		
		for node in looking_at.get_children():
			if node is MeshInstance3D:
				look_indicator = node
		look_indicator.show()
		
		# Search up the tree for a node w/ a script; 
		# that's the actual thing to notify.
		while looking_at.get_script() == null and looking_at.get_parent() != null:
			looking_at = looking_at.get_parent()
		
	else:
		looking_at = null
		if look_indicator:
			look_indicator.hide()
			look_indicator = null
	
	interact_indicator.can_interact = looking_at != null and interactee == null

# Some neat info about where the player's looking.
func get_look_origin() -> Vector3:
	return cam.global_position
func get_look_dir() -> Vector3:
	return -cam.global_basis.z
