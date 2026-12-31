@tool
class_name ScrollList
extends Control
## A vertical scrolling menu, a few rows at a time, inside a frame. The selection
## bar sticks to one row while the list scrolls through it; at the top and bottom of
## the list, the bar moves instead. It stops at both ends, unless a subclass wraps
## (see CarouselMenu).
## It's a menu for MenuStack: controller and keyboard input arrive through
## menu_navigate and menu_confirm while it has focus. The mouse can scroll and click.
## A ▲ and ▼ show beside the frame or on it (see arrow_placement and ScrollArrows).
## Its options are its MenuOption children, in order.
## It sizes itself to fit its longest option and its rows, growing around its anchors.
## The scroll animation lives in ListScroll. To make a different kind of list, extend
## this and override only the functions in Hooks: everything else is private.

#region Signals
## The selection moved to another option.
signal selection_changed(index: int)
## The option to explain changed: see highlighted_option. HelpBox uses this.
signal highlight_changed
## The player clicked or scrolled this list while it didn't have focus. The window it's
## in decides whether to give it focus; if it does, the list goes on to use the click.
signal focus_requested
## The player pressed up on the first option. The window decides what that means, such
## as going back to the tabs above.
signal exited_top
## The player pressed B while this list had focus. The list doesn't know what that means:
## the window around it decides.
signal cancelled
#endregion

#region Config Parameters
## The empty space between the longest option and each side of the menu.
const SIDE_PADDING: int = Screen.UI_UNIT
## The gap between the selection arrow and the option's text, in pixels.
const SELECTION_ARROW_GAP: int = 2
## How long the selection arrow stays on, then off, in seconds, as it blinks.
const ARROW_BLINK_SECONDS: float = 0.4
#endregion

#region Enums
## DEFAULT leaves it to the kind of menu: see _skips_by_default.
enum SkipUnselectable { DEFAULT, ON, OFF }
## MENU marks the selected option with a bar behind it, centres the text, and moves with
## the Move sound. DIALOG is a dialog box's list, like the replies in a conversation, a
## yes or no question or the game menu: a ▶ left of the selected option, left-aligned
## text, and the Select Soft sound.
enum ListStyle { MENU, DIALOG }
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
## How the list looks and sounds: see ListStyle.
@export var list_style: ListStyle = ListStyle.MENU:
	set(value):
		list_style = value
		if is_node_ready():
			_build()
## The option the selection starts on. Leave empty for the first one. If the selection can't
## stop on it, such as while it's hidden, that's the first one too.
@export var start_on: MenuOption = null:
	set(value):
		start_on = value
		if is_node_ready():
			_build()
@export var arrow_placement: ScrollArrows.Placement = ScrollArrows.Placement.BESIDE:
	set(value):
		arrow_placement = value
		if _arrows != null:
			_arrows.placement = value
#endregion

#region Variables
## The selected option.
var current_index: int = 0
## True while this list is on MenuStack, with focus or waiting under a prompt. False
## hides the selection bar. It's always true in the editor, to show the bar. The window
## the list is in plays any sound for it opening.
var active: bool = true:
	set(value):
		if active == value:
			return
		active = value
		_hovered_index = -1
		_refresh()
		highlight_changed.emit()

## The MenuOption children, in order.
var _options: Array[MenuOption] = []
var _rows: Array[Control] = []
## How tall each option's row is, in pixels, in the same order as _options.
var _heights: Array[int] = []
## The height of the area the rows show in: the most that visible_rows rows in a row
## ever come to, so the frame never changes size as the list scrolls.
var _area_height: int = 0
## How far the list is scrolled, and the animation that gets it to the selection.
var _scroll: ListScroll = null
var _box: Panel
var _frame: Panel
## Clips the bar and options to the row area, so rows scrolling in or out are hidden.
var _clip: Control
## Holds the option rows; nudged for the in-between frames.
var _strip: Control
## Drawn on top of everything else, so the arrows show over the selection bar.
var _arrows: ScrollArrows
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
	if Engine.is_editor_hint():
		GameText.call_on_change(_on_option_changed)
	else:
		if start_on != null and start_on not in get_children():
			push_error("ScrollList: %s starts on %s, which isn't one of its options." % [get_path(), start_on.name])
		MenuStack.focus_changed.connect(_on_focus_changed)
		active = MenuStack.has(self)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var was_walking: bool = _scroll.is_walking()
	_scroll.update(delta, MenuStack.repeat_interval)
	if was_walking:
		_refresh()
	_update_arrow_blink(delta)


