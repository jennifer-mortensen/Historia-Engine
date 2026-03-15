#/:://////////////////////////////////////////////
#/:: Movement Library
#/:///////////////////////////////////////////////
#	Contains constant definitions and functions
#	to facilitate movement within the game world.
#/::///////////////////////////////////////////////

class_name Movement
extends Node

#//////////////////////////////////////////////////////////////////////
# CONFIG PARAMETERS
#//////////////////////////////////////////////////////////////////////

# Controls the movespeed of objects. Values represent tiles per second.
const MOVEMENT_SPEED_PLAYER: float = 4.0
const MOVEMENT_SPEED_NORMAL: float = 4.0
const MOVEMENT_SPEED_NONE: float = 0.0

# Grid-based movement parameters.
const MOVEMENT_COLLISION_MULTIPLIER: float = 1.1
const MOVEMENT_INCREMENTS_PER_TILE: int = 2

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

# Area tile size in pixels.
const AREA_TILE_SIZE: int = 16
const INPUT_DIRECTIONS: Dictionary = {"": Vector2.ZERO, "move_up": Vector2.UP, "move_down": Vector2.DOWN, 
	"move_left": Vector2.LEFT, "move_right": Vector2.RIGHT}

enum MovementSpeed { Normal, None, PlayerCharacter }

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

#/:://////////////////////////////////////////////
#/:: GetCurrentMoveDirection
#/:://////////////////////////////////////////////
#	Returns the object's current move direction
#	as a vector.
#/:://////////////////////////////////////////////
static func get_current_move_direction(object: Node2D) -> Vector2:
	return Data.get_resource_data(object, Data.RESOURCE_MOVEMENT, Data.RESOURCE_MEMBER_CURRENT_MOVE_DIRECTION, Vector2.ZERO)

#/:://////////////////////////////////////////////
#/:: GetMovementInputDirection
#/:://////////////////////////////////////////////
#	Returns the direction associated with the
#	given input action.
#/:://////////////////////////////////////////////
static func get_movement_input_direction(action: String) -> Vector2:
	return INPUT_DIRECTIONS[action]

#/:://////////////////////////////////////////////
#/:: Move
#/:://////////////////////////////////////////////
#	Moves the object in the given direction.
#/:://////////////////////////////////////////////	
static func move(object: Node2D, direction: Vector2) -> void:
	var movement_agent : MovementAgent = object.get(Data.MEMBER_MOVEMENT_AGENT)
	if(movement_agent == null):
		return
	movement_agent.move(direction)
	await movement_agent.movement_complete

#/:://////////////////////////////////////////////
#/:: MovementSpeedToVelocity
#/:://////////////////////////////////////////////
#	Converts the given move speed to
#	tiles/second.
#/:://////////////////////////////////////////////	
static func movement_speed_to_velocity(speed: MovementSpeed) -> float:
	match(speed):
		MovementSpeed.PlayerCharacter:
			return MOVEMENT_SPEED_PLAYER
		MovementSpeed.Normal:
			return MOVEMENT_SPEED_NORMAL
	return MOVEMENT_SPEED_NONE	

#/:://////////////////////////////////////////////
#/:: SetCurrentMoveDirection
#/:://////////////////////////////////////////////
#	Sets the object's stored move direction.
#/:://////////////////////////////////////////////	
static func set_current_move_direction(object: Node2D, direction: Vector2) -> void:
	gamescript.set_orientation(object, direction)
	Data.set_resource_data(object, Data.RESOURCE_MOVEMENT, Data.RESOURCE_MEMBER_CURRENT_MOVE_DIRECTION, direction)

#/:://////////////////////////////////////////////
#/:: SnapToGrid
#/:://////////////////////////////////////////////
#	Snaps the given object to the grid. 
#/:://////////////////////////////////////////////
static func snap_to_grid(object: Node2D) -> void:
	var position: Vector2 = object.get("position")
	if(position == null):
		print_debug("WARNING: Attempted to call snap_to_grid() on an object that has no position.")
		return
	position = position.snapped(Vector2.ONE * AREA_TILE_SIZE)
	position -= Vector2.ONE * (AREA_TILE_SIZE / 2)
	object.set("position", position)
