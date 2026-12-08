class_name Player extends CharacterBody3D


const MOUSE_SENS = 1.0
const MAX_SPEED = 16.0
const DECELERATION = 100.0
const ACCELERATION = 100.0
const JUMP_HEIGHT = 2.0
const GRAVITY = 20.0


@onready var head: Node3D = $Head
@onready var cam: Camera = $Head/Camera


var mouse_delta := Vector2.ZERO
var is_grounded := false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(dt: float) -> void:
	check_grounded()

	if not is_grounded:
		velocity.y -= GRAVITY * dt

	if Input.is_action_just_pressed("jump") and is_grounded:
		velocity.y = sqrt(2 * JUMP_HEIGHT * GRAVITY)

	var input := Input.get_vector("left", "right", "forward", "backward")
	var dir = Vector3(input.x, 0, input.y).rotated(Vector3.UP, rotation.y).normalized()
	if dir:
		velocity.x = move_toward(velocity.x, dir.x * MAX_SPEED, ACCELERATION * dt)
		velocity.z = move_toward(velocity.z, dir.z * MAX_SPEED, ACCELERATION * dt)
	else:
		velocity.x = move_toward(velocity.x, 0, DECELERATION * dt)
		velocity.z = move_toward(velocity.z, 0, DECELERATION * dt)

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

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			rotate_y(-event.relative.x * MOUSE_SENS * 0.002)
			head.rotate_x(-event.relative.y * MOUSE_SENS * 0.002)
			head.rotation.x = clamp(head.rotation.x, deg_to_rad(-90), deg_to_rad(90))

