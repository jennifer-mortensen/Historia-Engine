@tool
class_name ScrollList
extends Control
## A vertical scrolling menu, a few rows at a time, inside a frame. The selection
## bar sticks to one row while the list scrolls through it; at the top and bottom of
## the list, the bar moves instead. It stops at both ends: CarouselMenu wraps.
## It's a menu for MenuStack: controller and keyboard input arrive through
## menu_navigate and menu_confirm while it has focus. The mouse can scroll and click.
## A ▲ and ▼ show beside the frame or on it (see arrow_placement).
## Its options are its MenuOption children, in order.
## It sizes itself to fit its longest option and its rows, growing around its anchors.
## To draw options differently, extend it and override the functions in Row Hooks.

#region Signals
## The selection moved to another option.
signal selection_changed(index: int)
## The option to explain changed: see highlighted_option. HelpBox uses this.
signal highlight_changed
## The player clicked or scrolled the menu. Sent before it reacts.
signal mouse_used
#endregion

#region Config Parameters
## The empty space between the longest option and each side of the menu.
const SIDE_PADDING: int = Screen.UI_UNIT
## The gap between the frame's right edge and the arrows.
const ARROW_GAP: int = Screen.UI_HALF_UNIT
## How many pixel rows tall an arrow is. Its widest line is twice this, minus one.
const ARROW_HEIGHT: int = 4
## The gap between the ▲ and the ▼, in pixels.
const ARROW_SPACING: int = 4
## The gap between the selection arrow and the option's text, in pixels.
const SELECTION_ARROW_GAP: int = 2
## How long the selection arrow stays on, then off, in seconds, as it blinks.
const ARROW_BLINK_SECONDS: float = 0.4
## How long the in-between frame shows, in seconds, before the list or bar settles
## on its new row (like sprites moving in half tiles).
const SCROLL_STEP_SECONDS: float = 0.05
#endregion

#region Enums
## DEFAULT leaves it to the kind of menu: see _skips_by_default.
enum SkipUnselectable { DEFAULT, ON, OFF }
## BESIDE is a pair outside the frame's right side, always shown. ON_FRAME is one on
## the frame's top edge and one on its bottom edge, each shown only while there's more
## to see that way.
enum ArrowPlacement { BESIDE, ON_FRAME, NONE }
## HIGHLIGHT is a bar behind the selected option. ARROW is a ▶ to the left of it, for
## menus with left-aligned text.
enum SelectionStyle { HIGHLIGHT, ARROW }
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
## Whether the selection passes over disabled options. If it doesn't, they can be
## highlighted (to read their help text, for example), but still not chosen.
@export var skip_unselectable_options: SkipUnselectable = SkipUnselectable.DEFAULT:
	set(value):
		skip_unselectable_options = value
		if is_node_ready():
			_build()
## The space between the frame's edge and everything inside it, in pixels.
@export_range(4, 16, 4) var frame_padding: int = Screen.UI_HALF_UNIT:
	set(value):
		frame_padding = value
		if is_node_ready():
			_build()
## How the selected option is marked.
@export var selection_style: SelectionStyle = SelectionStyle.HIGHLIGHT:
	set(value):
		selection_style = value
		if is_node_ready():
			_build()
@export var arrow_placement: ArrowPlacement = ArrowPlacement.BESIDE:
	set(value):
		arrow_placement = value
		if _arrows != null:
			_arrows.queue_redraw()
## Played each time the selection moves. Leave empty for silence.
@export var move_sound: AudioStream = UiSounds.MOVE:
	set(value):
		move_sound = value
		if _move_player != null:
			_move_player.stream = value
#endregion

#region Variables
## The selected option.
var current_index: int = 0
## False hides the selection bar, for a screen where something else is selected.
var active: bool = true:
	set(value):
		if active == value:
			return
		active = value
		_hovered_index = -1
		_refresh()
		highlight_changed.emit()
## The menu on MenuStack that this list is part of. Null means the list itself is on it.
var host: Node = null

