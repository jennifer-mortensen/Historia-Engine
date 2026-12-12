class_name CampaignScript
extends Node
## Contains the bulk of functions necessary for interacting with game
## objects.

#region Custom Functions
## Returns an instance of the interact action.
static func action_interact() -> Action:
	return Action.create(Action.ActionType.Interact)

## Returns an instance of a move action for the given vector.
static func action_move(direction: Vector2) -> Action:
	return Action.create(vector_to_move_action_type(direction))

## Adds a command to the given object's action queue.
static func assign_command(object: Node, command: Action, clear_queue: bool = false) -> void:
	var action_queue: ActionQueue = Data.get_resource_data(object, Data.RESOURCE_OBJECT, Data.RESOURCE_MEMBER_ACTION_QUEUE)
	if(action_queue == null):
		return
	if(clear_queue):
		clear_all_actions(object)
	action_queue.add(command)

## Begins conversation for the object. If the object has default dialogue
## parameters set, those parameters will be used.
static func begin_conversation(object_self: Node, pc_speaker: Node2D, face_target_flag: bool = true, 
	dialogue: DialogueResource = null, balloon_type: Dialogue.BalloonType = Dialogue.BalloonType.Undefined) -> void:
	
	if(dialogue == null && get_dialogue_file(object_self) != null):
		dialogue = get_dialogue_file(object_self)
	if(balloon_type == Dialogue.BalloonType.Undefined && get_dialogue_balloon_type(object_self) != Dialogue.BalloonType.Undefined):
		balloon_type = get_dialogue_balloon_type(object_self)

	if(dialogue == null || balloon_type == Dialogue.BalloonType.Undefined):
		return
				
	Dialogue.start_dialogue(object_self, pc_speaker, dialogue, balloon_type)
	
	if(face_target_flag):
		face_target(object_self, pc_speaker)
		
## Clears the object's action queue.
static func clear_all_actions(object: Node) -> void:
	var action_queue: ActionQueue = Data.get_resource_data(object, Data.RESOURCE_OBJECT, Data.RESOURCE_MEMBER_ACTION_QUEUE)
	if(action_queue == null):
		return
	action_queue.clear()

## Calls the script without parameters. View the executed_script.gd script
## in templates for a standardized receiver script. Await it to wait for
## scripts that pause partway through.
static func execute_script(object_self: Node, script: Script) -> Variant:
	return await Scripting.execute(object_self, script)

## Calls the script with the given parameters. View the w        
## executed_script_args.gd script in templates for a standardized receiver 
## script. Await it to wait for scripts that pause partway through.
static func execute_script_with_args(object_self: Node, script: Script, args: Array) -> Variant:  
	return await Scripting.execute_with_args(object_self, script, args)
	
## Commands the given object to face the target.
static func face_target(object: Node2D, target: Node2D) -> void:
	set_orientation(object, Math.angle_to_vector_cardinal(get_angle_between(object, target)))
	 
## Finds a child of the given parent by the given object type.
static func find_child_by_type(parent: Node, type: Variant) -> Variant:
	for child: Node in parent.get_children():
		if (is_instance_of(child, type)):
			return child
		var grandchild: Node = find_child_by_type(child, type)
		if (grandchild != null):
			return grandchild
	return null
	
## Returns the angle between two objects in degrees.
static func get_angle_between(object_1: Node2D, object_2: Node2D) -> float:
	var angle: float = rad_to_deg(object_1.position.angle_to_point(object_2.position))
	if(angle < 0):
		angle = angle + 360.0
	return angle

## Returns the type of the action. Returns none on error.
static func get_action_type(action: Action) -> Action.ActionType:
	return Data.get_data(action, Data.MEMBER_ACTION_TYPE, Action.ActionType.None)
	
## Returns the object's current animation, as a constant value. Returns
## ANIMATION_NONE on error.
static func get_animation(object: Node2D) -> int:
	return GameAnimation.get_animation(object)
	
## Gets the appearance (i.e. the texture) of the object.
@warning_ignore("unused_parameter")
static func get_appearance(object: Node, appearance: Node) -> Texture2D:
	return Data.get_resource_data(object, Data.RESOURCE_APPEARANCE, Data.RESOURCE_MEMBER_APPEARANCE, null)

