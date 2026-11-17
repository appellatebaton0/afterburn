class_name MaterialPile extends Area2D
## A pile of material(s) the player can collect during a run.

## How many actual materials collecting this pile gives the player.
@export var worth := 1

var _collected := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body :Node) -> void:
	
	## Make sure this pile is still up for collection.
	if not SpawnQueue.is_obj_available(self) or _collected: return
	
	## Make sure the incoming body is actually the player.
	if not body is Player: return
	
	## Collect the materials.
	
	_collected = true
	GameState.gain_materials(worth)
	
	hide() # TODO: Replace with minor animation.
