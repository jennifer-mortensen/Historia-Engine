extends Object
## True while the menu colors come from a preset.

#region Public Functions
static func main(object_self: Node) -> bool:
	return not Settings.get_value(Settings.USE_CUSTOM_COLORS)
#endregion
