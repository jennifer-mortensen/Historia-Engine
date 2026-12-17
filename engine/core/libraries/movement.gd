@abstract
class_name Movement
extends Object
## Contains constant definitions and functions to facilitate movement within
## the game world.

#region Config Parameters
## Controls the movespeed of objects. Values represent tiles per second.
const MOVEMENT_SPEED_PLAYER: float = 4.0
const MOVEMENT_SPEED_NORMAL: float = 4.0
const MOVEMENT_SPEED_NONE: float = 0.0

## Grid-based movement parameters.
const MOVEMENT_COLLISION_MULTIPLIER: float = 1.1
const MOVEMENT_INCREMENTS_PER_TILE: int = 2
#endregion

#region Constants
## Area tile size in pixels.
const AREA_TILE_SIZE: int = 16
const INPUT_DIRECTIONS: Dictionary = {&"": Vector2.ZERO, InputActions.UP: Vector2.UP,
	InputActions.DOWN: Vector2.DOWN, InputActions.LEFT: Vector2.LEFT, InputActions.RIGHT: Vector2.RIGHT}

enum MovementSpeed { Normal, None, PlayerCharacter }
#endregion

#region Public Functions
## Returns the object's current move direction as a vector.
static func get_current_move_direction(object: Node2D) -> Vector2:
	return Data.get_resource_data(object, Data.RESOURCE_MOVEMENT, Data.RESOURCE_MEMBER_CURRENT_MOVE_DIRECTION, Vector2.ZERO)

## Returns the direction associated with the given input action.
static func get_movement_input_direction(action: StringName) -> Vector2:
	return INPUT_DIRECTIONS[action]

## Moves the object in the given direction.
static func move(object: Node2D, direction: Vector2) -> void:
	var movement_agent : MovementAgent = object.get(Data.MEMBER_MOVEMENT_AGENT)
	if movement_agent == null:
		return
	movement_agent.move(direction)
	await movement_agent.movement_complete

## Converts the given move speed to tiles/second.
static func movement_speed_to_velocity(speed: MovementSpeed) -> float:
	match speed:
		MovementSpeed.PlayerCharacter:
			return MOVEMENT_SPEED_PLAYER
		MovementSpeed.Normal:
			return MOVEMENT_SPEED_NORMAL
	return MOVEMENT_SPEED_NONE

## Sets the object's stored move direction.
static func set_current_move_direction(object: Node2D, direction: Vector2) -> void:
	CampaignScript.set_orientation(object, direction)
	Data.set_resource_data(object, Data.RESOURCE_MOVEMENT, Data.RESOURCE_MEMBER_CURRENT_MOVE_DIRECTION, direction)

## Snaps the given object to the grid.
static func snap_to_grid(object: Node2D) -> void:
	var position: Vector2 = object.get("position")
	if position == null:
		push_warning("Attempted to call snap_to_grid() on an object that has no position.")
		return
	position = position.snapped(Vector2.ONE * AREA_TILE_SIZE)
	position -= Vector2.ONE * (AREA_TILE_SIZE / 2)
	object.set("position", position)
#endregion