## Returns TRUE if the given object's queue can be modified.
static func get_commandable(object: Node) -> bool:
	var action_queue: ActionQueue = Data.get_resource_data(object, Data.RESOURCE_OBJECT, Data.RESOURCE_MEMBER_ACTION_QUEUE)
	if(action_queue == null):
		return false
	return action_queue.is_locked()

## Returns the given object's current action.
static func get_current_action(object: Node) -> Action:
	var action_queue: ActionQueue = Data.get_resource_data(object, Data.RESOURCE_OBJECT, Data.RESOURCE_MEMBER_ACTION_QUEUE)
	if(action_queue == null):
		return null
	return action_queue.get_active_action()

## Returns the object's current move direction as a vector.
static func get_current_move_direction(object: Node2D) -> Vector2:
	return Movement.get_current_move_direction(object)

## Returns the OnAction event script for the entity.
static func get_entity_event_on_action(object: Node2D) -> Script:
	return Data.get_resource_data(object, Data.RESOURCE_ENTITY_EVENTS, Data.RESOURCE_MEMBER_ENTITY_EVENT_ON_ACTION, null)

## Returns the object's default dialogue balloon type. Returns
## BalloonType.Undefined on error.
static func get_dialogue_balloon_type(object: Node) -> Dialogue.BalloonType:
	return Data.get_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_BALLOON_TYPE, Dialogue.BalloonType.Undefined)
	
## Returns TRUE if the object will face a speaker when dialogue is
## initiated.
static func get_dialogue_face_speaker_flag(object: Node) -> bool:
	return Data.get_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_FACE_SPEAKER, false)
	
## Returns the object's dialogue resource file.
static func get_dialogue_file(object: Node) -> DialogueResource:
	return Data.get_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_FILE, null)
	
## Returns TRUE if the object has been flagged to restore its previous
## facing after dialogue.
static func get_dialogue_restore_facing_flag(object: Node2D) -> bool:
	return Data.get_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_RESTORE_FACING, false)

## Returns the soundscape the object's dialogue plays with, or null if it has none.
static func get_dialogue_soundscape(object: Node) -> SoundscapeData:
	return Data.get_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_SOUNDSCAPE, null)

## Returns the entity's voice file for dialogue.
static func get_dialogue_voice(object: Node) -> AudioStream:
	return Data.get_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_VOICE, null)
	
## Returns TRUE if the object has an active ground shadow.
static func get_ground_shadow_enabled(object: Node) -> bool:
	return Data.get_resource_data(object, Data.RESOURCE_APPEARANCE, Data.RESOURCE_MEMBER_GROUND_SHADOW, false)

## Returns TRUE if the object is flagged to interact with objects on its
## back side.
static func get_interact_back(object: Node2D) -> bool:
	return Data.get_resource_data(object, Data.RESOURCE_INTERACTION, Data.RESOURCE_MEMBER_INTERACT_BACK, false)
	
## Returns TRUE if the object is flagged to interact with objects on its
## front side.
static func get_interact_front(object: Node2D) -> bool:
	return Data.get_resource_data(object, Data.RESOURCE_INTERACTION, Data.RESOURCE_MEMBER_INTERACT_FRONT, false)
	
## Returns TRUE if the object is flagged to interact with objects on its
## left side.
static func get_interact_left(object: Node2D) -> bool:
	return Data.get_resource_data(object, Data.RESOURCE_INTERACTION, Data.RESOURCE_MEMBER_INTERACT_LEFT, false)
	
## Returns TRUE if the object is flagged to interact with objects on its
## right side.
static func get_interact_right(object: Node2D) -> bool:
	return Data.get_resource_data(object, Data.RESOURCE_INTERACTION, Data.RESOURCE_MEMBER_INTERACT_RIGHT, false)
	
## Returns TRUE if in the object is engaged in dialogue.
static func get_is_in_dialogue(object: Node) -> bool:
	return Data.get_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALGOUE_IS_IN_DIALOGUE, false)
	
