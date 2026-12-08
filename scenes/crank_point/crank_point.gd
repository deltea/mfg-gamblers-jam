class_name CrankPoint extends Marker3D
## A point within the world the player can attach a crank to and turn.

## The basis of rotation this crank wants to be in.
var target_basis :Basis

func _process(delta: float) -> void:
	
	if target_basis:
		global_basis = target_basis


## Turn this point a certain direction at a certain speed.
func turn(direction :int, speed :float) -> void:
	pass
	

func on_interaction(player :Player, start :bool) -> void:
	
	if start:
		
		if not player.crank.is_attached_to(self):
			player.crank.attach(self)
		else:
			player.crank.detach()
