class_name SapperState extends PlatformingPlayerState
## A basic platforming gadget, where nearby enemies
## get killed and the player gains energy and speed for each enemy.

## Energy per enemy killed.
@export var energy_gain := 0.4
## Speed per enemy killed.
@export var speed_gain := 400.0

## How close enemies have to be to die.
@export var sap_radius := 1550.0

## The particles while in this state.
@export var particle :GPUParticles2D
## A line of electricity from any sapped enemy to the player.
@export var bolt_template :Line2D
var _bolts :Array[Line2D]

func find_bolt() -> Line2D:
	
	# Find existing one.
	for bolt in _bolts:
		if bolt.position.distance_to(Vector2.ZERO) < 150.0:
			return bolt
	
	# Make a new one.
	var new := bolt_template.duplicate()
	
	bolt_template.add_sibling(new)
	
	_bolts.append(new)
	
	return new

func on_enter(..._args:Array) -> void:
	if particle:
		particle.show()
		particle.restart()

func on_exit(..._args:Array) -> void:
	super()
	
	# Don't hide particles if leaving to a temp state.
	if _args[1] is TemporaryPlayerState:
		return
	
	if particle:
		particle.hide()

func _player_physics_process(delta:float):
	
	super(delta)
	
	if not is_current(): return
	
	for enemy :Enemy in get_tree().get_nodes_in_group("Enemy"):
		
		# Stop, stop, he's already dead!
		if enemy.is_dead(): continue
		
		var dist := enemy.global_position.distance_to(_player.global_position)
		
		# Any close-enough enemies get sapped.
		if dist <= sap_radius:
			enemy.kill()
			## TODO: Particle effect on the enemy (line from player to enemy?)
			GameState.change_energy(energy_gain)
			_player.velocity.x += speed_gain 
			
			var bolt := find_bolt()
			bolt.global_position = enemy.global_position
			bolt.show()
			
			for i in 2:
				await get_tree().process_frame
			bolt.hide()
			bolt.position = Vector2.ZERO
