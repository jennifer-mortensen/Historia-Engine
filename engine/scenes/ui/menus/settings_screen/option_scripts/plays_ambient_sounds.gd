extends Object
## True while the Ambient Sounds enhancement is on, so their volume matters.

#region Public Functions
static func main(object_self: Node) -> bool:
	return Settings.get_value(Settings.AMBIENT_SOUNDS)
#endregion