## The MenuOption children, in order.
var _options: Array[MenuOption] = []
var _rows: Array[Control] = []
## How tall each option's row is, in pixels, in the same order as _options.
var _heights: Array[int] = []
## The height of the area the rows show in: the most that visible_rows rows in a row
## ever come to, so the frame never changes size as the list scrolls.
var _area_height: int = 0
var _box: Panel
var _frame: Panel
## Clips the bar and options to the row area, so rows scrolling in or out are hidden.
var _clip: Control
## Holds the option rows; nudged half a row for the in-between frame.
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
## The option shown in the top visible row: how far the list is scrolled.
var _top_index: int = 0
var _scroll_time_left: float = 0.0
## How far the selection arrow is through one blink (on, then off), in seconds.
var _blink_time: float = 0.0
## The option the mouse is over, or -1.
var _hovered_index: int = -1
#endregion

#region Engine Callbacks
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	child_order_changed.connect(_on_child_order_changed, CONNECT_DEFERRED)
	mouse_exited.connect(_hover.bind(-1))
	_build()
	if not Engine.is_editor_hint():
		MenuStack.focus_changed.connect(_on_focus_changed)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_update_scroll(delta)
	_update_arrow_blink(delta)

func _gui_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not _has_focus() or _options.is_empty():
		return
	if event is InputEventMouseMotion:
		_hover(_option_at(event.position))
		return
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button == null or not mouse_button.pressed:
		return
	match mouse_button.button_index:
		MOUSE_BUTTON_WHEEL_DOWN:
			mouse_used.emit()
			_step(1)
		MOUSE_BUTTON_WHEEL_UP:
			mouse_used.emit()
			_step(-1)
		MOUSE_BUTTON_LEFT:
			mouse_used.emit()
			_click(mouse_button.position)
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
	return _walking and not _has_arrived()


## Called by MenuStack while this menu has focus.
func menu_confirm() -> void:
	choose()


## Confirms the selected option, if it's enabled.
func choose() -> void:
	if _is_enabled(current_index):
		_options[current_index].choose()


## Selects an option without scrolling to it or playing a sound.
func select_at_once(index: int) -> void:
	if not _can_select(index):
		return
	current_index = index
	_hovered_index = -1
	_jump_to_selection()
	selection_changed.emit(current_index)
	highlight_changed.emit()


## Draws the menu again from its current options, starting from the first.
func rebuild() -> void:
	_hovered_index = -1
	_build()
	highlight_changed.emit()


## The most height, in pixels, that any run of count options in a row come to.
static func tallest_run(heights: Array[int], count: int) -> int:
	count = clampi(count, 0, heights.size())
	var tallest: int = 0
	for start in heights.size() - count + 1:
		var total: int = 0
		for index in range(start, start + count):
			total += heights[index]
		tallest = maxi(tallest, total)
	return tallest


## The selected option, or null if the menu is empty.
func selected_option() -> MenuOption:
	return null if _options.is_empty() else _options[current_index]


## The option to explain: the one under the mouse, or else the selected one. Null if
## there's neither.
func highlighted_option() -> MenuOption:
	if _hovered_index >= 0 and _hovered_index < _options.size():
		return _options[_hovered_index]
	return selected_option() if active else null


## True if there's nothing above the selection to move to.
func is_at_start() -> bool:
	return current_index <= _first_selectable()
#endregion

#region Row Hooks
## Makes one empty row. A menu makes a few, and reuses them as it scrolls.
func _make_row() -> Control:
	var label: Label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


## Shows an option in a row, or nothing if option is null.
func _show_option(row: Control, option: MenuOption, selected: bool) -> void:
	var label: Label = row as Label
	label.text = "" if option == null else option.text
	label.theme_type_variation = MenuStyle.text_variation(option != null and option.disabled, selected)


## How tall an option's row is, in pixels. It has to be even, because rows move in
## halves. Options can differ: a long one wrapped over several lines needs a taller row.
func _option_height(_option: MenuOption) -> int:
	return MenuStyle.ROW_HEIGHT


