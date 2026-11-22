class_name SapperState extends PlatformingPlayerState
## A basic platforming gadget, where nearby enemies
## get killed and the player gains energy and speed for each enemy.

## Energy per enemy killed.
@export var energy_gain := 0.4
## Speed per enemy killed.
@export var speed_gain := 400.0

## How close enemies have to be to die.
@export var sap_radius := 1550.0

func _player_physics_process(delta:float):
	
	super(delta)
	
	if not is_current(): return
	
	for enemy :Enemy in get_tree().get_nodes_in_group("Enemy"):
		
		# Stop, stop, he's already dead!
		if enemy.is_dead(): continue
		
		var dist := enemy.global_position.distance_to(_player.global_position)
		
		# Any close-enough enemies get sapped.
		if dist <= sap_radius:
			print("killin'")
			enemy.kill()
			## TODO: Particle effect on the enemy (line from player to enemy?)
			GameState.change_energy(energy_gain)
			print("Gained ", energy_gain, " -> ", GameState.energy_remaining)
			_player.velocity.x += speed_gain 
