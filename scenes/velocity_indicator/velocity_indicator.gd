@tool
class_name VelocityIndicator extends MultiMeshInstance3D
## An indicator that shows the trajectory of a given velocity
## and acceleration.

## The number of points on the trajectory.
@export var point_count := 10

## The spacing between points, in seconds.
@export var point_spacing := 0.3

## The velocity to show.
@export var velocity := Vector3.ZERO

## The acceleration atop the velocity. Usually just
## gravity.
@export var acceleration := Vector3.ZERO

@export_tool_button("Regenerate") var regen := regenerate

var _delta :float

func _ready() -> void:
	multimesh = multimesh.duplicate()
func _process(delta: float) -> void:
	_delta = delta

func regenerate() -> void:
	
	## Update the instance count.
	multimesh.instance_count = point_count
	
	## Make all the points.
	for i in point_count:
		var spacing := point_spacing * i
		
		var origin := sample(spacing)
		#print(i, ": ", origin)
		
		# Make the basis by sampling a bit ahead and looking that way.
		var ahead := sample(spacing + 0.005) - origin
		var base :Basis
		if ahead.distance_to(Vector3.UP) < 0.01:
			base = Basis.looking_at(sample(spacing + 0.005) - origin)
		else:
			base = Basis.from_euler(Vector3.UP * TAU / 4.0)
		
		# Make the transform from that.
		var form := Transform3D(base, origin)
		
		# Set the transform to the mesh.
		multimesh.set_instance_transform(i, form)

func sample(t :float) -> Vector3:
	
	var a := acceleration
	var v0 = velocity
	
	## uses 1 over 15 as a replacement of 2 * delta, assuming 30fps (which
	## works for some reason at all framerates)
	return t * (v0 + (a * t) / (1.0 / 15.0))
