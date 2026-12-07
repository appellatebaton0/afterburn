@abstract class_name Enemy extends CharacterBody2D
## The base class for the enemies.

@onready var area :Area2D = $Hurtbox

var _hit := false

func _process(_delta: float) -> void:
	
	if not Engine.is_editor_hint(): return
	try_hit()

## Try to hit any players in the hurtbox.
func try_hit() -> void:
	
	# Already hit someone; can't anymore
	if _hit: return
	
	# Look in the overlapping bodies for a player to hit.
	for body in area.get_overlapping_bodies():
		
		# Found a player to hit! Do that.
		if body is Player:
			
			# Make sure the hit's a success.
			if body.hit(self):
				
				# Shake da camera.
				Camera.shake(0.12, 90.0, 0.03)
				
				# Can only hit once per spawn.
				_hit = true
				break 

func despawn() -> void:
	_hit = false

func is_dead() -> bool:
	return _hit

## Kill this enemy.
func kill() -> bool:
	
	if _hit: return false
	
	## WARNING: Placeholder, just makes the enemy 
	## inable to hit the player.
	_hit = true
	
	return true
