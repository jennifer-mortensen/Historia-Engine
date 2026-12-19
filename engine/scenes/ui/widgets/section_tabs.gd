@tool
class_name SectionTabs
extends Control
## A row of section names, with one of them open. If they don't all fit, it shows the
## ones around the open section. The arrows always show, because the sections wrap. It
## only shows the sections and reports clicks; the screen it's in decides what opening one does.

#region Signals
## The player clicked a section.
signal section_clicked(index: int)
#endregion

#region Constants
## The space on each side of a name.
const PADDING: int = Screen.UI_UNIT
## The space kept at each end of the row for an arrow.
const ARROW_SPACE: int = Screen.UI_HALF_UNIT
## How thick the open section's outline is, in pixels.
const OUTLINE_WIDTH: int = 1
## The gap on each side of the outline, so it never touches an arrow.
const OUTLINE_MARGIN: int = 2
#endregion

#region Exports
@export var sections: PackedStringArray = []:
	set(value):
		sections = value
		_first = 0
		_scroll_to_current()
## The open section, counted from 0.
@export var current: int = 0:
	set(value):
		current = value
		_scroll_to_current()
#endregion

#region Variables
## True while the player is choosing a section: fills the open one with the selection
## bar. Its outline always shows.
var active: bool = true:
	set(value):
		active = value
		queue_redraw()
## The first section showing.
var _first: int = 0
#endregion

#region Engine Callbacks
func _ready() -> void:
	_scroll_to_current()


func _gui_input(event: InputEvent) -> void:
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button == null or not mouse_button.pressed or mouse_button.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if mouse_button.position.x < ARROW_SPACE:
		section_clicked.emit(posmod(_first - 1, sections.size()))
	elif mouse_button.position.x >= size.x - ARROW_SPACE:
		section_clicked.emit(posmod(_last() + 1, sections.size()))
	for index in range(_first, _last() + 1):
		if _tab_rect(index).has_point(mouse_button.position):
			section_clicked.emit(index)
			return


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_RESIZED:
		_scroll_to_current()


func _draw() -> void:
	for index in range(_first, _last() + 1):
		var tab: Rect2 = _tab_rect(index)
		var is_open: bool = index == current
		if is_open:
			_draw_open_tab(tab)
		var variation: StringName = MenuStyle.text_variation(false, is_open)
		MenuStyle.draw_text(self, sections[index], int(tab.position.x) + PADDING, variation)
	var color: Color = get_theme_color(&"font_color", MenuStyle.VARIATION_NORMAL)
	MenuStyle.draw_side_arrow(self, 0, -1, color)
	MenuStyle.draw_side_arrow(self, int(size.x) - MenuStyle.SIDE_ARROW_WIDTH, 1, color)
#endregion

#region Private Functions
## Draws the open section's outline, and the selection bar inside it while active.
func _draw_open_tab(tab: Rect2) -> void:
	var outline: Rect2 = tab.grow_individual(-OUTLINE_MARGIN, 0, -OUTLINE_MARGIN, 0)
	# An unfilled rectangle's line is centred on its edge, so move it in by half its width.
	draw_rect(outline.grow(-OUTLINE_WIDTH / 2.0), get_theme_color(MenuStyle.COLOR_BORDER, MenuStyle.VARIATION_FRAME),
		false, OUTLINE_WIDTH)
	if active:
		draw_style_box(get_theme_stylebox(&"panel", MenuStyle.VARIATION_BAR), outline.grow(-OUTLINE_WIDTH))


## Moves along just far enough that the open section shows.
func _scroll_to_current() -> void:
	queue_redraw()
	if not is_node_ready() or sections.is_empty():
		return
	_first = mini(_first, current)
	while _first < current and _last() < current:
		_first += 1


## The last section that fits, starting from the first one showing.
func _last() -> int:
	var space: int = int(size.x) - ARROW_SPACE * 2
	var last: int = _first
	var width: int = 0
	for index in range(_first, sections.size()):
		width += _tab_width(index)
		if width > space:
			break
		last = index
	return mini(last, sections.size() - 1)


## Where a section's name goes. Together, the ones showing are centred.
func _tab_rect(index: int) -> Rect2:
	var total: int = 0
	var before: int = 0
	for i in range(_first, _last() + 1):
		var width: int = _tab_width(i)
		total += width
		if i < index:
			before += width
	var left: int = int((size.x - total) / 2.0)
	return Rect2(left + before, 0, _tab_width(index), size.y)


func _tab_width(index: int) -> int:
	return MenuStyle.text_width(self, sections[index]) + PADDING * 2
#endregion
