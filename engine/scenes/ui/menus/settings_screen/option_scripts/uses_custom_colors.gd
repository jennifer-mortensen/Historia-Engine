extends Object
## True while the player picks their own menu colors.

#region Public Functions
static func main(object_self: Node) -> bool:
	return Settings.get_value(Settings.USE_CUSTOM_COLORS)
#endregion
