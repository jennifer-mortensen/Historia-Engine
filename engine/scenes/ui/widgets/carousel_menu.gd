@tool
class_name CarouselMenu
extends Control
## A vertical scrolling menu, a few rows at a time, inside a frame. The selection
## bar sticks to one row (the middle, by default) while the list scrolls through it;
## at the top and bottom of the list, the bar moves instead, so the list never shows
## a seam. The cursor wraps from the last option to the first and back.
## It's a menu for MenuStack: controller and keyboard input arrive through
## menu_navigate and menu_confirm while it has focus. The mouse can scroll and click.
## A small ▲ ▼ pair sits just outside the frame, centred on its right side.
## It sizes itself to fit its longest option and its rows, growing around its anchors.

#region Signals
## The selection moved to another option.
signal selection_changed(index: int)
## The player confirmed the selected option.
signal option_chosen(index: int)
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
## How long the in-between frame shows, in seconds. When the list scrolls or the bar
## moves one row, it first appears half a row along, then settles (like sprites
## moving in half tiles).
const SCROLL_STEP_SECONDS: float = 0.05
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
## The text of each option, in order.
@export var options: PackedStringArray = []:
	set(value):
		options = value
		if is_node_ready():
			_build()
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

var _enabled: Array[bool] = []
var _rows: Array[Label] = []
var _box: Panel
var _frame: Panel
## Clips the options to the row area, so rows scrolling in or out are hidden.
var _clip: Control
## Holds the option labels; nudged half a row for the in-between frame.
var _strip: Control
## Drawn on top of everything else, so the arrows show over the selection bar.
var _arrows: Control
var _move_player: AudioStreamPlayer
## The option shown in the top visible row: how far the list is scrolled.
var _top_index: int = 0
var _scroll_time_left: float = 0.0
#endregion

#region Engine Callbacks
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_update_scroll(delta)


func _gui_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not MenuStack.has_focus(self) or options.is_empty():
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
	if direction.y != 0 and not options.is_empty():
		_step(direction.y)


## Called by MenuStack while this menu has focus.
func menu_confirm() -> void:
	choose()


## Confirms the selected option, if it's enabled.
func choose() -> void:
	if _is_enabled(current_index):
		option_chosen.emit(current_index)


## Enables or disables an option. Disabled options are greyed out and skipped.
func set_option_enabled(index: int, enabled: bool) -> void:
	if index < 0 or index >= _enabled.size():
		push_warning("CarouselMenu: no option at index %d." % index)
		return
	_enabled[index] = enabled
	if not _is_enabled(current_index):
		_step(1)
	_refresh()
#endregion

