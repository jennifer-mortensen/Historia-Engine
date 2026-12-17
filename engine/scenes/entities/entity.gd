@tool

class_name Entity
extends CharacterBody2D
## Defines the Entity object, a mobile object within the game world (e.g.
## NPCs).

#region Constants
const CLASS_NAME: String = "Entity"
#endregion

#region Exports
@export var object_data: ObjectData
@export var appearance_data: AppearanceData
@export var movement_data: MovementData
@export var dialogue_data: DialogueData
@export var interaction_data: InteractionData
@export var entity_event_data: EntityEventData
#endregion

#region Variables
## The in-game name when this Entity last named itself. Used to tell automatic
## node names apart from names typed by hand.
var _last_display_name: String = ""
#endregion

#region Dependencies
@onready var interactable: Interactable = $Interactable
@onready var animation_player: AnimationPlayer = $Sprite2D/AnimationPlayer
@onready var ground_shadow: TextureRect = $GroundShadow
@onready var movement_agent: MovementAgent = $MovementAgent
@onready var sprite_2d: Sprite2D = $Sprite2D
#endregion

#region Engine Callbacks
## Initializes signals which allow the entity update information and
## synchronize updates with children.
func _ready() -> void:
	if not Engine.is_editor_hint():
		Movement.snap_to_grid(self)
	if sprite_2d != null and appearance_data.appearance != sprite_2d.get("texture"):
		appearance_data.appearance = sprite_2d.get("texture")
		push_warning("Mismatch detected and resolved between appearance_data.appearance and sprite texture. (Was the child's texture set manually?)")
	_last_display_name = object_data.name
	object_data.changed.connect(object_data_changed)
	appearance_data.changed.connect(appearance_data_changed)
	interactable.execute_action.connect(_on_interactable_execute_action)

## Updates animations for the entity.
func _physics_process(_delta: float) -> void:
	update_animations()
#endregion

#region Public Functions
## Synchronizes appearance data with the entity's sprite. Will also set the
## Entity's children to editable if it is not already.
func appearance_data_changed() -> void:
	if sprite_2d == null:
		return
	if Engine.is_editor_hint():
		get_parent().set_editable_instance(self, true)
	sprite_2d.set("texture", appearance_data.appearance)
	ground_shadow.set("visible", appearance_data.ground_shadow)

## In the editor only: renames the node to match its in-game name, unless the
## node was renamed by hand. Never renames while the game is running, so node
## names stay stable.
func object_data_changed() -> void:
	if not Engine.is_editor_hint() or object_data == null:
		return
	var is_automatic: bool = name == CLASS_NAME or name == _last_display_name.validate_node_name()
	_last_display_name = object_data.name
	if not is_automatic:
		return
	var new_name: String = object_data.name.validate_node_name()
	name = new_name if not new_name.is_empty() else CLASS_NAME

## Updates animations for the entity based on its current movement state and
## orientation.
func update_animations() -> void:
	var orientation: Vector2 = Vector2.DOWN
	if movement_data != null and movement_data.get("orientation") != null:
		orientation = movement_data.orientation
	animation_player.play("Idle" + Math.vector_to_string(orientation))
#endregion

#region Signal Handlers
## Signaled event that occurs when someone attempts to interact with the
## Entity. Calls the Entity's OnAction script.
func _on_interactable_execute_action() -> void:
	if interaction_data.get_interaction_flag(CampaignScript.get_side_of(self, CampaignScript.get_last_actor())):
		Scripting.execute(self, entity_event_data.on_action)
	else:
		Scripting.execute(self, entity_event_data.on_action_failed)
#endregion
