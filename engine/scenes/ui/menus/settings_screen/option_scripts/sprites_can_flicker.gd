extends Object
## True while sprites are allowed to flicker, so settings that shape it matter.

#region Public Functions
static func main(object_self: Node) -> bool:
	return not Settings.get_value(Settings.DISABLE_SPRITE_FLICKER)
#endregion
