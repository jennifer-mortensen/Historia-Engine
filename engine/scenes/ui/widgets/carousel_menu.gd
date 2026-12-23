@tool
class_name CarouselMenu
extends ScrollList
## A ScrollList that wraps: going past either end slides the rows out of the frame,
## then the other end of the list in (see ListScroll). The first and last options are
## never shown together. It passes over disabled options by default.

#region Hooks
func _wraps() -> bool:
	return true


func _skips_by_default() -> bool:
	return true
#endregion
