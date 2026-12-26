extends Object
## True while there's a sprite limit, so sprites can flicker, so settings that shape it matter.

#region Public Functions
static func main(object_self: Node) -> bool:
	return not Settings.get_value(Settings.REMOVE_SPRITE_LIMIT)
#endregion
