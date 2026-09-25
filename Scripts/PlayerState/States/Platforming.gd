class_name PlatformingPlayerState extends PlayerState
## The [Player]'s default state. Allows for all the basic movement mechanics;
## Jumping, Dashing, Sliding.

#region ## -- SETTINGS -- ##

@export_group("Jumping & Gravity", "jump_")
@export var jump_coyote_time :float ## How long the player can still jump after leaving the ground.
@export var jump_buffering   :float ## How long the jump input is remembered after it's pressed.
@export var jump_force       :float ## How much upwards force is applied on jump.
@export var gravity          :float ## How much downwards force is applied while in the air.

@export_group("Dashing", "dash_")
@export var dash_cooldown    :float ## The cooldown between dashes.
@export var dash_buffering   :float ## How long the dash input is rememebered after it's pressed.
@export var dash_time        :float ## How long the dash lasts.

@export_group("Sliding", "slide_")
@export var slide_cooldown    :float ## The cooldown between dashes.
@export var slide_buffering   :float ## How long the dash input is rememebered after it's pressed.
@export var slide_time        :float ## How long the dash lasts.

@export_group("Movement")
@export var move_speed :float ## How fast the player moves to the right at the start. (b in y = mx+b)
@export var move_slope :float ## How fast the player speeds up as the game continues. (m in y = mx+b)
@export var move_accel :float ## How fast the player's speed gets to what it should be, in u/s.

#endregion

## -- OTHER VARIABLES -- ##

## The substate of the platformer. A mini state-machine inside the state.
enum SubState {RUNNING, DASHING, SLIDING}
var _substate := SubState.RUNNING

## Cooldown inputs for dashing / sliding.
@onready var _dash_input  := Utils.CooldownInput.new("Dash",  dash_buffering, dash_cooldown)
@onready var _slide_input := Utils.CooldownInput.new("Slide", dash_buffering, dash_cooldown)

func _player_physics_process(_delta:float):
	
	
	
	pass