## Clears the highlight once the mouse is off the list. mouse_exited alone can miss that: Godot
## sends it without knowing that a CRT preset can draw the picture smaller or bent, but the
## mouse events themselves are right (see GameView).
func _input(event: InputEvent) -> void:
	if _hovered_index < 0 or not event is InputEventMouseMotion:
		return
	var motion: InputEventMouseMotion = make_input_local(event) as InputEventMouseMotion
	if not Rect2(Vector2.ZERO, size).has_point(motion.position):
		_hover(-1)


func _gui_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or _options.is_empty():
		return
	if not _has_focus():
		if not _is_mouse_press(event):
			return
		focus_requested.emit()
		if not _has_focus():
			return
	if event is InputEventMouseMotion:
		_hover(_option_at(event.position))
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
			_click(mouse_button.position)
		_:
			return
	accept_event()
#endregion

#region Public Functions
## Called by MenuStack while this menu has focus.
func menu_navigate(direction: Vector2i) -> void:
	if direction.y == 0 or _options.is_empty():
		return
	if direction.y < 0 and is_at_start():
		exited_top.emit()
		return
	_step(direction.y)


## Called by MenuStack: true while there are still rows to scroll past on the way to
## the selection. A held direction waits, then carries on at its normal pace.
func menu_is_busy() -> bool:
	return _scroll.is_busy()


## Called by MenuStack while this menu has focus.
func menu_confirm() -> void:
	choose()


## Called by MenuStack while this menu has focus.
func menu_cancel() -> void:
	cancelled.emit()


## Confirms the selected option, if it's enabled.
func choose() -> void:
	if _is_enabled(current_index):
		_options[current_index].choose()


## Selects an option, scrolling to it with the move sound, as if the player had moved
## there. Does nothing if the selection can't stop on it.
func select(index: int) -> void:
	if can_select(index):
		_select(index)


## Selects an option without scrolling to it or playing a sound. Does nothing if the selection
## can't stop on it.
func select_at_once(option: MenuOption) -> void:
	var index: int = _options.find(option)
	if not can_select(index):
		return
	current_index = index
	_hovered_index = -1
	_jump_to_selection()
	selection_changed.emit(current_index)
	highlight_changed.emit()


## Goes back to the option the selection starts on, without scrolling or a sound.
func select_start() -> void:
	select_at_once(get_option(_starting_index()))


## True if the selection can stop on this option.
func can_select(index: int) -> bool:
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


## Draws the menu again from its current options, with the selection back at its start.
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


## The option at an index, or null if there isn't one.
func get_option(index: int) -> MenuOption:
	return _options[index] if index >= 0 and index < _options.size() else null


## The selected option, or null if the menu is empty.
func selected_option() -> MenuOption:
	return get_option(current_index)


## The option to explain: the one under the mouse, or else the selected one. Null if
## there's neither.
func highlighted_option() -> MenuOption:
	if _hovered_index >= 0 and _hovered_index < _options.size():
		return _options[_hovered_index]
	return selected_option() if active else null


## True if there's nothing above the selection to move to. A list that wraps has no
## start: up from the first option goes to the last.
func is_at_start() -> bool:
	return not _wraps() and current_index <= _first_selectable()
#endregion

#region Hooks
## The only functions a subclass overrides. Each has a working default.

## Makes one empty row. A menu makes a few, and reuses them as it scrolls.
func _make_row() -> Control:
	var label: Label = Label.new()
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if list_style == ListStyle.DIALOG:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		# The text starts just right of the selection arrow.
		var margins: StyleBoxEmpty = StyleBoxEmpty.new()
		margins.content_margin_left = SIDE_PADDING
		label.add_theme_stylebox_override(&"normal", margins)
	else:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


## Shows an option in a row, or nothing if option is null.
func _show_option(row: Control, option: MenuOption, selected: bool) -> void:
	var label: Label = row as Label
	label.text = "" if option == null else option.get_text()
	label.theme_type_variation = MenuStyle.option_variation(option, selected)


## How tall an option's row is, in pixels. It has to be even, because rows move in
## halves. Options can differ: a long one wrapped over several lines needs a taller row.
func _option_height(_option: MenuOption) -> int:
	return MenuStyle.ROW_HEIGHT


## How wide a row has to be to fit an option, in pixels.
func _option_width(option: MenuOption) -> int:
	return MenuStyle.text_width(self, option.get_text()) + SIDE_PADDING * 2


## The player clicked an option's row. point is where, in the row's own coordinates.
## By default, the selected option is chosen and any other is selected; one that can't
## be selected scrolls past to the next that can, as if using the d-pad.
func _click_option(index: int, _row: Control, _point: Vector2) -> void:
	if index == current_index:
		choose()
	elif can_select(index):
		_select(index)
	else:
		_step(signi(index - current_index), index)


