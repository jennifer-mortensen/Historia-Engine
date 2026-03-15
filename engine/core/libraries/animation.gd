#/:://////////////////////////////////////////////
#/:: GameAnimation Library
#/:://////////////////////////////////////////////
#	Contains constants and functions for 
#	updating and reading objects' animations
#	within the game world.
#/:://////////////////////////////////////////////

class_name GameAnimation
extends Node

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

const ANIMATION_NONE: int = 0

const ANIMATION_LOOPING_IDLE_DOWN: int = 1
const ANIMATION_LOOPING_IDLE_LEFT: int = 2
const ANIMATION_LOOPING_IDLE_RIGHT: int = 3
const ANIMATION_LOOPING_IDLE_UP: int = 4
const ANIMATION_LOOPING_MOVE_DOWN: int = 5
const ANIMATION_LOOPING_MOVE_LEFT: int = 6
const ANIMATION_LOOPING_MOVE_RIGHT: int = 7
const ANIMATION_LOOPING_MOVE_UP: int = 8

const ANIMATIONS: Dictionary = {
	ANIMATION_LOOPING_IDLE_DOWN: "IdleDown",
	ANIMATION_LOOPING_IDLE_LEFT: "IdleLeft",
	ANIMATION_LOOPING_IDLE_RIGHT: "IdleRight",
	ANIMATION_LOOPING_IDLE_UP: "IdleUp",
	ANIMATION_LOOPING_MOVE_DOWN: "MoveDown",
	ANIMATION_LOOPING_MOVE_LEFT: "MoveLeft",
	ANIMATION_LOOPING_MOVE_RIGHT: "MoveRight",
	ANIMATION_LOOPING_MOVE_UP: "MoveUp" 
	}

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

#/:://////////////////////////////////////////////
#/:: GetAnimation
#/:://////////////////////////////////////////////
#	Returns the object's current animation,
#	as a constant value. Returns ANIMATION_NONE
#	on error.
#/:://////////////////////////////////////////////
static func get_animation(object: Node2D) -> int:
	var key: Variant
	var animation_player: AnimationPlayer = object.get(Data.MEMBER_ANIMATION_PLAYER)
	if(animation_player == null):
		return ANIMATION_NONE
	key = ANIMATIONS.find_key(animation_player.get("current_animation"))
	if(key == null):
		return ANIMATION_NONE
	return key

#/:://////////////////////////////////////////////
#/:: SetAnimation
#/:://////////////////////////////////////////////
#	Sets the object's current animation.
#/:://////////////////////////////////////////////
static func set_animation(object: Node2D, animation: int) -> void:
	var animation_player: AnimationPlayer = object.get(Data.MEMBER_ANIMATION_PLAYER)
	if(animation_player == null):
		print_debug("Attempted to call set_animation() but could not find an animation player.")
		return
	animation_player.play(ANIMATIONS[animation])
