extends Node
## Stores global data about the player's progression and the game state.


## -- Run Progression -- ##

var distance_traveled :float: # How far the player has gone.
	set(to):
		# Update the distance delta.
		distance_delta = to - distance_traveled
		
		# Set the variable to what it should be.
		distance_traveled = to
var distance_delta :float # How much the distance has changed since last update.

func update_distance_travelled() -> void:
	# Get the player.
	var from := Player.get_instance()
	
	# Can't update the distance w/o a ref to the player.
	if not from: return 
	
	# Distance travelled is just the furthest the player's gone.
	# Resets when a run starts.
	distance_traveled = max(from.global_position.x, distance_traveled)

## Start a new run.
func start_run() -> void:
	
	# Reset the distance travelled.
	distance_traveled = 0.0
