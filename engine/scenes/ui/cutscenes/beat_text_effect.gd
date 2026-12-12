@tool
class_name BeatTextEffect
extends RichTextEffect
## Custom BBCode tag [beat id=N]. Draws its text at the opacity stored for beat N,
## so each beat of a cutscene page can fade in separately.

#region Member Variables
## The tag name this effect responds to. Godot reads this variable.
var bbcode: String = "beat"
## Opacity of each beat, by id. The cutscene player animates these.
var alphas: Array[float] = []
#endregion

#region Primary Functions
func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	var id: int = int(char_fx.env.get("id", 0))
	if id < alphas.size():
		char_fx.color.a *= alphas[id]
	return true
#endregion
