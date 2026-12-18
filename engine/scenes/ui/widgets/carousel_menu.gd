@tool
class_name CarouselMenu
extends Control
## A vertical scrolling menu, a few rows at a time, inside a frame. The selection
## bar sticks to one row (the middle, by default) while the list scrolls through it;
## at the top and bottom of the list, the bar moves instead, so the first and last
## options are never shown together. Going past either end slides the rows out of the
## frame, then the other end of the list in.
## It's a menu for MenuStack: controller and keyboard input arrive through
## menu_navigate and menu_confirm while it has focus. The mouse can scroll and click.
## A small ▲ ▼ pair sits just outside the frame, centred on its right side.
## Its options are its MenuOption children, in order.
## It sizes itself to fit its longest option and its rows, growing around its anchors.

#region Signals
## The selection moved to another option.
signal selection_changed(index: int)
#endregion

#region Config Parameters
## The height of one option row, in pixels.
const ROW_HEIGHT: int = Screen.UI_UNIT * 2
## The empty space between the longest option and each side of the menu.
const SIDE_PADDING: int = Screen.UI_UNIT
## The space between the frame's edge and everything inside it.
const FRAME_PADDING: int = Screen.UI_HALF_UNIT
## The gap between the frame's right edge and the arrows.
const ARROW_GAP: int = Screen.UI_HALF_UNIT
## How many pixel rows tall an arrow is. Its widest line is twice this, minus one.
const ARROW_HEIGHT: int = 4
## The gap between the ▲ and the ▼, in pixels.
const ARROW_SPACING: int = 4
## How long the in-between frame shows, in seconds, before the list or bar settles
## on its new row (like sprites moving in half tiles). Also how long each step of a
## page slide shows.
const SCROLL_STEP_SECONDS: float = 0.05
## Going past an end of the list slides the rows off, then the other end on. This is
## how many steps each half takes: more is smoother, but slower.
const PAGE_SLIDE_STEPS: int = 3
#endregion

#region Constants
const VARIATION_OPTION: StringName = &"MenuOptionLabel"
const VARIATION_OPTION_SELECTED: StringName = &"MenuOptionLabelSelected"
const VARIATION_OPTION_DISABLED: StringName = &"MenuOptionLabelDisabled"
const VARIATION_BOX: StringName = &"CarouselBox"
const VARIATION_FRAME: StringName = &"CarouselFrame"
const SOUND_BUS: StringName = &"UI Sounds"
#endregion

#region Exports
## How many rows are shown at once.
@export_range(1, 8) var visible_rows: int = 4:
	set(value):
		visible_rows = value
		if is_node_ready():
			_build()
## The row (counted from 0 at the top) the selection bar sticks to while the list
## scrolls. Near the start and end of the list, the bar leaves it.
@export_range(0, 7) var box_row: int = 1:
	set(value):
		box_row = value
		if is_node_ready():
			_build()
## Played each time the selection moves. Leave empty for silence.
@export var move_sound: AudioStream = preload("res://assets/audio/sfx/ui/move_soft.wav"):
	set(value):
		move_sound = value
		if _move_player != null:
			_move_player.stream = value
#endregion

#region Variables
## The selected option.
var current_index: int = 0

## The MenuOption children, in order.
var _options: Array[MenuOption] = []
var _rows: Array[Label] = []
var _box: Panel
var _frame: Panel
## Clips the bar and options to the row area, so rows scrolling in or out are hidden.
var _clip: Control
## Holds the option labels; nudged half a row for the in-between frame.
var _strip: Control
## Drawn on top of everything else, so the arrows show over the selection bar.
var _arrows: Control
var _move_player: AudioStreamPlayer
## The option the bar is drawn on. It walks to current_index one row at a time, so
## disabled options scroll past instead of being jumped over.
var _shown_index: int = 0
## True until the drawing has caught up with the selection.
var _walking: bool = false
## True while the in-between frame (half a row along) is showing.
var _in_between: bool = false
## Wraps the drawing still has to make: -1 is past the top, 1 is past the bottom.
var _pending_wraps: int = 0
## How far through a page slide the drawing is, in steps. 0 when there isn't one.
var _page_step: int = 0
## Which end the page slide went past: -1 is the top, 1 is the bottom.
var _page_direction: int = 0
## The option shown in the top visible row: how far the list is scrolled.
var _top_index: int = 0
var _scroll_time_left: float = 0.0
#endregion

#region Engine Callbacks
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	child_order_changed.connect(_on_child_order_changed, CONNECT_DEFERRED)
	_build()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_update_scroll(delta)