## How wide a row has to be to fit an option, in pixels.
func _option_width(option: MenuOption) -> int:
	return MenuStyle.text_width(self, option.text) + SIDE_PADDING * 2
#endregion

#region Private Functions
## Creates the frame, the box and the row labels. Runs again if the options change.
func _build() -> void:
	_options = _collect_options()
	for option in _options:
		if not option.changed.is_connected(_on_option_changed):
			option.changed.connect(_on_option_changed)
	_measure()

	# The frame, box and rows are internal children: hidden from the Scene dock, never saved.
	var own_children: Array[Node] = get_children()
	for child in get_children(true):
		if not own_children.has(child):
			remove_child(child)
			child.queue_free()
	_rows.clear()
	current_index = _first_selectable()
	_shown_index = current_index
	_top_index = _top_index_for(_shown_index)
	_stop_walking()

	# Children are drawn in order: frame, then the clipped box with the text on top.
	_frame = Panel.new()
	_frame.theme_type_variation = MenuStyle.VARIATION_FRAME
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_frame, false, Node.INTERNAL_MODE_FRONT)
	_frame.visible = not _options.is_empty()

	_clip = Control.new()
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.anchor_right = 1.0
	_clip.offset_left = frame_padding
	_clip.offset_right = -frame_padding
	_clip.offset_top = frame_padding
	_clip.offset_bottom = frame_padding + _area_height
	add_child(_clip, false, Node.INTERNAL_MODE_FRONT)
	_box = Panel.new()
	if selection_style == SelectionStyle.ARROW:
		# An empty style hides the bar, leaving only the arrow drawn on it.
		_box.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
		_box.draw.connect(_draw_selection_arrow)
		_box.theme_changed.connect(_box.queue_redraw)
	else:
		_box.theme_type_variation = MenuStyle.VARIATION_BAR
	_clip.add_child(_box)
	_strip = Control.new()
	_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strip.set_anchors_preset(Control.PRESET_FULL_RECT)
	_clip.add_child(_strip)

	# One extra row above and below the visible ones, hidden by the clip, so the
	# in-between frame has an option to show at the edge it opens up.
	var label_rows: Array = range(-1, _row_count() + 1) if not _options.is_empty() else []
	for row: int in label_rows:
		var row_control: Control = _make_row()
		_strip.add_child(row_control)
		_rows.append(row_control)

	_arrows = Control.new()
	_arrows.theme_changed.connect(_arrows.queue_redraw)
	_arrows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrows.set_anchors_preset(Control.PRESET_FULL_RECT)
	_arrows.draw.connect(_draw_arrows)
	add_child(_arrows, false, Node.INTERNAL_MODE_FRONT)

	_move_player = AudioStreamPlayer.new()
	_move_player.stream = move_sound
	_move_player.bus = UiSounds.BUS
	add_child(_move_player, false, Node.INTERNAL_MODE_FRONT)
	_refresh()
	_fit_to_options()


## Works out how tall each option's row is, and how tall the area they show in is.
func _measure() -> void:
	_heights.clear()
	for option in _options:
		_heights.append(_option_height(option))
	_area_height = tallest_run(_heights, _row_count())


## Sets the smallest size that fits the longest option and every row, rounded up
## to whole UI units. The anchors decide which way the menu grows.
func _fit_to_options() -> void:
	var height: int = frame_padding * 2 + _area_height
	if _clip != null:
		_clip.offset_bottom = frame_padding + _area_height
	var widest: int = 0
	for option in _options:
		widest = maxi(widest, _option_width(option))
	var width: int = ceili(float(widest + frame_padding * 2) / Screen.UI_UNIT) * Screen.UI_UNIT
	custom_minimum_size = Vector2(width, height)


## Stretches a control across the row area, from top down to the given height.
func _place_at(control: Control, top: int, height: int) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.anchor_left = 0.0
	control.anchor_right = 1.0
	control.offset_left = 0.0
	control.offset_right = 0.0
	control.offset_top = top
	control.offset_bottom = top + height