## Returns the object's movement speed.
static func get_movement_speed(object: Node2D) -> Movement.MovementSpeed:
	return Data.get_resource_data(object, Data.RESOURCE_MOVEMENT, Data.RESOURCE_MEMBER_MOVE_SPEED, Movement.MovementSpeed.None)
	
## Returns the object's game name.
static func get_object_name(object: Node) -> String:
	return Data.get_resource_data(object, Data.RESOURCE_OBJECT, Data.RESOURCE_MEMBER_OBJECT_NAME, "")

## Returns the last pc to interact with an interactable.
static func get_last_actor() -> Node2D:
	return GameEvents.last_actor

## Returns the last npc to engage in conversation.
static func get_npc_speaker() -> Node2D:
	return GameEvents.last_npc_speaker

## Gets the object's orientation, which controls animations and directional-
## based behaviors.
static func get_orientation(object: Node2D) -> Vector2:
	return Data.get_resource_data(object, Data.RESOURCE_MOVEMENT, Data.RESOURCE_MEMBER_ORIENTATION, Vector2.ZERO)

## Returns the last pc to engage in conversation.
static func get_pc_speaker() -> Node2D:
	return GameEvents.last_pc_speaker

## Returns the side of source that the target is on as an orientation.
static func get_side_of(source: Node2D, target: Node2D) -> Vector2:
	return Math.angle_to_vector_cardinal(Math.clamp_angle(get_angle_between(source, target) - Math.vector_to_angle(get_orientation(source))) - 180)
	
## Gets the object's tag.
static func get_tag(object: Node2D) -> String:
	return Data.get_resource_data(object, Data.RESOURCE_OBJECT, Data.RESOURCE_MEMBER_OBJECT_TAG, "")

## Returns the vector associated with the given move action (e.g. a move
## down action would return Vector2.DOWN).
static func move_action_to_vector(move_action: Action) -> Vector2:
	match(move_action.get("action_type")):
		Action.ActionType.MoveDown:
			return Vector2.DOWN
		Action.ActionType.MoveLeft:
			return Vector2.LEFT
		Action.ActionType.MoveRight:
			return Vector2.RIGHT
		Action.ActionType.MoveUp:
			
			return Vector2.UP
	return Vector2.ZERO

## Plays a cutscene over the current game, pausing the world underneath.
## Await it to wait until the cutscene has ended. A soundscape, if given, plays
## for the cutscene's duration.
static func play_cutscene(dialogue: DialogueResource, title: String = Dialogue.DIALOGUE_START_TAG, style: CutsceneStyle = null, soundscape: SoundscapeData = null) -> void:
	await Cutscene.play(dialogue, title, style, soundscape)

## Saves the game.
static func save_game() -> void:
	pass
	
## Sets the object's current animation.
static func set_animation(object: Node2D, animation: int) -> void:
	GameAnimation.set_animation(object, animation)

## Sets the appearance (i.e. the texture) of the object.
static func set_appearance(object: Node, appearance: Texture2D) -> void:
	Data.set_resource_data(object, Data.RESOURCE_APPEARANCE, Data.RESOURCE_MEMBER_APPEARANCE, appearance)
	
## Sets whether the target's action queue can be modified.
static func set_commandable(object: Node, commandable: bool) -> void:
	var action_queue: ActionQueue = Data.get_resource_data(object, Data.RESOURCE_OBJECT, Data.RESOURCE_MEMBER_ACTION_QUEUE)
	if(action_queue == null):
		return
	action_queue.lock_queue(commandable)
	
## Sets the object's default dialogue balloon type.
static func set_dialogue_balloon_type(object: Node, balloon_type: Dialogue.BalloonType) -> void:
	Data.set_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_BALLOON_TYPE, balloon_type)	
	
## Sets whether the object will face targets it engages in dialogue with.
static func set_dialogue_face_speaker_flag(object: Node, face_speaker_flag: bool) -> void:
	Data.set_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_FACE_SPEAKER, face_speaker_flag)
	
## Sets the object's dialogue resource file.
static func set_dialogue_file(object: Node, dialogue: DialogueResource) -> void:
	Data.set_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_FILE, dialogue)