func _gui_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not MenuStack.has_focus(self) or _options.is_empty():
		return
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button == null or not mouse_button.pressed:
		return
	match mouse_button.button_index:
		MOUSE_BUTTON_WHEEL_DOWN:
			_step(1)
		MOUSE_BUTTON_WHEEL_UP:
			_step(-1)
		MOUSE_BUTTON_LEFT:
			_click_row(_row_at(mouse_button.position.y))
		_:
			return
	accept_event()
#endregion

#region Public Functions
## Called by MenuStack while this menu has focus.
func menu_navigate(direction: Vector2i) -> void:
	if direction.y != 0 and not _options.is_empty():
		_step(direction.y)


## Called by MenuStack: true while there are still rows to scroll past on the way to
## the selection. A held direction waits, then carries on at its normal pace.
func menu_is_busy() -> bool:
	return _walking and (_page_step > 0 or not _has_arrived())


## Called by MenuStack while this menu has focus.
func menu_confirm() -> void:
	choose()


## Confirms the selected option, if it's enabled.
func choose() -> void:
	if _is_enabled(current_index):
		_options[current_index].choose()
#endregion

#region Private Functions
## Creates the frame, the box and the row labels. Runs again if the options change.
func _build() -> void:
	_options = _collect_options()
	for option in _options:
		if not option.changed.is_connected(_on_option_changed):
			option.changed.connect(_on_option_changed)

	# The frame, box and rows are internal children: hidden from the Scene dock, never saved.
	var own_children: Array[Node] = get_children()
	for child in get_children(true):
		if not own_children.has(child):
			remove_child(child)
			child.queue_free()
	_rows.clear()
	current_index = _first_enabled()
	_shown_index = current_index
	_top_index = _top_index_for(_shown_index)
	_stop_walking()

	# Children are drawn in order: frame, then the clipped box with the text on top.
	_frame = Panel.new()
	_frame.theme_type_variation = VARIATION_FRAME
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_frame, false, Node.INTERNAL_MODE_FRONT)
	_frame.visible = not _options.is_empty()

	_clip = Control.new()
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.anchor_right = 1.0
	_clip.offset_left = FRAME_PADDING
	_clip.offset_right = -FRAME_PADDING
	_clip.offset_top = FRAME_PADDING
	_clip.offset_bottom = FRAME_PADDING + _row_count() * ROW_HEIGHT
	add_child(_clip, false, Node.INTERNAL_MODE_FRONT)
	_box = Panel.new()
	_box.theme_type_variation = VARIATION_BOX
	_clip.add_child(_box)
	_box.visible = not _options.is_empty()
	_strip = Control.new()
	_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strip.set_anchors_preset(Control.PRESET_FULL_RECT)
	_clip.add_child(_strip)

	# One extra row above and below the visible ones, hidden by the clip, so the
	# in-between frame has an option to show at the edge it opens up.
	var label_rows: Array = range(-1, _row_count() + 1) if not _options.is_empty() else []
	for row: int in label_rows:
		var label: Label = Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.anchor_right = 1.0
		label.offset_top = row * ROW_HEIGHT
		label.offset_bottom = (row + 1) * ROW_HEIGHT
		_strip.add_child(label)
		_rows.append(label)

	_arrows = Control.new()
	_arrows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrows.set_anchors_preset(Control.PRESET_FULL_RECT)
	_arrows.draw.connect(_draw_arrows)
	add_child(_arrows, false, Node.INTERNAL_MODE_FRONT)

	_move_player = AudioStreamPlayer.new()
	_move_player.stream = move_sound
	_move_player.bus = SOUND_BUS
	add_child(_move_player, false, Node.INTERNAL_MODE_FRONT)
	_refresh()
	_fit_to_options()


