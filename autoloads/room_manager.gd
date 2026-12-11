extends CanvasLayer


@onready var player: AnimationPlayer = $AnimationPlayer
@onready var color_rect: ColorRect = $ColorRect


func change_scene_to_packed(new_scene: PackedScene, transition_delay: float = 0.5):
	player.play("fade_out")
	await player.animation_finished
	get_tree().change_scene_to_packed(new_scene)
	await get_tree().create_timer(transition_delay).timeout
	player.play("fade_in")
