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
@export var bolt_template :WobbleLine
var _bolts :Dictionary[WobbleLine, Enemy]

func find_bolt() -> WobbleLine:
	
	# Find existing one.
	for bolt in _bolts:
		if bolt.position.distance_to(Vector2.ZERO) < 150.0:
			return bolt
	
	# Make a new one.
	var new :WobbleLine = bolt_template.duplicate()
	
	bolt_template.add_sibling(new)
	
	_bolts[new] = null
	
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
	
	for bolt in _bolts:
		var enemy := _bolts[bolt]
		
		if enemy == null:
			bolt.modulate.a = 0.0
			continue
		
		bolt._real_points = PackedVector2Array([Vector2.ZERO, bolt.to_local(enemy.global_position)])
		
		bolt.modulate.a = move_toward(bolt.modulate.a, 0.0, delta * 3.0)
		
		if bolt.modulate.a == 0.0:
			_bolts[bolt] = null
	
	if not is_current(): return
	
	update_bolts()

func update_bolts() -> void:
	for enemy :Enemy in get_tree().get_nodes_in_group("Enemy"):
		
		# Stop, stop, he's already dead!
		if enemy.is_dead(): continue
		
		var dist := enemy.global_position.distance_to(_player.global_position)
		
		# Any close-enough enemies get sapped.
		if dist <= sap_radius:
			enemy.kill()
			
			GameState.change_energy(energy_gain)
			_player.velocity.x += speed_gain 
			
			# Run a bolt of electricity from the enemy sapped to the player.
			var bolt := find_bolt()
			_bolts[bolt] = enemy
			bolt.modulate.a = 1.0

# Still update bolts whilest in a temp state.
func while_temporary(_delta :float) -> void:
	update_bolts()
