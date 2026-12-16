class_name NitroSwitchState extends PlatformingPlayerState
## Literally just raises the speed cap to the moon and tanks
## acceleration. A little extra control on the enter/exit.

## An initial boost given when the gadget starts.
@export var initial_boost := 300.0
## A lesser boost given when the player dashes / slides.
@export var tempo_boost := 100.0
## A multiplier on horizontal velocity when the gadget ends.
@export_range(0.0, 1.0, 0.01) var exit_slowdown := 0.8

func on_enter(...args:Array) -> void:
	
	# Give a large boost if this gadget was just activated.
	if not args[1] is TemporaryPlayerState:
		_player.velocity.x += initial_boost

func on_exit(...args:Array) -> void:
	
	# Don't slowdown / hide particles if exiting for a temp state.
	# DO give the player an extra minor boost.
	if args[1] is TemporaryPlayerState:
		_player.velocity.x += tempo_boost
		return
	
	_player.velocity.x *= exit_slowdown
	
	if rolling:
		rolling.stop()
	if fire:
		fire.emitting = false
