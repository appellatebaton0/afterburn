class_name EnergyBar extends ProgressBar
## The bar that displays the player's remaining energy.

# The easing applied to the remaining energy. See get_eased_energy.
const EASING := 0.88 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	max_value = GameState.MAX_ENERGY

func _process(_delta: float) -> void:
	# Update the value of the progressbar.
	value = get_eased_energy()

## Returns the energy remaining, with it eased a little bit
## so the energy seems to go down slower as it nears zero, to
## create extra tension. 
## https://www.desmos.com/calculator/ct1pmgfymf
func get_eased_energy() -> float:
	
	var x := GameState.energy_remaining
	var m := GameState.MAX_ENERGY
	var e := EASING
	
	return m - ( pow(abs(x - m), e) / pow(m, e - 1) )
