extends Sprite2D
# A simple little wobbly shadow that shows the player's last highscore in-world

func _ready() -> void:
	
	if GameState.distance_highscore < 50:
		hide()
		return
	
	global_position = Vector2(GameState.distance_highscore, -512.)