## Flags the object to restore its previous facing after dialogue.
static func set_dialogue_restore_facing_flag(object: Node2D, restore_facing: bool) -> void:
	Data.set_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_RESTORE_FACING, restore_facing)
	
## Sets the object's voice file for dialogue.
static func set_dialogue_voice(object: Node, voice: AudioStream) -> void:
	Data.set_resource_data(object, Data.RESOURCE_DIALOGUE, Data.RESOURCE_MEMBER_DIALOGUE_VOICE, voice)
	
## Sets whether the object's ground shadow is enabled.
static func set_ground_shadow_enabled(object: Node, enabled: bool) -> void:
	Data.set_resource_data(object, Data.RESOURCE_APPEARANCE, Data.RESOURCE_MEMBER_GROUND_SHADOW, enabled)

## Sets the OnAction event script for the entity.
static func set_entity_event_on_action(object: Node2D, event_script: Script) -> void:
	Data.set_resource_data(object, Data.RESOURCE_ENTITY_EVENTS, Data.RESOURCE_MEMBER_ENTITY_EVENT_ON_ACTION, event_script)

## Sets whether the object is flagged to interact with objects on its back
## side.
static func set_interact_back(object: Node2D, interact: bool) -> void:
	Data.set_resource_data(object, Data.RESOURCE_INTERACTION, Data.RESOURCE_MEMBER_INTERACT_BACK, interact)
	
## Sets whether the object is flagged to interact with objects on its front
## side.
static func set_interact_front(object: Node2D, interact: bool) -> void:
	Data.set_resource_data(object, Data.RESOURCE_INTERACTION, Data.RESOURCE_MEMBER_INTERACT_FRONT, interact)
	
## Sets whether the object is flagged to interact with objects on its left
## side.
static func set_interact_left(object: Node2D, interact: bool) -> void:
	Data.set_resource_data(object, Data.RESOURCE_INTERACTION, Data.RESOURCE_MEMBER_INTERACT_LEFT, interact)
	
## Sets whether the object is flagged to interact with objects on its right
## side.
static func set_interact_right(object: Node2D, interact: bool) -> void:
	Data.set_resource_data(object, Data.RESOURCE_INTERACTION, Data.RESOURCE_MEMBER_INTERACT_RIGHT, interact)

## Sets the object's movement speed.
static func set_movement_speed(object: Node2D, speed: Movement.MovementSpeed) -> void:
	Data.set_resource_data(object, Data.RESOURCE_MOVEMENT, Data.RESOURCE_MEMBER_MOVE_SPEED, speed)
	
## Sets the object's in game name.
static func set_object_name(object: Node, object_name: String) -> void:
	Data.set_resource_data(object, Data.RESOURCE_OBJECT, Data.RESOURCE_MEMBER_OBJECT_NAME, object_name)
	
## Sets the object's tag.
static func set_tag(object: Node, tag: String) -> void:
	Data.set_resource_data(object, Data.RESOURCE_OBJECT, Data.RESOURCE_MEMBER_OBJECT_TAG, tag)
	
## Sets the entity's orientation, which controls animations and directional-
## based behaviors.
static func set_orientation(object: Node2D, orientation: Vector2) -> void:
	if(orientation == Vector2.ZERO):
		return
	Data.set_resource_data(object, Data.RESOURCE_MOVEMENT, Data.RESOURCE_MEMBER_ORIENTATION, orientation)
	if(object.has_method("update_animations")):
		object.update_animations()

## Returns the move action associated with the given vector (e.g.
## Vector2.DOWN would return ActionType.MoveDown). Returns ActionType.None
## on error.
static func vector_to_move_action_type(vector: Vector2) -> Action.ActionType:
	match(vector):
		Vector2.DOWN:
			return Action.ActionType.MoveDown
		Vector2.LEFT:
			return Action.ActionType.MoveLeft
		Vector2.RIGHT:
			return Action.ActionType.MoveRight
		Vector2.UP:
			return Action.ActionType.MoveUp
	return Action.ActionType.None
#endregion
