extends Object
## True while the palette is Custom, so the player picks their own menu colors.

#region Public Functions
static func main(object_self: Node) -> bool:
	return MenuPalette.is_custom()
#endregion
