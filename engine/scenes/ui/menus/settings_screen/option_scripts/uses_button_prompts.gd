extends Object
## True while the game shows buttons, so which kind to show matters.

#region Public Functions
static func main(object_self: Node) -> bool:
	return Settings.get_value(Settings.BUTTON_PROMPTS)
#endregion
