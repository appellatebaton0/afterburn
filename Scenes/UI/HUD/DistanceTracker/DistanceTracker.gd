class_name DistanceTracker extends VBoxContainer
## Displays the distance travelled by the player in the current run.

@onready var _distance :Label         = $DistanceTravelled
@onready var _best     :RichTextLabel = $NewBest

func _process(_delta: float) -> void:
	
	_distance.text = Utils.to_meters_string(GameState.distance_traveled)
	
	_best.visible = GameState.distance_traveled >= GameState.distance_highscore
