class_name RandomSFX extends AudioStreamPlayer2D
## A simple sfx player that gets placed randomly in the world and
## plays a random ambient sound effect.

func _process(_delta: float) -> void:
	
	if not playing:
		playing = true

func setup(distance :float, _world :World) -> void:
	
	global_position = Vector2(distance, randf() * -6000.0)
