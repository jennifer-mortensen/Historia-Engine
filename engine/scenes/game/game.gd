extends Node
## The game while it's being played. It stays loaded for the whole adventure and holds what
## every area shares, so areas don't have to bring their own.

#region Engine Callbacks
func _ready() -> void:
	var campaign: Campaign = Campaigns.current()
	# Campaigns has already reported what's wrong.
	if campaign == null:
		return
	_enter_area(campaign.starting_area)
#endregion

#region Private Functions
## Loads the area at path and adds it to the world.
func _enter_area(path: String) -> void:
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		push_error("Game: the area '%s' isn't a scene." % path)
		return
	%World.add_child(packed.instantiate())
#endregion
