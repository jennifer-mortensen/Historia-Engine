#/:://////////////////////////////////////////////
#/:: TransitionAgent Node
#/:://////////////////////////////////////////////
# 	Defines a TransitionAgent Node.
#/:://////////////////////////////////////////////

#@tool

class_name TransitionAgent
extends Area2D

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

#//////////////////////////////////////////////////////////////////////
# MEMBER VARIABLES
#//////////////////////////////////////////////////////////////////////

@export var target_scene: PackedScene:
	set(value):
		if value != null:
			if Data.get_class_name(value) != "Area":
			#if target_inherited_script == null || target_inherited_script.get_global_name() != "Area":
				printerr("ERROR: Selected PackedScene is not of Type: Area. Please select an appropriate PackedScene or change the Type of the selected PackedScene to Area.")
			else:
				target_scene = value
		else:
			target_scene = value

@export var destination_tag: String

#//////////////////////////////////////////////////////////////////////
# CUSTOM FUNCTIONS
#//////////////////////////////////////////////////////////////////////

func _find_destination_tag(scene: Node, tag: String) -> void:
	for i in scene.get_children():
		print(i)

func _transition_scene() -> void:
	var current_scene: Node2D = get_tree().current_scene
	print(current_scene)
ddd	var target_scene_instance: Node = target_scene.instantiate()
	get_tree().root.call_deferred("add_child", target_scene_instance)
	get_tree().root.call_deferred("remove_child", current_scene)
	print("area transitioned.")


#//////////////////////////////////////////////////////////////////////
# SIGNAL FUNCTIONS
#//////////////////////////////////////////////////////////////////////

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		_transition_scene()
