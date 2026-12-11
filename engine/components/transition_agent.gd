#@tool

class_name TransitionAgent
extends Area2D
## Defines a TransitionAgent Node.

#region Member Variables
## The area this leads to. A path, not a loaded scene, so two areas can lead to
## each other: the target is only loaded when someone walks through.
@export_file("*.tscn") var target_area: String
@export var destination_tag: String
#endregion

#region Custom Functions
func _find_destination_tag(scene: Node, tag: String) -> void:
	for i in scene.get_children():
		print(i)

## Swaps the current area for the target area. Godot frees the old area.
## Deferred to the end of the frame, because this runs during the physics update.
func _transition_scene() -> void:
	if target_area.is_empty():
		push_error("%s leads nowhere: its Target Area isn't set." % get_parent().name)
		return
	get_tree().call_deferred("change_scene_to_file", target_area)
#endregion

#region Signal Functions
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		_transition_scene()
#endregion