## Sets the smallest size that fits the longest option and every row, rounded up
## to whole UI units. The anchors decide which way the menu grows.
func _fit_to_options() -> void:
	var height: int = FRAME_PADDING * 2 + _row_count() * ROW_HEIGHT
	var widest: float = 0.0
	if not _rows.is_empty():
		var font: Font = _rows[0].get_theme_font(&"font")
		var font_size: int = _rows[0].get_theme_font_size(&"font_size")
		for option in _options:
			widest = maxf(widest, font.get_string_size(option.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	var width: int = ceili((widest + SIDE_PADDING * 2 + FRAME_PADDING * 2) / Screen.UI_UNIT) * Screen.UI_UNIT
	custom_minimum_size = Vector2(width, height)


## Stretches a control across the row area, at the given row.
func _place_in_row(control: Control, row: int) -> void:
	var top: int = row * ROW_HEIGHT
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.anchor_left = 0.0
	control.anchor_right = 1.0
	control.offset_left = 0.0
	control.offset_right = 0.0
	control.offset_top = top
	control.offset_bottom = top + ROW_HEIGHT


## Moves the selection to the next enabled option up (-1) or down (1), wrapping from
## the last option to the first and back. Starts looking after from_index.
func _step(direction: int, from_index: int = current_index) -> void:
	var index: int = from_index
	for _attempt in _options.size():
		index = posmod(index + direction, _options.size())
		if _is_enabled(index):
			var wrapped: bool = signi(index - current_index) != direction
			_select(index, direction if wrapped else 0)
			return


## A clicked row: the selected option is chosen, any other is selected. A disabled one
## scrolls past to the next option that can be chosen, as if using the d-pad.
func _click_row(row: int) -> void:
	if row < 0:
		return
	var index: int = _option_in_row(row)
	if index == current_index:
		choose()
	elif _is_enabled(index):
		_select(index)
	else:
		_step(signi(index - current_index), index)


## The row under a point (in this menu's own coordinates), or -1 if none. There are
## none during a page slide, because the rows aren't where they belong.
func _row_at(local_y: float) -> int:
	if _page_step > 0:
		return -1
	var row: int = floori((local_y - FRAME_PADDING) / ROW_HEIGHT)
	if row < 0 or row >= _row_count():
		return -1
	return row


## Selects an option at once, then lets the drawing walk there row by row. wrap says
## which end of the list the move went past: -1 the top, 1 the bottom, 0 neither.
func _select(index: int, wrap: int = 0) -> void:
	if index == current_index:
		return
	current_index = index
	_pending_wraps += wrap
	if absi(_pending_wraps) > 1:
		_jump_to_selection()  # A whole lap behind: give up and catch up.
		_play_move_sound()
	elif not _walking:
		_walking = true
		_next_step()
	selection_changed.emit(current_index)


## Writes each row's text and style, and puts the bar on the selected row.
func _refresh() -> void:
	for i in _rows.size():
		var row: int = i - 1  # The labels start one row above the visible ones.
		var index: int = _option_in_row(row)
		if index < 0:
			# Past the start or end of the list: nothing to show.
			_rows[i].text = ""
			_rows[i].theme_type_variation = VARIATION_OPTION
			continue
		_rows[i].text = _options[index].text
		if not _is_enabled(index):
			_rows[i].theme_type_variation = VARIATION_OPTION_DISABLED
		elif index == _shown_index:
			_rows[i].theme_type_variation = VARIATION_OPTION_SELECTED
		else:
			_rows[i].theme_type_variation = VARIATION_OPTION
	if _box != null and not _options.is_empty():
		_place_in_row(_box, _bar_row())
	if _arrows != null:
		_arrows.queue_redraw()


## Which option a row shows, or -1 if the row is past the start or end of the list.
func _option_in_row(row: int) -> int:
	var index: int = _top_index + row
	if index < 0 or index >= _options.size():
		return -1
	return index


## The visible row the selection bar is on.
func _bar_row() -> int:
	return _shown_index - _top_index


## The row the bar sticks to while the list scrolls, kept inside the visible rows.
func _sticky_row() -> int:
	return clampi(box_row, 0, maxi(_row_count() - 1, 0))


## Rows actually shown: never more than there are options.
func _row_count() -> int:
	return mini(visible_rows, _options.size())


func _is_enabled(index: int) -> bool:
	return index >= 0 and index < _options.size() and not _options[index].disabled


## The MenuOption children, in order.
func _collect_options() -> Array[MenuOption]:
	var found: Array[MenuOption] = []
	for child in get_children():
		var option: MenuOption = child as MenuOption
		if option != null:
			found.append(option)
	return found


## The first option that can be chosen, or 0 if none can.
func _first_enabled() -> int:
	for index in _options.size():
		if _is_enabled(index):
			return index
	return 0


## How far the list is scrolled when the given option is selected.
func _top_index_for(index: int) -> int:
	return clampi(index - _sticky_row(), 0, maxi(_options.size() - _row_count(), 0))


## Draws a ▲ above a ▼ as a pair, centred on the frame's right side,
## just outside it. Always shown. (Drawing past a control's edge is allowed.)
func _draw_arrows() -> void:
	if _options.is_empty():
		return
	var color: Color = get_theme_color(&"font_color", VARIATION_OPTION)
	var center_x: int = int(size.x) + ARROW_GAP + ARROW_HEIGHT - 1
	# Centre the pair (both arrows plus the gap) on the rows, whatever row the bar is on.
	var pair_height: int = ARROW_HEIGHT * 2 + ARROW_SPACING
	var up_top: int = FRAME_PADDING + int((_row_count() * ROW_HEIGHT - pair_height) / 2.0)
	var down_top: int = up_top + ARROW_HEIGHT + ARROW_SPACING
	for line in ARROW_HEIGHT:
		# The up arrow widens going down; the down arrow narrows.
		var up_half: int = line
		var down_half: int = ARROW_HEIGHT - 1 - line
		_arrows.draw_rect(Rect2(center_x - up_half, up_top + line, up_half * 2 + 1, 1), color)
		_arrows.draw_rect(Rect2(center_x - down_half, down_top + line, down_half * 2 + 1, 1), color)


## Draws the menu settled on the selected option, with no scrolling.
func _jump_to_selection() -> void:
	_stop_walking()
	_shown_index = current_index
	_top_index = _top_index_for(_shown_index)
	_strip.position.y = 0
	_refresh()


func _stop_walking() -> void:
	_walking = false
	_in_between = false
	_pending_wraps = 0
	_page_step = 0
	_scroll_time_left = 0.0


## Shows each half-row step as the one before it runs out of time.
func _update_scroll(delta: float) -> void:
	if not _walking:
		return
	_scroll_time_left -= delta
	while _walking and _scroll_time_left <= 0.0:
		_next_step()


## Shows the next step: settles on a row, or sets off for the next one. A whole row
## takes as long as a held direction takes to repeat, so scrolling past disabled
## options looks just like holding the direction down.
func _next_step() -> void:
	var half_step: float = minf(SCROLL_STEP_SECONDS, Settings.repeat_interval / 2.0)
	var seconds: float = Settings.repeat_interval
	if _in_between:
		_in_between = false
		_strip.position.y = 0
		_place_in_row(_box, _bar_row())
		seconds -= half_step
	elif _page_step > 0:
		_slide_page()
		seconds = half_step
	elif not _has_arrived():
		_walk_one_row()
		if _in_between or _page_step > 0:
			seconds = half_step
	if _has_arrived() and not _in_between and _page_step == 0:
		_stop_walking()
	else:
		_scroll_time_left += seconds


## Moves the drawing one row towards the selected option, starting with the
## in-between frame. Either the list scrolls or the bar moves, half a row short.
## Going past the end of the list starts a page slide instead.
## Each row moves as if the player had pressed the direction again, but disabled
## options pass silently.
func _walk_one_row() -> void:
	var direction: int = signi(_pending_wraps)
	if direction == 0:
		direction = signi(current_index - _shown_index)
	var next_index: int = _shown_index + direction
	if next_index < 0 or next_index >= _options.size():
		_page_direction = direction
		if _is_enabled(posmod(next_index, _options.size())):
			_play_move_sound()
		_slide_page()
		return
	var old_top: int = _top_index
	_shown_index = next_index
	_top_index = _top_index_for(_shown_index)
	_refresh()
	if _is_enabled(_shown_index):
		_play_move_sound()
	if _top_index != old_top:
		_strip.position.y = direction * Screen.UI_UNIT  # Half of ROW_HEIGHT.
	else:
		_box.position.y -= direction * Screen.UI_UNIT  # Half of ROW_HEIGHT.
	_in_between = true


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
	var page_height: float = _row_count() * ROW_HEIGHT
	var offset: float = snappedf(page_height * steps_from_rest / PAGE_SLIDE_STEPS, Screen.UI_UNIT)
	_strip.position.y = _page_direction * offset
	_place_in_row(_box, _bar_row())
	_box.position.y += _page_direction * offset
	if _page_step == PAGE_SLIDE_STEPS * 2 - 1:
		# The last step before the rows settle is an ordinary in-between frame.
		_page_step = 0
		_in_between = true


## True once the drawing is on the selected option.
func _has_arrived() -> bool:
	return _shown_index == current_index and _pending_wraps == 0


func _play_move_sound() -> void:
	if move_sound != null:
		_move_player.play()
#endregion

#region Signal Handlers
## Options were added, removed or reordered. The menu's own parts (frame, rows)
## also trigger this, so it only rebuilds if the options really changed.
func _on_child_order_changed() -> void:
	if _collect_options() != _options:
		_build()


## An option's text or disabled state changed. In the editor, this always goes back
## to the first option that can be chosen, so the preview shows how the menu opens.
func _on_option_changed() -> void:
	if Engine.is_editor_hint() or not _is_enabled(current_index):
		current_index = _first_enabled()
		_jump_to_selection()
		selection_changed.emit(current_index)
	_refresh()
	_fit_to_options()
#endregion
