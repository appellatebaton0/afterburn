@abstract class_name Enemy extends CharacterBody2D
## The base class for the enemies.

@onready var area :Area2D = $Hurtbox

var _hit := false

func _process(_delta: float) -> void:
	
	if area.has_overlapping_bodies() and not _hit:
		
		if not GameState.player: return
		
		_hit = true
		
		# Player was using a gadget, so just gadget break.
		if GameState.player.get_current_state() is Gadget:
			GameState.player.transition(PlatformingPlayerState)
		
		# Player wasn't, so kill 'em.
		else:
			GameState.player.velocity = Vector2(-4800.0, -2400.0)
			GameState.end_run()

func despawn() -> void:
	_hit = false

## Kill this enemy.
func kill() -> bool:
	
	if _hit: return false
	
	## WARNING: Placeholder, just makes the enemy 
	## inable to hit the player.
	_hit = true
	
	return true
