class_name MovementData
extends Resource
## Contains data about how an object should face and move about within the
## world.

#region Export Variables
## The object's current orientation (i.e. N, S, E, W).
@export var facing: MovementData.Orientation = MovementData.Orientation.Down:
	set(value):
		facing = value
		match(value):
			Orientation.Up:
				orientation = Vector2.UP
			Orientation.Down:
				orientation = Vector2.DOWN
			Orientation.Left:
				orientation = Vector2.LEFT
			Orientation.Right:
				orientation = Vector2.RIGHT
@export var move_speed: Movement.MovementSpeed = Movement.MovementSpeed.Normal
#endregion

#region Constant Definitions
enum Orientation { Up, Down, Left, Right }
#endregion

#region Member Variables
var current_move_direction: Vector2 = Vector2.ZERO
var orientation: Vector2 = Vector2.ZERO
#endregion

#region Primary Functions
## Standard constructor.
func _init(p_facing: MovementData.Orientation = MovementData.Orientation.Down, p_move_speed: Movement.MovementSpeed = Movement.MovementSpeed.Normal) -> void:
	self.facing = p_facing
	self.move_speed = p_move_speed
#endregion
