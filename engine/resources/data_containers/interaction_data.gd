class_name InteractionData
extends Resource
## Contains data about how an object should act when interacted with.

#region Export Variables
## If TRUE, the object can be interacted with from the front.
@export var interact_front: bool = true
## If TRUE, the object can be interacted with from the back.
@export var interact_back: bool = true
## If TRUE, the object can be interacted with from the left.
@export var interact_left: bool = true
## If TRUE, the object can be interacted with from the right.
@export var interact_right: bool = true
#endregion

#region Primary Functions
## Standard constructor.
func _init(p_interact_front: bool = true, p_interact_back: bool = true, p_interact_left: bool = true, p_interact_right: bool = true) -> void:
	self.interact_front = p_interact_front
	self.interact_back = p_interact_back
	self.interact_left = p_interact_left
	self.interact_right = p_interact_right
#endregion

#region Custom Functions
## Returns the interaction flag for a given side.
func get_interaction_flag(side_of: Vector2) -> bool:
	match(side_of):
		Vector2.UP:
			return interact_front
		Vector2.DOWN:
			return interact_back
		Vector2.LEFT:
			return interact_left
		Vector2.RIGHT:
			return interact_right
	return false
#endregion
