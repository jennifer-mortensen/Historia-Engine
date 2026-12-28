@tool
@abstract
class_name Campaigns
extends Object
## Finds the campaign in use. Project Settings > Historia > Campaign names its Campaign
## file; the engine never names a campaign's folder itself. With no campaign set, or its
## file missing, that's an error, but current() is null and the engine still runs without one.

#region Constants
## The project setting that holds the Campaign file's uid or path.
const SETTING: String = "historia/campaign"
#endregion

#region Variables
## The last mistake reported, so it isn't repeated each time something asks for the campaign.
static var _last_error: String = ""
## The campaign in use. Godot unloads a file nothing is using, so without this it would be read
## from disk again each time something asks for it.
static var _campaign: Campaign = null
#endregion

#region Public Functions
## The campaign in use, or null if there isn't one.
static func current() -> Campaign:
	var path: String = ProjectSettings.get_setting(SETTING, "")
	if path.is_empty():
		_report("no campaign is set. Choose its Campaign file in %s." % SETTING)
		return null
	if not ResourceLoader.exists(path):
		_report("%s, set in %s, doesn't exist." % [path, SETTING])
		return null
	_campaign = load(path) as Campaign
	if _campaign == null:
		_report("%s, set in %s, isn't a Campaign." % [path, SETTING])
	return _campaign
#endregion

#region Private Functions
static func _report(error: String) -> void:
	if error != _last_error:
		_last_error = error
		push_error("Campaigns: " + error)
#endregion