## Puts the selection bar on the option it's drawn on.
func _place_bar() -> void:
	_place_at(_box, _option_top(_shown_index), _height_of(_shown_index))


## An option's row height. An index past the start or end of the list gets a standard row.
func _height_of(index: int) -> int:
	return _heights[index] if index >= 0 and index < _heights.size() else MenuStyle.ROW_HEIGHT


## Where an option's row starts, in the row area, while the list is scrolled to
## _top_index. It's negative for rows above the top one.
func _option_top(index: int) -> int:
	var top: int = 0
	for before in range(_top_index, index):
		top += _height_of(before)
	for before in range(index, _top_index):
		top -= _height_of(before)
	return top


## Moves the selection to the next selectable option up (-1) or down (1). Stays put if
## there isn't one. Starts looking after from_index.
func _step(direction: int, from_index: int = current_index) -> void:
	var index: int = from_index + direction
	while index >= 0 and index < _options.size():
		if _can_select(index):
			_select(index)
			return
		index += direction


## True while this menu gets the player's input, by itself or through its host.
func _has_focus() -> bool:
	return MenuStack.has_focus(self if host == null else host)


## Reacts to a click at a point, in this menu's own coordinates.
func _click(point: Vector2) -> void:
	_click_row(_row_at(point.y))


## The option under a point, or -1 if none.
func _option_at(point: Vector2) -> int:
	var row: int = _row_at(point.y)
	return -1 if row < 0 else _option_in_row(row)


func _hover(index: int) -> void:
	if _is_heading(index):
		index = -1
	if index == _hovered_index:
		return
	_hovered_index = index
	highlight_changed.emit()


## A clicked row: the selected option is chosen, any other is selected. One that
## can't be selected scrolls past to the next that can, as if using the d-pad.
func _click_row(row: int) -> void:
	if row < 0:
		return
	var index: int = _option_in_row(row)
	if index == current_index:
		choose()
	elif _can_select(index):
		_select(index)
	else:
		_step(signi(index - current_index), index)


## The row under a point (in this menu's own coordinates), or -1 if none.
func _row_at(local_y: float) -> int:
	var remaining: float = local_y - frame_padding
	if remaining < 0.0:
		return -1
	for row in _row_count():
		remaining -= _height_of(_top_index + row)
		if remaining < 0.0:
			return row
	return -1


## Selects an option at once, then lets the drawing walk there row by row.
func _select(index: int) -> void:
	if index == current_index:
		return
	current_index = index
	_hovered_index = -1  # The rows are about to move under the mouse.
	if not _walking:
		_walking = true
		_next_step()
	selection_changed.emit(current_index)
	highlight_changed.emit()


## Writes each row's text and style, and puts the bar on the selected row.
func _refresh() -> void:
	for i in _rows.size():
		var row: int = i - 1  # The rows start one row above the visible ones.
		var index: int = _option_in_row(row)
		# Past the start or end of the list, there's nothing to show.
		var option: MenuOption = null if index < 0 else _options[index]
		_show_option(_rows[i], option, active and index >= 0 and index == _shown_index)
		_place_at(_rows[i], _option_top(_top_index + row), _height_of(_top_index + row))
	if _box != null:
		_box.visible = active and not _options.is_empty()
		if _box.visible:
			_place_bar()
	if _arrows != null:
		_arrows.queue_redraw()


## Which option a row shows, or -1 if the row is past the start or end of the list.
func _option_in_row(row: int) -> int:
	var index: int = _top_index + row
	if index < 0 or index >= _options.size():
		return -1
	return index


## The row the bar sticks to while the list scrolls, kept inside the visible rows.
func _sticky_row() -> int:
	return clampi(box_row, 0, maxi(_row_count() - 1, 0))


## Rows actually shown: never more than there are options.
func _row_count() -> int:
	return mini(visible_rows, _options.size())


func _is_enabled(index: int) -> bool:
	return index >= 0 and index < _options.size() and not _options[index].disabled


