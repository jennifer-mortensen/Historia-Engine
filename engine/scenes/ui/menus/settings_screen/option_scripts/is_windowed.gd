extends Object
## True while the game is set to play in a window.

#region Public Functions
static func main(object_self: Node) -> bool:
	return Settings.get_value(Settings.WINDOW_MODE) == Settings.WindowMode.WINDOWED
#endregion
