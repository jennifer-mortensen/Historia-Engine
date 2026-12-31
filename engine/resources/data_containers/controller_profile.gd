@tool
class_name ControllerProfile
extends Resource
## A kind of controller, such as an NES one: its buttons, and what they do at first. Save one in
## Controllers.FOLDER and it shows up in the settings. The easiest way to make one is to copy
## another and change it.

#region Exports
## What the settings file calls this controller. It has to be unique. Never change it.
@export var id: StringName = &""
## The name shown to the player.
@export var display_name: String = ""
## Shown in the help box while this controller is picked. Leave empty for the row's own help.
@export_custom(PROPERTY_HINT_MULTILINE_TEXT, GameText.BOX) var help_text: StringName = &""
## Words to look for in the name a controller gives the computer, such as "dualsense". That's how
## Auto recognizes it. Capitals don't matter. Leave empty if it can't be recognized: players can
## still pick it.
@export var recognized_by: PackedStringArray = []
## Every button the player can use. Any other button does nothing on this controller. Confirm,
## Cancel and Menu each need a button that starts on them.
@export var buttons: Array[ControllerButton] = []
#endregion

#region Public Functions
## The button in a position, or null if this controller doesn't have one there.
func button_at(position: int) -> ControllerButton:
	for button in buttons:
		if button.position == position:
			return button
	return null


## The position of the button an action starts on, or InputBindings.UNBOUND.
func default_button(action: StringName) -> int:
	for button in buttons:
		if button.starting_action == action:
			return button.position
	return InputBindings.UNBOUND


## What's wrong with this profile, for whoever made it. Empty if it's fine.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if id.is_empty():
		found.append("it has no ID")
	if display_name.is_empty():
		found.append("it has no Display Name")
	if recognized_by.has(""):
		found.append("Recognized By has an empty line")
	var positions: Array[int] = []
	var actions: Array[StringName] = []
	for i in buttons.size():
		var button: ControllerButton = buttons[i]
		if button == null:
			found.append("button %d is empty" % i)
			continue
		var name: String = "button %d ('%s')" % [i, button.label]
		if button.label.is_empty():
			found.append(name + " has no Label")
		if button.icon == null:
			found.append(name + " has no Icon")
		elif button.icon.get_height() != InputIcons.HEIGHT:
			found.append(name + " has an Icon that isn't %d pixels tall" % InputIcons.HEIGHT)
		if button.position in positions:
			found.append(name + " has the same Position as another")
		positions.append(button.position)
		if button.starting_action.is_empty():
			continue
		if not InputBindings.button_settings().has(button.starting_action):
			found.append(name + " starts on '%s', which can't be on a button" % button.starting_action)
		elif button.starting_action in actions:
			found.append(name + " starts on '%s', but so does another" % button.starting_action)
		actions.append(button.starting_action)
	for action: StringName in InputBindings.button_settings():
		if action not in actions and action not in InputBindings.OPTIONAL_ACTIONS:
			found.append("no button starts on '%s'" % action)
	return found
#endregion
