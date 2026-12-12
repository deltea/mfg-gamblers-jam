extends CanvasLayer
## A lil global countdown of 11 minutes. Gotta beat the game by then!

const FIRST_SCENE := preload("res://scenes/rooms/opening.tscn")

@onready var time := $MarginContainer/Time

var time_remaining := -1.

var tween :Tween
func reset_tween() -> Tween:
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	
	return tween

func _ready() -> void:
	time.hide()

func restart() -> void:
	
	time_remaining = 11. * 60.
	
	time.show()
	time.modulate.a = 0.0
	reset_tween().tween_property(time, "modulate:a", 1.0, 1.0)
	

func stop() -> void:
	
	time_remaining = -1.
	
	reset_tween().tween_property(time, "modulate:a", 0.0, 0.3)
	tween.tween_callback(time.hide)

func _process(delta: float) -> void:
	
	if time_remaining > 0:
		
		time_remaining -= delta
		
		# Time ran out. restart the game, stop da timer.
		if time_remaining <= 0:
			stop()
			
			# Reload the game, effectively.
			RoomManager.change_scene_to_packed(FIRST_SCENE)
	time.text = to_timer(max(time_remaining, 0))

func to_timer(seconds :float) -> String:
	
	var mins := floori(seconds / 60)
	var secs := int(seconds - (mins * 60))
	
	return digitize(mins, 2) + ":" + digitize(secs, 2)

func digitize(num :int, digits :int) -> String:
	
	var s := str(num)
	while s.length() < digits:
		s = "0" + s
	return s
