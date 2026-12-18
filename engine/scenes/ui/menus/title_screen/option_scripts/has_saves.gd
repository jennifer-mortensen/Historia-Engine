extends Object
## True if there's at least one saved adventure.

#region Public Functions
static func main(object_self: Node) -> bool:
	return SaveSystem.has_saves()
#endregion
