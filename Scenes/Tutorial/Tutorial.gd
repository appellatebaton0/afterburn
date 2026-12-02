class_name Tutorial extends Node

@export var width := 45000.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	# The player's completed the tutorial.
	if GameState.distance_traveled > width:
		TutorialOverlay.trigger("gameplay")
