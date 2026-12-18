@tool
class_name MenuOption
extends Node
## One choice in a menu. Add it as a child of a menu, such as CarouselMenu, which
## draws it. Its event scripts decide when it can be chosen and what it does.

#region Signals
## The text or disabled state changed, so the menu should redraw.
signal changed
## The player chose this option.
signal chosen
#endregion

#region Exports
## The text shown in the menu.
@export var text: String = "":
	set(value):
		if text == value:
			return
		text = value
		changed.emit()
## Disabled options are greyed out and skipped.
@export var disabled: bool = false:
	set(value):
		if disabled == value:
			return
		disabled = value
		changed.emit()

@export_group("Event Scripts")
## Its main() returns true if the option can be chosen. Asked when the menu opens,
## and each time it gets focus back. It has to answer at once, so it can't await.
@export var enabled_when: Script
## Runs when the player chooses this option.
@export var on_chosen: Script
#endregion

#region Engine Callbacks
func _ready() -> void:
	if Engine.is_editor_hint():
		return
	MenuStack.focus_changed.connect(_on_focus_changed)
	_update_disabled()
#endregion

#region Public Functions
## Called by the menu when the player confirms this option.
func choose() -> void:
	if disabled:
		return
	chosen.emit()
	Scripting.execute(self, on_chosen)
#endregion

#region Private Functions
func _update_disabled() -> void:
	if enabled_when != null:
		disabled = not enabled_when.main(self)
#endregion

#region Signal Handlers
func _on_focus_changed(menu: Node) -> void:
	if menu == get_parent():
		_update_disabled()
#endregion