## True if the list goes round: down from the last option goes to the first.
func _wraps() -> bool:
	return false


## Whether disabled options are skipped when skip_unselectable_options is DEFAULT.
func _skips_by_default() -> bool:
	return false
#endregion

#region Private Functions
## Creates the frame, the box and the row labels. Runs again if the options change.
func _build() -> void:
	if _scroll == null:
		_scroll = ListScroll.new()
		_scroll.snaps_past = _snaps_past
		_scroll.can_select = can_select
		_scroll.passed_option.connect(_play_move_sound)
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
	current_index = _starting_index()
	_scroll.jump_to(current_index)
	_blink_time = 0.0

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
	if list_style == ListStyle.DIALOG:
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

	_arrows = ScrollArrows.new()
	_arrows.placement = arrow_placement
	_arrows.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_arrows, false, Node.INTERNAL_MODE_FRONT)
	_refresh()
	_fit_to_options()


## Works out how tall each option's row is, and how tall the area they show in is, and
## tells the scroll.
func _measure() -> void:
	_heights.clear()
	for option in _options:
		_heights.append(_option_height(option))
	_area_height = tallest_run(_heights, _row_count())
	_scroll.heights = _heights
	_scroll.row_count = _row_count()
	_scroll.sticky_row = _sticky_row()
	_scroll.area_height = _area_height
	_scroll.wraps = _wraps()


## Sets the smallest size that fits the longest option and every row, rounded up
## to whole UI units. The anchors decide which way the menu grows.
func _fit_to_options() -> void:
	var height: int = frame_padding * 2 + _area_height
	if _clip != null:
		_clip.offset_bottom = frame_padding + _area_height
	if _arrows != null:
		_arrows.frame_padding = frame_padding
		_arrows.area_height = _area_height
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


## Moves the selection to the next selectable option up (-1) or down (1), starting
## after from_index. A list that wraps goes round at the ends; one that doesn't stays
## put if there's nothing further.
func _step(direction: int, from_index: int = current_index) -> void:
	if _wraps():
		var index: int = from_index
		for _attempt in _options.size():
			index = posmod(index + direction, _options.size())
			if can_select(index):
				var wrapped: bool = signi(index - current_index) != direction
				_select(index, direction if wrapped else 0)
				return
		return
	var next: int = from_index + direction
	while next >= 0 and next < _options.size():
		if can_select(next):
			_select(next)
			return
		next += direction


## Selects an option at once, then lets the drawing walk there row by row. wrap says
## which end of the list the move went past: -1 the top, 1 the bottom, 0 neither.
func _select(index: int, wrap: int = 0) -> void:
	if index == current_index:
		return
	current_index = index
	_hovered_index = -1  # The rows are about to move under the mouse.
	_scroll.walk_to(index, wrap, MenuStack.repeat_interval)
	_refresh()
	selection_changed.emit(current_index)
	highlight_changed.emit()


## True while this list gets the player's input.
func _has_focus() -> bool:
	return MenuStack.has_focus(self)


## True for the mouse presses a list uses: a left click or the wheel.
func _is_mouse_press(event: InputEvent) -> bool:
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	return mouse_button != null and mouse_button.pressed and mouse_button.button_index in [
		MOUSE_BUTTON_LEFT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]


## Reacts to a click at a point, in this menu's own coordinates.
func _click(point: Vector2) -> void:
	var row: int = _row_at(point.y)
	if row < 0:
		return
	var index: int = _option_in_row(row)
	if index < 0:
		return
	var row_control: Control = _rows[row + 1]  # The rows start one above the visible ones.
	var in_row: Vector2 = row_control.get_global_transform().affine_inverse() * (get_global_transform() * point)
	_click_option(index, row_control, in_row)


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


## The row under a point (in this menu's own coordinates), or -1 if none. There are no
## rows to click during a page slide, because they aren't where they belong.
func _row_at(local_y: float) -> int:
	if _scroll.is_sliding_page():
		return -1
	var remaining: float = local_y - frame_padding
	if remaining < 0.0:
		return -1
	for row in _row_count():
		remaining -= _scroll.height_of(_scroll.top_index + row)
		if remaining < 0.0:
			return row
	return -1


