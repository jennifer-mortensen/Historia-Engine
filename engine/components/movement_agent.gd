#/:://////////////////////////////////////////////
#/:: MovementAgent Node
#/:://////////////////////////////////////////////
# 	Defines a MovementAgent Node, which houses
#	and manipulates a tween that allows grid-based
#	movement.
#/:://////////////////////////////////////////////

class_name MovementAgent
extends ShapeCast2D

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

signal movement_complete

#//////////////////////////////////////////////////////////////////////
# MEMBER VARIABLES
#//////////////////////////////////////////////////////////////////////

var parent: Node2D

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

#/:://////////////////////////////////////////////
#/:: CheckCollision
#/:://////////////////////////////////////////////
#	Returns TRUE if moving to the specified
#	position would result in a collision.
#/:://////////////////////////////////////////////	
func check_collision(direction: Vector2) -> bool:
	self.target_position = position_delta(direction) * Movement.MOVEMENT_COLLISION_MULTIPLIER
	self.force_shapecast_update()
	return self.is_colliding()

#/:://////////////////////////////////////////////
#/:: FinishMovement
#/:://////////////////////////////////////////////
#	Finalizes movement, signaling to the object
#	that movement has been completed, as well
#	as resetting the move direction and updating
#	animations.
#/:://////////////////////////////////////////////	
func finish_movement() -> void:
	Movement.set_current_move_direction(parent, Vector2.ZERO)
	movement_complete.emit()
	if(parent.has_method("update_animations")):
		parent.update_animations()	

#/:://////////////////////////////////////////////
#/:: Initialize
#/:://////////////////////////////////////////////
#	Initializes the movement agent so that it
#	is prepared to handle movement.
#/:://////////////////////////////////////////////	
func initialize(p_parent: Node2D) -> void:
	parent = p_parent

#/:://////////////////////////////////////////////
#/:: Move
#/:://////////////////////////////////////////////
#	Commands the parent the movement agent is
#	attached to to move in the given direction.
#/:://////////////////////////////////////////////	
func move(direction: Vector2) -> void:
	if(parent == null):
		print("WARNING: MovementAgent unable to complete move() operation due to null parent.")
		return
	if(direction == Vector2.ZERO || gamescript.get_movement_speed(parent) == Movement.MovementSpeed.None || gamescript.get_current_move_direction(parent) != Vector2.ZERO):
		return

	Movement.set_current_move_direction(parent, direction)

	if(!check_collision(direction)):
		tween_position(direction)
	else:
		await get_tree().create_timer(.1).timeout
		finish_movement()
	
#/:://////////////////////////////////////////////
#/:: NewPosition
#/:://////////////////////////////////////////////
#	Calculate's a new position for the object
#	should it move in the given direction.
#/:://////////////////////////////////////////////	
func new_position(direction: Vector2) -> Vector2:
	return parent.global_position + position_delta(direction)
	
#/:://////////////////////////////////////////////
#/:: PositionDelta
#/:://////////////////////////////////////////////
#	Returns the change in position for the object
#	as a Vector2.
#/:://////////////////////////////////////////////			
func position_delta(direction: Vector2) -> Vector2:
	return direction * Movement.AREA_TILE_SIZE / Movement.MOVEMENT_INCREMENTS_PER_TILE	

#/:://////////////////////////////////////////////
#/:: TweenPosition
#/:://////////////////////////////////////////////
#	Tweens the object's toward a given new
#	position.
#/:://////////////////////////////////////////////		
func tween_position(direction: Vector2) -> void:
	var tween: Tween = create_tween()
	var velocity: float = Movement.movement_speed_to_velocity(gamescript.get_movement_speed(parent)) 
	
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(parent, "position", new_position(direction), 1 / (velocity * Movement.MOVEMENT_INCREMENTS_PER_TILE)).set_trans(Tween.TRANS_LINEAR)
	tween.tween_callback(func() -> void: finish_movement())
