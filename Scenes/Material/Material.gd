@tool
class_name MaterialPile extends Area2D
## A pile of material(s) the player can collect during a run.

## How many actual materials collecting this pile gives the player.
@export var worth := 1

@onready var pickup_sfx :AudioStreamPlayer2D = $Pickup
@onready var sprite :Sprite2D = $Sprite2D

@export var bounce_mag  := 30.0
@export var bounce_freq := 20.0

var _collected := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

var time := 0.0
func _process(delta: float) -> void:
	time += delta
	sprite.position.y = sin(time * bounce_freq) * bounce_mag

func _on_body_entered(body :Node) -> void:
	
	## Make sure this pile is still up for collection.
	if InstanceStrategy.is_obj_available(self) or _collected: return
	
	## Make sure the incoming body is actually the player.
	if not body is Player: return
	
	## Collect the materials.
	
	_collected = true
	GameState.gain_materials(worth)
	pickup_sfx.play()
	
	hide()

## Set up this crystal at some distance.
func setup(distance :float, world :World) -> void:
	
	if not world: return
	
	
	# Default the position to the distance.
	position.x = distance
	
	# Show the material.
	show()
	
	# Unmark it as collected.
	_collected = false
	
	# Place this atop a random semisolid at this distance.
	var height := world.get_random_semisolid_height(distance)
	position.y = (height + 0.5) * -SemiSolid.HEIGHT
