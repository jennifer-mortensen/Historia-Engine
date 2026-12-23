@tool
class_name ListScroll
extends RefCounted
## How far a ScrollList is scrolled, and the animation that gets it to the selection.
## The list says where the selection is; this walks the drawing there one row at a time,
## each row in two halves (like sprites moving in half tiles), so skipped options scroll
## past instead of being jumped over. In a list that wraps, going past an end slides the
## rows out of the frame and the other end of the list in.
## It only works out positions: the list reads shown_index, top_index, strip_offset and
## bar_offset and draws them. It never touches the list's nodes.

#region Signals
## The drawing moved onto, or is about to slide onto, an option the selection can stop
## on. The list plays its move sound.
signal passed_option
#endregion

#region Config Parameters
## How long the in-between frame shows, in seconds, before the list or bar settles
## on its new row.
const STEP_SECONDS: float = 0.05
## Going past an end of a list that wraps slides the rows off, then the other end on.
## This is how many steps each half takes: more is smoother, but slower.
const PAGE_SLIDE_STEPS: int = 3
## Page slide offsets are rounded to this, so every step lands on a half row.
const PAGE_SLIDE_SNAP: int = Screen.UI_UNIT
#endregion

#region Variables
## The option the selection bar is drawn on. It walks to the target one row at a time.
var shown_index: int = 0
## The option shown in the top visible row: how far the list is scrolled.
var top_index: int = 0
## How far the rows are nudged down (or up, if negative) from where they belong, in pixels.
var strip_offset: int = 0
## How far the selection bar is nudged down (or up) from its option's row, in pixels.
var bar_offset: int = 0

## Set by the list whenever its options change:
## Each option's row height, in pixels.
var heights: Array[int] = []
## How many rows show at once.
var row_count: int = 0
## The row the bar sticks to while the list scrolls.
var sticky_row: int = 0
## The height of the area the rows show in.
var area_height: int = 0
## True if the list goes round from its last option to its first.
var wraps: bool = false
## True if the drawing always jumps over an option, without stopping on it: takes the
## option's index.
var snaps_past: Callable = func(_index: int) -> bool: return false
## True if the selection can stop on an option: takes the option's index.
var can_select: Callable = func(_index: int) -> bool: return true

## The option the drawing is walking to.
var _target: int = 0
## True until the drawing has caught up with the target.
var _walking: bool = false
## True while the in-between frame (half a row along) is showing.
var _in_between: bool = false
var _time_left: float = 0.0
## Wraps the drawing still has to make: -1 is past the top, 1 is past the bottom.
var _pending_wraps: int = 0
## How far through a page slide the drawing is, in steps. 0 when there isn't one.
var _page_step: int = 0
## Which end the page slide went past: -1 is the top, 1 is the bottom.
var _page_direction: int = 0
#endregion

#region Public Functions
## Settles on an option at once, with no animation.
func jump_to(index: int) -> void:
	_stop()
	_target = index
	shown_index = index
	top_index = top_index_for(index)


## Walks the drawing to an option. wrap says which end of the list the move went past:
## -1 the top, 1 the bottom, 0 neither. Returns false if it had to jump there instead,
## because it was a whole lap behind.
func walk_to(index: int, wrap: int, interval: float) -> bool:
	_target = index
	_pending_wraps += wrap
	if absi(_pending_wraps) > 1:
		jump_to(index)
		passed_option.emit()
		return false
	if not _walking:
		_walking = true
		_next_step(interval)
	return true


## Moves the animation on. interval is how long a whole row takes, in seconds: the
## same as a held direction's repeat, so scrolling past skipped options looks just like
## holding the direction down.
func update(delta: float, interval: float) -> void:
	if not _walking:
		return
	_time_left -= delta
	while _walking and _time_left <= 0.0:
		_next_step(interval)


## True while the drawing is still on its way.
func is_walking() -> bool:
	return _walking


## True while there are still rows to pass on the way to the target.
func is_busy() -> bool:
	return (_walking and not _has_arrived()) or _page_step > 0


## True while the rows are sliding off or on at an end: they aren't where they belong.
func is_sliding_page() -> bool:
	return _page_step > 0


## How far the list is scrolled when the given option is selected.
func top_index_for(index: int) -> int:
	return clampi(index - sticky_row, 0, maxi(heights.size() - row_count, 0))


