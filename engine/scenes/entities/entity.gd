#/:://////////////////////////////////////////////
#/:: Entity Object
#/:://////////////////////////////////////////////
#	Defines the Entity object, a mobile object
#   within the game world (e.g. NPCs).    
#/:://////////////////////////////////////////////

@tool

class_name Entity
extends CharacterBody2D

#//////////////////////////////////////////////////////////////////////
# DEPENDENCIES
#//////////////////////////////////////////////////////////////////////

@onready var interactable: Interactable = $Interactable
@onready var animation_player: AnimationPlayer = $Sprite2D/AnimationPlayer
@onready var ground_shadow: TextureRect = $GroundShadow
@onready var movement_agent: MovementAgent = $MovementAgent
@onready var sprite_2d: Sprite2D = $Sprite2D

#//////////////////////////////////////////////////////////////////////
# EXPORT VARIABLES
#//////////////////////////////////////////////////////////////////////

@export var object_data: ObjectData
@export var appearance_data: AppearanceData
@export var movement_data: MovementData
@export var dialogue_data: DialogueData
@export var interaction_data: InteractionData
@export var entity_event_data: EntityEventData

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

const CLASS_NAME: String = "Entity"

#//////////////////////////////////////////////////////////////////////
# PRIMARY FUNCTIONS
#//////////////////////////////////////////////////////////////////////

#/:://////////////////////////////////////////////
#/:: PhysicsProcess
#/:://////////////////////////////////////////////
#	Updates animations for the entity.	
#/:://////////////////////////////////////////////
func _physics_process(_delta: float) -> void:
	update_animations()

#/:://////////////////////////////////////////////
#/:: Ready
#/:://////////////////////////////////////////////
#	Initializes signals which allow the entity
#	update information and synchronize updates
#   with children.
#/:://////////////////////////////////////////////
func _ready() -> void:
	if not Engine.is_editor_hint():
		Movement.snap_to_grid(self)
	if(sprite_2d != null && appearance_data.appearance != sprite_2d.get("texture")):
		appearance_data.appearance = sprite_2d.get("texture")
		print("WARNING: Mismatch detected and resolved between appearance_data.appearance and sprite texture. (Was the child's texture set manually?)")
	object_data.changed.connect(object_data_changed)
	appearance_data.changed.connect(appearance_data_changed)
	interactable.execute_action.connect(_on_interactable_execute_action)
	
#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

#/:://////////////////////////////////////////////
#/:: OnInteractableExecuteAction
#/:://////////////////////////////////////////////
#	Signaled event that occurs when someone
#	attempts to interact with the Entity.
#	Calls the Entity's OnAction script.
#/:://////////////////////////////////////////////
func _on_interactable_execute_action() -> void:
	if(interaction_data.get_interaction_flag(gamescript.get_side_of(self, gamescript.get_last_actor()))):
		gamescript.execute_script(self, entity_event_data.on_action)
	else:
		gamescript.execute_script(self, entity_event_data.on_action_failed)

#/:://////////////////////////////////////////////
#/:: AppearanceDataChanged
#/:://////////////////////////////////////////////
#	Synchronizes appearance data with the entity's
#	sprite. Will also set the Entity's children
#	to editable if it is not already.
#/:://////////////////////////////////////////////
func appearance_data_changed() -> void:
	if(sprite_2d == null):
		return	
	if Engine.is_editor_hint():
		get_parent().set_editable_instance(self, true)
	sprite_2d.set("texture", appearance_data.appearance)
	ground_shadow.set("visible", appearance_data.ground_shadow)

#/:://////////////////////////////////////////////
#/:: ObjectDataChanged
#/:://////////////////////////////////////////////
#	Updates the Entity's node name whenever
#	its in-game name is set.
#/:://////////////////////////////////////////////
func object_data_changed() -> void:
	if(object_data == null):
		return
	if(object_data.name == ""):
		self.name = CLASS_NAME
	else:
		self.name = object_data.name
		
#/:://////////////////////////////////////////////
#/:: UpdateAnimations
#/:://////////////////////////////////////////////
#	Updates animations for the entity based
#	on its current movement state and orientation.
#/:://////////////////////////////////////////////
func update_animations() -> void:
	var orientation: Vector2 = Vector2.DOWN
	if(movement_data != null && movement_data.get("orientation") != null):
		orientation = movement_data.orientation	
	animation_player.play("Idle" + Math.vector_to_string(orientation))
