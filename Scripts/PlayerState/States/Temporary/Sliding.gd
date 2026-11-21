class_name SlidingPlayerState extends TemporaryPlayerState
## Allows the [Player] to slide with a lower vertical hitbox when they
## press the sliding input. This is just dashing with a hitbox change.

## Hitboxes to enable once sliding's done.
@export var default_hitboxes :Array[Node]
## Hitboxes to enable when sliding starts.
@export var sliding_hitboxes :Array[Node]

## The area that stops the player from leaving the slide if
## there's anything in it.
@export var slide_continue_area :Area2D

func get_input_name(): return "Slide"

func get_default_animation() -> String:
	return "Slide"

func _player_physics_process(delta:float):
	
	if not is_current(): return
	
	## Transition out to the platformer to jump.
	_return_state.try_jump()
	_return_state.manage_gravity(delta)
	
	super(delta)
	

func get_gravity() -> float:
	return _return_state.get_gravity()

func on_enter(...args:Array) -> void:
	toggle_hitboxes(default_hitboxes, false)
	toggle_hitboxes(sliding_hitboxes, true)
	
	super(args)

func on_exit(..._args:Array) -> void:
	toggle_hitboxes(default_hitboxes, true)
	toggle_hitboxes(sliding_hitboxes, false)

func should_stop() -> bool:
	# Inserts checking for something above the player, w/ a failsafe
	# so the ceiling border doesn't keep the player sliding for eternity.
	return _input.cooldown_remaining() <= _cooldown and not (slide_continue_area.has_overlapping_bodies() and _player.global_position.y < 4100.0)

func toggle_hitboxes(array :Array[Node], to :bool) -> void:
	
	for node in array:
		
		if node is CollisionPolygon2D:
			node.set_deferred("disabled", !to)
		
		elif node is CollisionShape2D:
			node.set_deferred("disabled", !to)
