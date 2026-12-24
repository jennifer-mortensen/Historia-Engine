@abstract
class_name Screens
extends Object
## Opens screens and menus, each on its own CanvasLayer, so they stay put on the screen
## instead of moving with the camera. Every screen opens this way:
##   Screens.open(SETTINGS_SCREEN, self)
## The layer goes away by itself when the screen closes (queue_free on the screen).

#region Constants
## The group every screen's CanvasLayer is in.
const GROUP: StringName = &"screens"
#endregion

#region Public Functions
## Opens a screen on its own layer, as a child of parent: if parent goes away, so does
## the screen. layer is one of UiLayers. Returns the screen.
static func open(scene: PackedScene, parent: Node, layer: int = UiLayers.SCREEN) -> Node:
	var canvas: CanvasLayer = CanvasLayer.new()
	canvas.layer = layer
	canvas.add_to_group(GROUP)
	# Screens are used while the world is paused.
	canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	var screen: Node = scene.instantiate()
	screen.tree_exited.connect(canvas.queue_free)
	canvas.add_child(screen)
	parent.add_child(canvas)
	return screen


## Closes every open screen, to go straight back to the game from however deep the player
## is. tree is any node's get_tree().
static func close_all(tree: SceneTree) -> void:
	for canvas: Node in tree.get_nodes_in_group(GROUP):
		canvas.queue_free()
#endregion
