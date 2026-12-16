@abstract class_name PlayerState extends Node
## Defines and implements a state the player can be in.

@warning_ignore_start("unused_signal")
signal entered 
signal exited

 ## The player this is a state for.
@onready var _player :Player = find_player()

# Find the player this state is under.
func find_player(a :Node = self) -> Player:
	
	while not a is Player and a != null:
		a = a.get_parent()
	
	return a

## The Gadget data for this state, if there is any.
var gadget_data :Gadget

## ANIMATION DEFINITION

# The default animation whilest in this state.
func get_default_animation() -> String:
	return "Idle"

# The oneshot animation played when entering this state.
func get_enter_animation() -> String:
	return ""

# The oneshot animation played when exiting this state.
# The incoming state's get_enter_state will override this if it exists.
func get_exit_animation() -> String:
	return ""

## TRANSITION DETECTION

# Ran when transitioning to this state, with optional arguments passed through [transition].
func on_enter(..._args:Array) -> void: pass 
# Ran when transitioning from this state, with the args passed to on_enter.
func on_exit(..._args:Array) -> void: pass

## PROCESSING

# Ran by the player during its physics_process,
# but before move_and_slide. Good for deciding velocity.
func _player_physics_process(_delta:float): pass

## MISC

# Overridable function that defines when a player can
# pass through semisolids during this state.
@abstract func can_pass_semisolids() -> bool

# Overridable function that determines how the player handles
# getting hit whilest in this state. Returns whether the hit was a success.
func on_hit(by :Node) -> bool:
	
	# Allow gadgets to catch hits with their own behavior.
	if gadget_data:
		return gadget_data.on_hit(by)
	
	# Fly backwards and end the run when hitting an Enemy.
	if by is Enemy or by is Bomb:
		
		# Flip it vertically depending on the direction we're
		# getting hit from.
		var dir := signf(by.global_position.x - _player.global_position.x)
		
		
		_player.modulate = Color(1.0, 0.0, 0.0, 1.0)
		GameState.frame_freeze(0.3)
		
		
		_player.velocity = Vector2(-4800.0 * dir, -2400.0)
		GameState.end_run()
	
	# Obstacles just slow the player down.
	elif by is Obstacle:
		
		GameState.frame_freeze(0.1)
		
		_player.velocity.x /= 5.0
	
	return true

## -- HELPER FUNCTIONS -- ##

# Whether this state is the current one.
func is_current(_recursive := false) -> bool:
	
	if not _player: return false
	
	var current := _player.get_current_state()
	
	if _recursive and current is TemporaryPlayerState:
		return current == self or current.get_return() == self
	
	return current == self

# Pushes out a transition request to the player.
# Purely for more simple state code.
func _transition(to:Variant, ...args:Array) -> void:
	# Call the function of the same name on the player, with the same args.
	_player.transition.callv([to] + args) # Callv supports trailing args.

# Pulls in the state finder from the player.
# Also for simpler state code.
func find_state(type:GDScript) -> PlayerState:
	if not _player: _player = find_player()
	return _player.find_state(type)

func _to_string() -> String:
	return (get_script() as Script).get_global_name() + ":" + str(get_instance_id()).right(3)

## Toggle some set of hitboxes to some state.
func toggle_hitboxes(array :Array[Node], to :bool) -> void:
	
	for node in array:
		
		if node is CollisionPolygon2D:
			node.set_deferred("disabled", !to)
		
		elif node is CollisionShape2D:
			node.set_deferred("disabled", !to)

## Ran whilest a proxy TemporaryState is running in this state's place.
func while_temporary(_delta :float) -> void: pass
