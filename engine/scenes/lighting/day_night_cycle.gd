class_name DayNightCycle
extends CanvasModulate
## Script to control the day night cycle / light

#region Exports
@export var gradient:GradientTexture1D
#endregion

#region Engine Callbacks
func _process(_delta: float) -> void:
	var value: float = (sin(GameTime.time - PI / 2) + 1.0) / 2.0
	self.color = gradient.gradient.sample(value)
#endregion
