class_name TvDisplay
extends Node
## Shows a TV's own display of its volume and controls. VideoAdjust and SoundDisplay say when.
## Each TV has a TvOverlay in this scene, whose Preset says which TV it belongs to: change its
## colors and names there.
## A display on the tube is drawn in a picture of its own, which GameView adds after the
## controls have changed the game's picture and before the CRT filter. So the controls never
## change it, but it gets scanlines and glow like everything else on the tube.
## One that isn't on the tube, such as a dial, is in the InFront layer instead, drawn over the
## window in window pixels: see TvOverlay.is_on_tube.

#region Variables
## The display of each CRT preset's TV. Presets that aren't TVs have none.
var _overlays: Dictionary[CrtPreset, TvOverlay] = {}
## The same for volume and the sound controls, for a TV whose sound comes from somewhere else.
var _sound_overlays: Dictionary[CrtPreset, TvOverlay] = {}
#endregion

#region Engine Callbacks
func _enter_tree() -> void:
	# The window itself, not the game's picture inside it. The layer has to know before it
	# enters the tree, which is just after this does.
	%InFront.custom_viewport = get_tree().root


func _ready() -> void:
	_find_overlays()
	_check_every_tv_has_one()


func _exit_tree() -> void:
	hide_overlay()
#endregion

#region Public Functions
## Shows the current TV's display until hide_overlay. selected is a TV
## control's setting, Settings.MASTER_VOLUME, TvOverlay.RESET, or empty for none of them. area is the part of the
## screen it can use. Call this again whenever a control changes. Shows nothing if the CRT
## preset isn't a TV, or the TV has nothing to show for what's selected.
func show_overlay(selected: StringName, area: Rect2i) -> void:
	var overlay: TvOverlay = _overlay_for(selected)
	if overlay == null or not overlay.shows(selected):
		hide_overlay()
		return
	overlay.update(selected, area)
	for other: TvOverlay in _all_overlays():
		other.visible = other == overlay
	if not overlay.is_on_tube():
		_clear_tube()
		return
	%Display.size = GameView.resolution
	%Display.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if GameView.tv_display == null:
		GameView.tv_display = %Display.get_texture()


## True while a TV's display is showing.
func is_showing() -> bool:
	return _all_overlays().any(func(overlay: TvOverlay) -> bool: return overlay.visible)


## Plays the sound the current TV makes when a control changes, if it has one. selected is that
## control's setting, as in show_overlay.
func play_change_sound(selected: StringName) -> void:
	var overlay: TvOverlay = _overlay_for(selected)
	if overlay != null and overlay.change_sound != null:
		UiSounds.play(overlay.change_sound)


func hide_overlay() -> void:
	# Hidden ones never draw, so none tries to show a control the new TV doesn't have.
	for overlay: TvOverlay in _all_overlays():
		overlay.hide()
	_clear_tube()
#endregion

#region Private Functions
## Sorts this scene's displays by the TV each belongs to.
func _find_overlays() -> void:
	for overlay: Node in %Display.get_children() + %InFront.get_children():
		if overlay is not TvOverlay:
			continue
		if overlay.preset == null:
			push_error("TvDisplay: '%s' has no Preset, so no TV shows it. Set its Preset in tv_display.tscn."
				% overlay.name)
			continue
		var found: Dictionary[CrtPreset, TvOverlay] = _sound_overlays if overlay.sound_only else _overlays
		if found.has(overlay.preset):
			push_error("TvDisplay: '%s' and '%s' in tv_display.tscn are both for the '%s' TV. Only the first one shows."
				% [found[overlay.preset].name, overlay.name, overlay.preset.display_name])
			continue
		found[overlay.preset] = overlay


## A TV without one still works, so say what's missing instead of quietly showing nothing.
func _check_every_tv_has_one() -> void:
	for preset in CrtPresets.ALL:
		if preset.is_tv and not _overlays.has(preset):
			push_error(("TvDisplay: the '%s' TV has no on-screen display, so nothing shows when its controls change. "
				+ "Add a TvOverlay to tv_display.tscn and set its Preset to %s.")
				% [preset.display_name, preset.resource_path])


## The current TV's display for a control, or null if it has none.
func _overlay_for(selected: StringName) -> TvOverlay:
	var preset: CrtPreset = Settings.current_crt_preset()
	var is_sound: bool = selected == Settings.MASTER_VOLUME or selected in Settings.SOUND_CONTROLS
	if is_sound and _sound_overlays.has(preset):
		return _sound_overlays[preset]
	return _overlays.get(preset)


func _all_overlays() -> Array[TvOverlay]:
	var all: Array[TvOverlay] = []
	all.assign(_overlays.values() + _sound_overlays.values())
	return all


func _clear_tube() -> void:
	if GameView.tv_display == null:
		return
	GameView.tv_display = null
	%Display.render_target_update_mode = SubViewport.UPDATE_DISABLED
#endregion
