#/:://////////////////////////////////////////////
#/:: Math
#/:///////////////////////////////////////////////
#	 Contains math helper functions.
#/::///////////////////////////////////////////////

class_name Math
extends Node

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

#/:://////////////////////////////////////////////
#/:: AngleToVectorCardinal
#/:///////////////////////////////////////////////
#	 Converts an angle into a cardinal vector.
#    (i.e. N, S, E, W).
#/::///////////////////////////////////////////////
static func angle_to_vector_cardinal(angle: float) -> Vector2:
	if(angle >= 45 && angle < 135):
		return Vector2.DOWN
	if(angle >= 135 && angle < 225):
		return Vector2.LEFT
	if(angle >= 225 && angle < 315):
		return Vector2.UP
	return Vector2.RIGHT
	
#/:://////////////////////////////////////////////
#/:: ClampAngle
#/:://////////////////////////////////////////////
#	Clamps an angle within the bounds of 0-360.
#/:://////////////////////////////////////////////	
static func clamp_angle(angle: float) -> float:
	if(angle > 360.0):
		return clamp_angle(angle - 360.0)
	if(angle < 0.0):
		return clamp_angle(angle + 360.0)
	return angle
	
#/:://////////////////////////////////////////////
#/:: VectorToAngle
#/:://////////////////////////////////////////////
#	Converts an vector into an angle.
#/:://////////////////////////////////////////////
static func vector_to_angle(vector: Vector2) -> float:
	match(vector):
		Vector2.UP:
			return 180.0
		Vector2.DOWN:
			return 0.0
		Vector2.LEFT:
			return 90.0
		Vector2.RIGHT:
			return 270.0
	return 0.0
	
#/:://////////////////////////////////////////////
#/:: OrientationToString
#/:://////////////////////////////////////////////
#	Returns the name of a vector.
#/:://////////////////////////////////////////////
static func vector_to_string(vector: Vector2) -> String:
	match(vector):
		Vector2.UP:
			return "Up"
		Vector2.DOWN:
			return "Down"
		Vector2.LEFT:
			return "Left"
		Vector2.RIGHT:
			return "Right"
	return "Zero"