## Writes each row's text and style, and puts the rows and the bar where the scroll says.
func _refresh() -> void:
	if _scroll == null:
		return  # Not built yet.
	var shown: int = _scroll.shown_index
	for i in _rows.size():
		var row: int = i - 1  # The rows start one row above the visible ones.
		var index: int = _option_in_row(row)
		# Past the start or end of the list, there's nothing to show.
		var option: MenuOption = null if index < 0 else _options[index]
		_show_option(_rows[i], option, active and index >= 0 and index == shown)
		var row_index: int = _scroll.top_index + row
		_place_at(_rows[i], _scroll.option_top(row_index), _scroll.height_of(row_index))
	if _strip != null:
		_strip.position.y = _scroll.strip_offset
	if _box != null:
		_box.visible = active and not _options.is_empty()
		if _box.visible:
			_place_at(_box, _scroll.option_top(shown) + _scroll.bar_offset, _scroll.height_of(shown))
	if _arrows != null:
		_arrows.can_scroll = _options.size() > visible_rows
		_arrows.more_above = _scroll.top_index > 0
		_arrows.more_below = _scroll.top_index + _row_count() < _options.size()


## Which option a row shows, or -1 if the row is past the start or end of the list.
func _option_in_row(row: int) -> int:
	var index: int = _scroll.top_index + row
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


## True if this is a heading or a blank line, rather than something to choose.
func _is_heading(index: int) -> bool:
	return index >= 0 and index < _options.size() and _options[index] is MenuHeading


## True if the selection always jumps over this option, without scrolling through it.
func _snaps_past(index: int) -> bool:
	if _is_heading(index):
		return true
	return index >= 0 and index < _options.size() and _options[index].disabled and _options[index].skip_when_disabled


## The MenuOption children that aren't hidden, in order.
func _collect_options() -> Array[MenuOption]:
	var found: Array[MenuOption] = []
	for child in get_children():
		var option: MenuOption = child as MenuOption
		if option != null and not option.hidden:
			found.append(option)
	return found


## An option, or if the selection can't stop there, the next one down that it can. Failing that,
## the next one up. Null if there's none.
func _nearest_to(option: MenuOption) -> MenuOption:
	if option == null:
		return null
	var children: Array[Node] = get_children()
	var place: int = children.find(option)
	var above: Array[Node] = children.slice(0, maxi(place, 0))
	above.reverse()
	for child in children.slice(maxi(place, 0)) + above:
		if can_select(_options.find(child as MenuOption)):
			return child as MenuOption
	return null


## Where the selection starts: on Start On, or else the first option it can stop on.
func _starting_index() -> int:
	var chosen: int = _options.find(start_on)
	return chosen if can_select(chosen) else _first_selectable()


## The first option the selection can stop on, or 0 if there isn't one.
func _first_selectable() -> int:
	for index in _options.size():
		if can_select(index):
			return index
	return 0


## Draws the ▶ that points at the selected option.
func _draw_selection_arrow() -> void:
	var left: int = SIDE_PADDING - MenuStyle.SIDE_ARROW_WIDTH - SELECTION_ARROW_GAP
	var color: Color = get_theme_color(&"font_color", MenuStyle.VARIATION_SELECTED)
	MenuStyle.draw_side_arrow(_box, left, 1, color)


## Blinks the selection arrow. It stays on while it moves, and for a moment after, so
## the player never loses track of it.
func _update_arrow_blink(delta: float) -> void:
	if list_style != ListStyle.DIALOG:
		return
	_blink_time = 0.0 if _scroll.is_walking() else fmod(_blink_time + delta, ARROW_BLINK_SECONDS * 2.0)
	_box.self_modulate.a = 1.0 if _blink_time < ARROW_BLINK_SECONDS else 0.0


## Draws the menu settled on the selected option, with no scrolling.
func _jump_to_selection() -> void:
	_scroll.jump_to(current_index)
	_blink_time = 0.0
	_refresh()


## The drawing moved onto an option, so the selection moved: every UI sound goes through
## UiSounds.
func _play_move_sound() -> void:
	var sound: AudioStream = UiSoundBank.SELECT_SOFT if list_style == ListStyle.DIALOG else UiSoundBank.MOVE
	UiSounds.play(sound, UiSoundBank.BUS, UiSoundBank.Priority.MOVE)
#endregion

#region Signal Handlers
## This menu may have just got focus, so its options check whether they can be chosen.
func _on_focus_changed(_menu: Node) -> void:
	active = MenuStack.has(self)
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


## An option's text (or, in the editor, any game text), disabled or hidden state changed. In the editor, this always goes back
## to the option the selection starts on, so the preview shows how the menu opens.
func _on_option_changed() -> void:
	if _collect_options() != _options:
		# One was hidden or shown. Keep the selection, or stay close if it's the one that went.
		var selected: MenuOption = selected_option()
		rebuild()
		select_at_once(_nearest_to(selected))
		return
	_measure()
	if Engine.is_editor_hint() or not can_select(current_index):
		current_index = _starting_index()
		_jump_to_selection()
		selection_changed.emit(current_index)
	_refresh()
	_fit_to_options()
	highlight_changed.emit()
#endregion
