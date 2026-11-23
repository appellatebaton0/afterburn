@tool
class_name DroneBomb extends AttackDrone

const BOMB_SCENE := preload("res://Scenes/Enemy/Drones/AttackDrone/DroneBomb/Bomb/Bomb.tscn")

@export var throw_force := 300.0
@export var throw_torque := 1000.0
@export_range(0.0, TAU) var throw_angle := TAU / 3.0

@onready var fire_point :Marker2D = $FirePoint

## The bombs are reusable, so we can just give each instance
## of this kind of drone an instance of the bomb.
var _bomb :Bomb

func _ready() -> void:
	
	_bomb = BOMB_SCENE.instantiate()
	_bomb.thrower = self
	
	get_parent().add_child(_bomb)

func on_attack_start() -> void:
	
	print("- > ", _bomb.global_position, " f ", fire_point.global_position)
	_bomb.reset(Vector2.from_angle(-throw_angle) * throw_force, throw_torque * 20.0)
	_bomb.global_position = fire_point.global_position

func on_attack_end() -> void:
	pass
