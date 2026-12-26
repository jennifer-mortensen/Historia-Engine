extends Object
## True while the CRT preset is a TV with a size of its own: one too small to fill the screen.

#region Public Functions
static func main(object_self: Node) -> bool:
	return CrtPresets.tv_size(GameView.crt_preset) < 1.0
#endregion