#region Private Functions
## Creates the frame, the box and the row labels. Runs again if the options change.
func _build() -> void:
	# The frame, box and rows are internal children: hidden from the Scene dock, never saved.
	var own_children: Array[Node] = get_children()
	for child in get_children(true):
		if not own_children.has(child):
			child.queue_free()
	_rows.clear()
	_enabled.resize(options.size())
	_enabled.fill(true)
	current_index = 0
	_top_index = 0

	# Children are drawn in order: frame, then box, then text on top.
	_frame = Panel.new()
	_frame.theme_type_variation = VARIATION_FRAME
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_frame, false, Node.INTERNAL_MODE_FRONT)
	_frame.visible = not options.is_empty()

	_box = Panel.new()
	_box.theme_type_variation = VARIATION_BOX
	add_child(_box, false, Node.INTERNAL_MODE_FRONT)
	_box.visible = not options.is_empty()

	_clip = Control.new()
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.anchor_right = 1.0
	_clip.offset_left = FRAME_PADDING
	_clip.offset_right = -FRAME_PADDING
	_clip.offset_top = FRAME_PADDING
	_clip.offset_bottom = FRAME_PADDING + _row_count() * ROW_HEIGHT
	add_child(_clip, false, Node.INTERNAL_MODE_FRONT)
	_strip = Control.new()
	_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strip.set_anchors_preset(Control.PRESET_FULL_RECT)
	_clip.add_child(_strip)

	# One extra row above and below the visible ones, hidden by the clip, so the
	# in-between frame has an option to show at the edge it opens up.
	var label_rows: Array = range(-1, _row_count() + 1) if not options.is_empty() else []
	for row in label_rows:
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
		for option in options:
			widest = maxf(widest, font.get_string_size(option, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	var width: int = ceili((widest + SIDE_PADDING * 2 + FRAME_PADDING * 2) / Screen.UI_UNIT) * Screen.UI_UNIT
	custom_minimum_size = Vector2(width, height)


## Stretches a control across the inside of the frame, at the given row.
func _place_in_row(control: Control, row: int) -> void:
	var top: int = FRAME_PADDING + row * ROW_HEIGHT
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.anchor_left = 0.0
	control.anchor_right = 1.0
	control.offset_left = FRAME_PADDING
	control.offset_right = -FRAME_PADDING
	control.offset_top = top
	control.offset_bottom = top + ROW_HEIGHT


## Moves the selection one enabled option up (-1) or down (1), wrapping from the
## last option to the first and back.
func _step(direction: int) -> void:
	var index: int = current_index
	for _attempt in options.size():
		index = posmod(index + direction, options.size())
		if _is_enabled(index):
			_select(index)
			return


## A clicked row: the selected option is chosen, any other is selected.
func _click_row(row: int) -> void:
	if row < 0:
		return
	var index: int = _option_in_row(row)
	if index == current_index:
		choose()
	elif _is_enabled(index):
		_select(index)


## The row under a point (in this menu's own coordinates), or -1 if none.
func _row_at(local_y: float) -> int:
	var row: int = floori((local_y - FRAME_PADDING) / ROW_HEIGHT)
	if row < 0 or row >= _row_count():
		return -1
	return row


## Selects an option, scrolls the list so the bar stays on its row where it can,
## and shows the in-between frame for a one-row move.
func _select(index: int) -> void:
	if index == current_index:
		return
	var old_top: int = _top_index
	var old_bar_row: int = _bar_row()
	current_index = index
	_top_index = clampi(index - _sticky_row(), 0, maxi(options.size() - _row_count(), 0))
	_refresh()
	var scrolled: int = _top_index - old_top
	var bar_moved: int = _bar_row() - old_bar_row
	if absi(scrolled) == 1:
		_start_scroll(scrolled)
	elif absi(bar_moved) == 1:
		_start_bar_step(bar_moved)
	if move_sound != null:
		_move_player.play()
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
		_rows[i].text = options[index]
		if not _is_enabled(index):
			_rows[i].theme_type_variation = VARIATION_OPTION_DISABLED
		elif index == current_index:
			_rows[i].theme_type_variation = VARIATION_OPTION_SELECTED
		else:
			_rows[i].theme_type_variation = VARIATION_OPTION
	if _box != null and not options.is_empty():
		_place_in_row(_box, _bar_row())
	if _arrows != null:
		_arrows.queue_redraw()


## Which option a row shows, or -1 if the row is past the start or end of the list.
func _option_in_row(row: int) -> int:
	var index: int = _top_index + row
	if index < 0 or index >= options.size():
		return -1
	return index


## The visible row the selection bar is on.
func _bar_row() -> int:
	return current_index - _top_index


## The row the bar sticks to while the list scrolls, kept inside the visible rows.
func _sticky_row() -> int:
	return clampi(box_row, 0, maxi(_row_count() - 1, 0))


## Rows actually shown: never more than there are options.
func _row_count() -> int:
	return mini(visible_rows, options.size())


func _is_enabled(index: int) -> bool:
	return index >= 0 and index < _enabled.size() and _enabled[index]


## Draws a ▲ above a ▼ as a pair, centred on the frame's right side,
## just outside it. Always shown. (Drawing past a control's edge is allowed.)
func _draw_arrows() -> void:
	if options.is_empty():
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


## In-between frame for a scroll: the options sit half a row back from where they
## settle (scrolling down means the list moves up, so they start lower).
func _start_scroll(direction: int) -> void:
	_strip.position.y = direction * Screen.UI_UNIT  # Half of ROW_HEIGHT.
	_scroll_time_left = SCROLL_STEP_SECONDS


## In-between frame for the bar moving a row: it sits half a row short of its new row.
func _start_bar_step(direction: int) -> void:
	_box.position.y -= direction * Screen.UI_UNIT  # Half of ROW_HEIGHT.
	_scroll_time_left = SCROLL_STEP_SECONDS


## Ends the in-between frame once its time is up.
func _update_scroll(delta: float) -> void:
	if _scroll_time_left <= 0.0:
		return
	_scroll_time_left -= delta
	if _scroll_time_left <= 0.0:
		_strip.position.y = 0
		_place_in_row(_box, _bar_row())
#endregion