## True if the selection can stop on this option.
func _can_select(index: int) -> bool:
	if index < 0 or index >= _options.size() or _snaps_past(index):
		return false
	if _is_enabled(index):
		return true
	match skip_unselectable_options:
		SkipUnselectable.ON:
			return false
		SkipUnselectable.OFF:
			return true
	return not _skips_by_default()


## True if this is a heading or a blank line, rather than something to choose.
func _is_heading(index: int) -> bool:
	return index >= 0 and index < _options.size() and _options[index] is MenuHeading


## True if the selection always jumps over this option, without scrolling through it.
func _snaps_past(index: int) -> bool:
	if _is_heading(index):
		return true
	return index >= 0 and index < _options.size() and _options[index].disabled and _options[index].skip_when_disabled


## What DEFAULT means for this kind of menu.
func _skips_by_default() -> bool:
	return false


## The MenuOption children that aren't hidden, in order.
func _collect_options() -> Array[MenuOption]:
	var found: Array[MenuOption] = []
	for child in get_children():
		var option: MenuOption = child as MenuOption
		if option != null and not option.hidden:
			found.append(option)
	return found


## The first option the selection can stop on, or 0 if there isn't one.
func _first_selectable() -> int:
	for index in _options.size():
		if _can_select(index):
			return index
	return 0


## How far the list is scrolled when the given option is selected.
func _top_index_for(index: int) -> int:
	return clampi(index - _sticky_row(), 0, maxi(_options.size() - _row_count(), 0))


## Draws the ▶ that points at the selected option.
func _draw_selection_arrow() -> void:
	var left: int = SIDE_PADDING - MenuStyle.SIDE_ARROW_WIDTH - SELECTION_ARROW_GAP
	var color: Color = get_theme_color(&"font_color", MenuStyle.VARIATION_SELECTED)
	MenuStyle.draw_side_arrow(_box, left, 1, color)


## Blinks the selection arrow. It stays on while it moves, and for a moment after, so
## the player never loses track of it.
func _update_arrow_blink(delta: float) -> void:
	if selection_style != SelectionStyle.ARROW:
		return
	_blink_time = 0.0 if _walking else fmod(_blink_time + delta, ARROW_BLINK_SECONDS * 2.0)
	_box.self_modulate.a = 1.0 if _blink_time < ARROW_BLINK_SECONDS else 0.0


func _draw_arrows() -> void:
	if _options.is_empty():
		return
	match arrow_placement:
		ArrowPlacement.BESIDE:
			_draw_arrows_beside()
		ArrowPlacement.ON_FRAME:
			_draw_arrows_on_frame()


## Draws a ▲ above a ▼ as a pair, centred on the rows, just outside the frame's right
## side. (Drawing past a control's edge is allowed.)
func _draw_arrows_beside() -> void:
	var center_x: int = int(size.x) + ARROW_GAP + ARROW_HEIGHT - 1
	var pair_height: int = ARROW_HEIGHT * 2 + ARROW_SPACING
	var top: int = frame_padding + int((_area_height - pair_height) / 2.0)
	_draw_arrow(center_x, top, -1)
	_draw_arrow(center_x, top + ARROW_HEIGHT + ARROW_SPACING, 1)


func _draw_arrows_on_frame() -> void:
	var center_x: int = int(size.x / 2.0)
	if _top_index > 0:
		_cut_frame(center_x, 0)
		_draw_arrow(center_x, 0, -1)
	if _top_index + _row_count() < _options.size():
		_cut_frame(center_x, int(size.y) - ARROW_HEIGHT)
		_draw_arrow(center_x, int(size.y) - ARROW_HEIGHT, 1)


## Blanks out a piece of the frame's edge, so an arrow on it stands out.
func _cut_frame(center_x: int, top: int) -> void:
	var half: int = ARROW_HEIGHT + 2
	var color: Color = get_theme_color(MenuStyle.COLOR_FILL, MenuStyle.VARIATION_FRAME)
	_arrows.draw_rect(Rect2(center_x - half, top, half * 2 + 1, ARROW_HEIGHT), color)


