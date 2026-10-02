extends StaticBody2D
## The main floor under the player.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	## Keep the platform under the player.
	global_position.x = GameState.distance_traveled
