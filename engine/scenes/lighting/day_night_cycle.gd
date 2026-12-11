class_name DayNightCycle
extends CanvasModulate
## Script to control the day night cycle / light

#region Dependencies
var game_time: GameTime
#endregion

#region Export Variables
@export var gradient:GradientTexture1D
#endregion

#region Primary Functions
func _process(_delta: float) -> void:
	var value: float = (sin(GameTime.time - PI / 2) + 1.0) / 2.0
	self.color = gradient.gradient.sample(value)
#endregion
