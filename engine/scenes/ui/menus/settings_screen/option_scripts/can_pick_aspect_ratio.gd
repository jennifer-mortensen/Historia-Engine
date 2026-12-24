extends Object
## True unless the CRT preset is a whole TV, which has a shape of its own.

#region Public Functions
static func main(object_self: Node) -> bool:
	return not Settings.is_tv_set()
#endregion
