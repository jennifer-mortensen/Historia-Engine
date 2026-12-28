@tool
class_name ColorTemp
extends Resource
## One of the colors of white a TV's Color Temp control picks from. A CrtPreset lists them.

#region Constants
## How bright red, green and blue light each look.
const LUMINANCE: Vector3 = Vector3(0.2126, 0.7152, 0.0722)
#endregion

#region Exports
## What the TV calls it.
@export var display_name: String = ""
## Its temperature, such as 6500.
@export var kelvin: int = 6500
## How much red, green and blue light white has.
@export var light: Vector3 = Vector3.ONE
#endregion

#region Public Functions
## What to multiply the picture's red, green and blue light by. Balanced so white stays as
## bright, and only its color changes.
func balanced_light() -> Vector3:
	return light / light.dot(LUMINANCE)
#endregion
