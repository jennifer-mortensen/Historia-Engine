@abstract
class_name Screen
extends Object
## Screen sizes and the UI layout unit. The one place these numbers live.

#region Constants
## The game's main resolution, widescreen (16:9).
const SIZE_HD: Vector2i = Vector2i(384, 216)
## The optional classic resolution (4:3): the same height, with the sides cut off.
const SIZE_SD: Vector2i = Vector2i(288, 216)
## The central area that all UI, and anything the player must see, stays inside.
## It's the SD screen minus a CRT-style margin (4 px at each side, 8 px at the
## top and bottom), so it looks the same in every video mode, including when
## overscan is cropped.
const SIZE_SAFE_AREA: Vector2i = Vector2i(280, 200)

## The base length for UI layout, in pixels. Positions, sizes and margins
## are whole multiples of it.
const UI_UNIT: int = 8
## Half a unit, allowed only for padding and gaps.
const UI_HALF_UNIT: int = 4
#endregion

#region Public Functions
## The largest window scale that fits on the player's screen, for a game drawn at
## resolution (see GameView.resolution).
static func max_window_scale(window: Window, resolution: Vector2i) -> int:
	var space: Vector2i = DisplayServer.screen_get_usable_rect(window.current_screen).size
	return maxi(mini(space.x / resolution.x, space.y / resolution.y), 1)
#endregion
