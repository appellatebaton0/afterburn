class_name EnergyBar extends TextureProgressBar
## The bar that displays the player's remaining energy.

@export var danger_texture :Texture2D
@onready var normal_texture := texture_progress

# The easing applied to the remaining energy. See get_eased_energy.
const EASING := 0.8

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	max_value = GameState.MAX_ENERGY

func _process(delta: float) -> void:
	# Update the value of the progressbar.
	value = lerp(value, get_eased_energy(), Utils.get_halflife_weight(0.1, delta))
	
	texture_progress = normal_texture
	if GameState.energy_remaining < GameState.MAX_ENERGY * 0.4:
		
		
		var remaining_blink := value / (GameState.MAX_ENERGY * 0.4)
		
		if int(remaining_blink * 18) % 2 == 0 or remaining_blink < 0.3:
			texture_progress = danger_texture
		

## Returns the energy remaining, with it eased a little bit
## so the energy seems to go down slower as it nears zero, to
## create extra tension. 
## https://www.desmos.com/calculator/ct1pmgfymf
func get_eased_energy() -> float:
	
	var x := GameState.energy_remaining
	var m := GameState.MAX_ENERGY
	var e := EASING
	
	return m - ( pow(abs(x - m), e) / pow(m, e - 1) )
