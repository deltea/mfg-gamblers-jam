@tool
class_name InteractIndicator extends Control

# The radius of the indicator.
@export var radius := 20.0

# The width of the indicator.
@export var thickness := 2.0

# Set by the player, defines whether the player has something to interact w/.
@export var can_interact :bool:
	set(to):
		can_interact = to
		queue_redraw()

func _draw() -> void:
	
	if can_interact:
		draw_circle(size / 2., radius, Color.WHITE, false, thickness)
	else:
		draw_circle(size / 2., radius, Color.WHITE, true, thickness)