## An option's row height. An index past the start or end gets a standard row.
func height_of(index: int) -> int:
	return heights[index] if index >= 0 and index < heights.size() else MenuStyle.ROW_HEIGHT


## Where an option's row starts in the row area, at the current scroll. It's negative
## for rows above the top one.
func option_top(index: int) -> int:
	var top: int = 0
	for before in range(top_index, index):
		top += height_of(before)
	for before in range(index, top_index):
		top -= height_of(before)
	return top
#endregion

#region Private Functions
func _stop() -> void:
	_walking = false
	_in_between = false
	_time_left = 0.0
	_pending_wraps = 0
	_page_step = 0
	strip_offset = 0
	bar_offset = 0


## Shows the next step: settles on a row, sets off for the next one, or moves a page
## slide on.
func _next_step(interval: float) -> void:
	var sliding: bool = _page_step > 0
	if not sliding and not _in_between and _is_leaving_list():
		_start_page_slide()
		sliding = true
	if sliding:
		_slide_page()
		_time_left += _half_step_seconds(interval)
		return
	var seconds: float = interval
	if _in_between:
		_in_between = false
		strip_offset = 0
		bar_offset = 0
		seconds -= _half_step_seconds(interval)
	elif not _has_arrived():
		_walk_one_row()
		seconds = _half_step_seconds(interval)
	if _has_arrived() and not _in_between:
		_stop()
	else:
		_time_left += seconds


## Moves the drawing one row towards the target, starting with the in-between frame.
## Either the list scrolls or the bar moves, half a row short.
func _walk_one_row() -> void:
	var direction: int = _walk_direction()
	var old_top: int = top_index
	var old_shown: int = shown_index
	shown_index += direction
	# So the bar never shows on these.
	while snaps_past.call(shown_index) and shown_index != _target:
		shown_index += direction
	top_index = top_index_for(shown_index)
	if can_select.call(shown_index):
		passed_option.emit()
	if top_index != old_top:
		# Half the row that scrolled out of the top (going down) or into it (going up).
		var scrolled: int = old_top if direction > 0 else top_index
		strip_offset = direction * (height_of(scrolled) / 2)
		bar_offset = 0
	else:
		strip_offset = 0
		bar_offset = -(option_top(shown_index) - option_top(old_shown)) / 2
	_in_between = true


## Which way the drawing has to walk: -1 is up, 1 is down, 0 is nowhere.
func _walk_direction() -> int:
	if _pending_wraps != 0:
		return signi(_pending_wraps)
	return signi(_target - shown_index)


func _has_arrived() -> bool:
	return shown_index == _target and _pending_wraps == 0


## True if the drawing's next row is past the start or end of the list.
func _is_leaving_list() -> bool:
	if not wraps:
		return false
	var next_index: int = shown_index + _walk_direction()
	return next_index < 0 or next_index >= heights.size()


func _start_page_slide() -> void:
	_page_direction = _walk_direction()
	if can_select.call(posmod(shown_index + _page_direction, heights.size())):
		passed_option.emit()


## Shows the next step of a page slide: the rows and the bar slide out of the frame
## together, then the other end of the list slides in behind them. The list is swapped
## on the middle step, while the frame is empty.
func _slide_page() -> void:
	_page_step += 1
	var steps_from_rest: int = -_page_step
	if _page_step >= PAGE_SLIDE_STEPS:
		steps_from_rest = PAGE_SLIDE_STEPS * 2 - _page_step
	if _page_step == PAGE_SLIDE_STEPS:
		shown_index = posmod(shown_index + _page_direction, heights.size())
		top_index = top_index_for(shown_index)
		_pending_wraps -= _page_direction
	var offset: int = int(snappedf(float(area_height) * steps_from_rest / PAGE_SLIDE_STEPS, PAGE_SLIDE_SNAP))
	strip_offset = _page_direction * offset
	bar_offset = _page_direction * offset
	if _page_step == PAGE_SLIDE_STEPS * 2 - 1:
		# The last step before the rows settle is an ordinary in-between frame.
		_page_step = 0
		_in_between = true


## How long the in-between frame shows, in seconds.
func _half_step_seconds(interval: float) -> float:
	return minf(STEP_SECONDS, interval / 2.0)
#endregion
