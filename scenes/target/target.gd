class_name Target extends LogicPiece
## A target that can be hit by cannonballs

@onready var hit_highlight :CSGCylinder3D = $CSGCylinder3D/HitHighlight

@export var deactivate_delay := INF
var _deactivate_timer := 0.0

## Whether this target has been hit.
var hit := false:
	set(to):
		hit = to
		_recalculate()


func calculate_state() -> bool:
	return hit

func _process(delta: float) -> void:
	
	hit_highlight.visible = hit 
	
	if deactivate_delay >= INF: return
	
	if _deactivate_timer > 0:
		_deactivate_timer = move_toward(_deactivate_timer, 0.0, delta)
		
		if _deactivate_timer <= 0:
			hit = false

func hit_target() -> void:
	
	hit = true
	
	_deactivate_timer = deactivate_delay