## Draws a ▲ (direction -1) or ▼ (direction 1), one line of pixels at a time.
func _draw_arrow(center_x: int, top: int, direction: int) -> void:
	var color: Color = get_theme_color(&"font_color", MenuStyle.VARIATION_NORMAL)
	for line in ARROW_HEIGHT:
		# The up arrow widens going down; the down arrow narrows.
		var half: int = line if direction < 0 else ARROW_HEIGHT - 1 - line
		_arrows.draw_rect(Rect2(center_x - half, top + line, half * 2 + 1, 1), color)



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
	_scroll_time_left = 0.0
	_blink_time = 0.0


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
	var seconds: float = Settings.get_value(Settings.REPEAT_INTERVAL)
	if _in_between:
		_in_between = false
		_strip.position.y = 0
		_place_bar()
		seconds -= _half_step_seconds()
	elif not _has_arrived():
		_walk_one_row()
		seconds = _half_step_seconds()
	if _has_arrived() and not _in_between:
		_stop_walking()
	else:
		_scroll_time_left += seconds


## Moves the drawing one row towards the selected option, starting with the
## in-between frame. Either the list scrolls or the bar moves, half a row short.
## Each row moves as if the player had pressed the direction again, but
## skipped options pass silently.
func _walk_one_row() -> void:
	var direction: int = _walk_direction()
	var old_top: int = _top_index
	var old_shown: int = _shown_index
	_shown_index += direction
	# So the bar never shows on these.
	while _snaps_past(_shown_index) and _shown_index != current_index:
		_shown_index += direction
	_top_index = _top_index_for(_shown_index)
	_refresh()
	if _can_select(_shown_index):
		_play_move_sound()
	if _top_index != old_top:
		# Half the row that scrolled out of the top (going down) or into it (going up).
		var scrolled: int = old_top if direction > 0 else _top_index
		_strip.position.y = direction * (_height_of(scrolled) / 2)
	else:
		_box.position.y -= (_option_top(_shown_index) - _option_top(old_shown)) / 2
	_in_between = true


## Which way the drawing has to walk: -1 is up, 1 is down, 0 is nowhere.
func _walk_direction() -> int:
	return signi(current_index - _shown_index)


## How long the in-between frame shows, in seconds.
func _half_step_seconds() -> float:
	var interval: float = Settings.get_value(Settings.REPEAT_INTERVAL)
	return minf(SCROLL_STEP_SECONDS, interval / 2.0)


## True once the drawing is on the selected option.
func _has_arrived() -> bool:
	return _shown_index == current_index


func _play_move_sound() -> void:
	if move_sound != null:
		_move_player.play()
#endregion

#region Signal Handlers
## This menu may have just got focus, so its options check whether they can be chosen.
func _on_focus_changed(_menu: Node) -> void:
	if not _has_focus():
		return
	# Not _options, which leaves out hidden ones.
	for child in get_children():
		var option: MenuOption = child as MenuOption
		if option != null:
			option.refresh_disabled()


## Options were added, removed or reordered. The menu's own parts (frame, rows)
## also trigger this, so it only rebuilds if the options really changed.
func _on_child_order_changed() -> void:
	if _collect_options() != _options:
		_build()


## An option's text, disabled or hidden state changed. In the editor, this always goes back
## to the first option that can be selected, so the preview shows how the menu opens.
func _on_option_changed() -> void:
	if _collect_options() != _options:
		# One was hidden or shown. Keep the selection, if it's still there.
		var selected: MenuOption = selected_option()
		rebuild()
		select_at_once(_options.find(selected))
		return
	_measure()
	if Engine.is_editor_hint() or not _can_select(current_index):
		current_index = _first_selectable()
		_jump_to_selection()
		selection_changed.emit(current_index)
	_refresh()
	_fit_to_options()
	highlight_changed.emit()
#endregion
