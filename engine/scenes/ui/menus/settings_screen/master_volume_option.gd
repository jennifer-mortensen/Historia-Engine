@tool
class_name MasterVolumeOption
extends SettingOption
## The Master volume row, which is also the TV's volume.

#region Private Functions
## Silent on a TV, which makes its own sound, if it has one: see TvOverlay.
func _play_change_sound(direction: int) -> void:
	if not Settings.is_tv_set():
		super(direction)
#endregion
