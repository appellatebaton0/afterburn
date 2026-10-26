class_name Drone extends CharacterBody2D
## A robot that runs across the screen, and attacks in front of themself wildly.

@onready var detector :Area2D = $PlayerDetector
@onready var area :Area2D = $Hurtbox

## The max speed the robot can run with.
@export var max_speed := 2200.0

## How fast the robot accelerates to that max speed.
@export var acceleration := 1200.0

@export var amplitude := 196.0

## How fast the drone sways up and down.
@export var frequency := 50.0

## The y position this drone tries to be in.
var _anchor_y := 0.0

var _dir := 1.0

func _ready() -> void: spawn()

func _process(_delta: float) -> void:
	
	if area.has_overlapping_bodies() and GameState._in_run:
		if GameState.player:
			GameState.player.velocity = Vector2(-4800.0, -2400.0)
		GameState.end_run()

func _physics_process(delta: float) -> void:
	
	# Simple flying'
	velocity.x = move_toward(velocity.x, -max_speed, acceleration * delta)
	
	var new_dir := signf(_anchor_y - global_position.y)
	if new_dir: _dir = new_dir
	
	if is_stood_on():
		velocity.y += ((_anchor_y + amplitude) - global_position.y) * 30.0 * delta
	else:
		velocity.y += frequency * _dir
	
	# Move 'n slide!
	move_and_slide()
	
	queue_redraw()
	
	if is_stood_on():
		GameState.player.global_position.y = global_position.y - 384

var ty :float
func _draw() -> void:
	draw_line(Vector2(-10000.0, ty - position.y), Vector2(10000.0, ty - position.y), Color.FIREBRICK, 15.0)


## Spawning functions.
func spawn() -> void:
	velocity = Vector2.ZERO 
	_anchor_y = global_position.y
	global_position.y += amplitude

## Returns whether the player is standing on the drone.
func is_stood_on() -> bool:
	return detector.has_overlapping_bodies() and GameState.player and GameState.player.velocity.y <= 0
