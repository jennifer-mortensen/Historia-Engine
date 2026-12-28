@abstract
class_name TvControls
extends Object
## How strong the TV's picture controls are: what the ends of each one do. A level is how
## far a control is from its middle, from -1 to 1, and 0 leaves the picture as it is.
## They adjust whatever the CRT preset does, and never replace it.
## Color Temp isn't here, because it picks from a list: see CrtPreset.color_temps.

#region Constants
## How bright the picture's light is at each end. The low end stays readable, so the
## player can always see enough to turn it back up.
const CONTRAST_LOW: float = 0.3
const CONTRAST_HIGH: float = 1.8
## How far black sinks or rises at each end. 1 is the whole way from black to white.
const BRIGHTNESS_LOW: float = -0.2
const BRIGHTNESS_HIGH: float = 0.18
## How far colors turn round the color wheel at either end, in degrees.
const HUE_RANGE: float = 35.0
## How much each pixel is blended with the two beside it, or pushed away from them. Pixel
## art has hard edges already, so a little goes a long way: -0.66 is an even blend of all
## three, and unreadable.
const SHARPNESS_LOW: float = -0.2
const SHARPNESS_HIGH: float = 0.16
#endregion

#region Public Functions
## What to multiply the picture's light by.
static func contrast(level: float) -> float:
	return _between(level, CONTRAST_LOW, 1.0, CONTRAST_HIGH)


## What to add to the picture, black included.
static func brightness(level: float) -> float:
	return _between(level, BRIGHTNESS_LOW, 0.0, BRIGHTNESS_HIGH)


## What to multiply the strength of the colors by: 0 is black and white.
static func saturation(level: float) -> float:
	return 1.0 + level


## How far to turn the colors, in the decoder's degrees. Higher levels go towards
## green, and lower ones towards red. Green is the decoder's negative direction.
static func hue(level: float) -> float:
	return -level * HUE_RANGE


## How much to exaggerate edges, or soften them if it's below 0.
static func sharpness(level: float) -> float:
	return _between(level, SHARPNESS_LOW, 0.0, SHARPNESS_HIGH)
#endregion

#region Private Functions
static func _between(level: float, low: float, middle: float, high: float) -> float:
	return lerpf(middle, high, level) if level > 0.0 else lerpf(middle, low, -level)
#endregion
