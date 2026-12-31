@tool
@abstract
class_name Controllers
extends Object
## Finds the kinds of controller the game knows, and says which one is in use. Every
## ControllerProfile file in FOLDER is one, so adding a controller takes no code and nothing to
## register.

#region Constants
const FOLDER: String = "res://data/controllers"
## The one to use for a controller that no profile recognizes. Most copy Xbox's.
const FALLBACK: ControllerProfile = preload("res://data/controllers/xbox.tres")
## What the Controller setting can be besides a profile's ID. AUTO goes by the device in use.
const AUTO: StringName = &"auto"
const MOUSE_AND_KEYBOARD: StringName = &"mouse_and_keyboard"
#endregion

#region Variables
## Loaded the first time it's needed: see all.
static var _profiles: Array[ControllerProfile] = []
#endregion

#region Public Functions
## Every controller, by name.
static func all() -> Array[ControllerProfile]:
	if _profiles.is_empty():
		_load()
	return _profiles


## The controller with an ID, or null if there isn't one.
static func find(id: StringName) -> ControllerProfile:
	for profile in all():
		if profile.id == id:
			return profile
	return null


## The one that prompts and the Controls list should show right now, or null for the mouse and
## keyboard. On Auto, that's whatever the player is using.
static func shown() -> ControllerProfile:
	var chosen: StringName = Settings.get_value(Settings.CONTROLLER)
	if chosen == MOUSE_AND_KEYBOARD:
		return null
	if chosen == AUTO and InputDevice.current != InputDevice.Kind.CONTROLLER:
		return null
	return layout()


## The one whose buttons work right now. A controller always works, even while the player has
## chosen the mouse and keyboard, so this is never null.
static func layout() -> ControllerProfile:
	var chosen: ControllerProfile = find(Settings.get_value(Settings.CONTROLLER))
	return _recognize(Input.get_joy_name(InputDevice.controller)) if chosen == null else chosen
#endregion

#region Private Functions
static func _load() -> void:
	for file in ResourceLoader.list_directory(FOLDER):
		if file.get_extension() not in ["tres", "res"]:
			continue  # Such as a picture, kept beside the profile that uses it.
		var path: String = FOLDER.path_join(file)
		var profile: ControllerProfile = load(path) as ControllerProfile
		if profile == null:
			push_error("Controllers: %s isn't a ControllerProfile, or something it uses is missing." % path)
		elif _is_usable(profile):
			_profiles.append(profile)
	_profiles.sort_custom(func(profile: ControllerProfile, other: ControllerProfile) -> bool:
		return profile.display_name.naturalnocasecmp_to(other.display_name) < 0)


## Reports a profile's mistakes. One that has any is left out, because it could leave the player
## with no way to confirm or cancel.
static func _is_usable(profile: ControllerProfile) -> bool:
	if Engine.is_editor_hint():
		return true  # The editor has no settings to check it against.
	var problems: PackedStringArray = profile.problems()
	if profile.id in [AUTO, MOUSE_AND_KEYBOARD]:
		problems.append("its ID, '%s', means something else" % profile.id)
	if _profiles.any(func(other: ControllerProfile) -> bool: return other.id == profile.id):
		problems.append("it has the same ID as another, '%s'" % profile.id)
	if problems.is_empty():
		return true
	push_error("Controllers: left out %s: %s." % [profile.resource_path, "; ".join(problems)])
	return false


## Guesses which kind a controller is from the name it gives. The longest matching word wins, so
## a profile for "nintendo 64" beats one for any "nintendo".
static func _recognize(joy_name: String) -> ControllerProfile:
	var best: ControllerProfile = FALLBACK
	var best_length: int = 0
	for profile in all():
		for word in profile.recognized_by:
			if word.length() > best_length and joy_name.containsn(word):
				best = profile
				best_length = word.length()
	return best
#endregion
