@tool
class_name CarouselMenu
extends ScrollList
## A ScrollList that wraps: going past either end slides the rows out of the frame,
## then the other end of the list in. The first and last options are never shown
## together.

#region Config Parameters
## Going past an end of the list slides the rows off, then the other end on. This is
## how many steps each half takes: more is smoother, but slower.
const PAGE_SLIDE_STEPS: int = 3
#endregion

#region Variables
## Wraps the drawing still has to make: -1 is past the top, 1 is past the bottom.
var _pending_wraps: int = 0
## How far through a page slide the drawing is, in steps. 0 when there isn't one.
var _page_step: int = 0
## Which end the page slide went past: -1 is the top, 1 is the bottom.
var _page_direction: int = 0
#endregion

#region Public Functions
func menu_is_busy() -> bool:
	return super() or _page_step > 0
#endregion

#region Private Functions
func _skips_by_default() -> bool:
	return true


## Moves the selection to the next selectable option up (-1) or down (1), wrapping from
## the last option to the first and back. Starts looking after from_index.
func _step(direction: int, from_index: int = current_index) -> void:
	var index: int = from_index
	for _attempt in _options.size():
		index = posmod(index + direction, _options.size())
		if _can_select(index):
			var wrapped: bool = signi(index - current_index) != direction
			_select(index, direction if wrapped else 0)
			return


## wrap says which end of the list the move went past: -1 the top, 1 the bottom,
## 0 neither.
func _select(index: int, wrap: int = 0) -> void:
	if index == current_index:
		return
	_pending_wraps += wrap
	if absi(_pending_wraps) > 1:
		# A whole lap behind: give up and catch up.
		current_index = index
		_hovered_index = -1
		_jump_to_selection()
		_play_move_sound()
		selection_changed.emit(current_index)
		highlight_changed.emit()
		return
	super(index)


## There are no rows to click during a page slide, because they aren't where they
## belong.
func _row_at(local_y: float) -> int:
	return -1 if _page_step > 0 else super(local_y)


func _stop_walking() -> void:
	super()
	_pending_wraps = 0
	_page_step = 0


## Shows the next step of a page slide, if there is one or it's time to start one.
## Otherwise walks as usual.
func _next_step() -> void:
	if _page_step == 0:
		if _in_between or not _is_leaving_list():
			super()
			return
		_start_page_slide()
	_slide_page()
	_scroll_time_left += _half_step_seconds()


func _walk_direction() -> int:
	return signi(_pending_wraps) if _pending_wraps != 0 else super()


func _has_arrived() -> bool:
	return super() and _pending_wraps == 0


## True if the drawing's next row is past the start or end of the list.
func _is_leaving_list() -> bool:
	var next_index: int = _shown_index + _walk_direction()
	return next_index < 0 or next_index >= _options.size()


func _start_page_slide() -> void:
	_page_direction = _walk_direction()
	if _can_select(posmod(_shown_index + _page_direction, _options.size())):
		_play_move_sound()


## Shows the next step of a page slide: the rows and the bar slide out of the frame
## together, then the other end of the list slides in behind them. The list is swapped
## on the middle step, while the frame is empty.
func _slide_page() -> void:
	_page_step += 1
	var steps_from_rest: int = -_page_step
	if _page_step >= PAGE_SLIDE_STEPS:
		steps_from_rest = PAGE_SLIDE_STEPS * 2 - _page_step
	if _page_step == PAGE_SLIDE_STEPS:
		_shown_index = posmod(_shown_index + _page_direction, _options.size())
		_top_index = _top_index_for(_shown_index)
		_pending_wraps -= _page_direction
		_refresh()
	# Whole UI units, so every step lands on a half row.
	var page_height: float = _row_count() * row_height
	var offset: float = snappedf(page_height * steps_from_rest / PAGE_SLIDE_STEPS, Screen.UI_UNIT)
	_strip.position.y = _page_direction * offset
	_place_in_row(_box, _bar_row())
	_box.position.y += _page_direction * offset
	if _page_step == PAGE_SLIDE_STEPS * 2 - 1:
		# The last step before the rows settle is an ordinary in-between frame.
		_page_step = 0
		_in_between = true
#endregion
