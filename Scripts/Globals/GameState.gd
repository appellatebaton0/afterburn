extends Node
## Stores global data about the player's progression and the game state.

signal run_ended # Emitted when a run ends.
signal run_began # Emitted when a run begins.

# NOTE: Temporary debug for starting a run off-rip.
func _ready() -> void:
	start_run()

## Start a new run.
func start_run() -> void:
	
	if _in_run: return
	
	# Reset the distance travelled.
	distance_traveled = 0.0
	
	# Reset the player's energy.
	energy_remaining = MAX_ENERGY
	
	# Mark the game as running.
	_in_run = true
	
	await TransitionManager.transition()
	get_tree().change_scene_to_file("res://Scenes/Tests/Demo.tscn")
	
	run_began.emit()

## Ends a run.
func end_run() -> void:
	
	# Can't end a run if there isn't one.
	if not _in_run: return
	_in_run = false
	
	await TransitionManager.transition()
	get_tree().change_scene_to_file("res://Scenes/UI/GameOver/GameOver.tscn")
	
	run_ended.emit()

# Whether the player is currently in a run.
var _in_run :bool 

# The current player.
var player :Player

# - Distance - #

var distance_traveled :float: # How far the player has gone.
	set(to):
		# Update the distance delta.
		distance_delta = to - distance_traveled
		
		# Set the variable to what it should be.
		distance_traveled = to
var distance_delta :float # How much the distance has changed since last update.

## Update the distance the player has travelled in this run.
func _update_distance_travelled() -> void:
	if not player: return
	
	# Distance travelled is just the furthest the player's gone.
	distance_traveled = max(player.global_position.x, distance_traveled)


# - Energy - # 

var energy_remaining :float = 0.0   # How much energy the player has left.
const MAX_ENERGY     :float = 20.0 # How much energy the player can have, total.

func change_energy(amount :float) -> void:
	energy_remaining = clampf(energy_remaining + amount, 0.0, MAX_ENERGY)
	
	# If energy just hit zero, end the run.
	if energy_remaining == 0.0:
		end_run()

## Depletes the remaining energy by a set amount.
func _deplete_energy(delta :float) -> void:
	change_energy(-delta)

func _process(delta: float) -> void:
	
	# If we're in a run, do all the necessary maintenence.
	if _in_run:
		_deplete_energy(delta)
		_update_distance_travelled()
