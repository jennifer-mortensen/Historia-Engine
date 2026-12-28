@tool
class_name SectionTabs
extends Control
## A row of section names, with one of them open. If they don't all fit, it shows the
## ones around the open section. The arrows always show, because the sections wrap.
## It's a menu for MenuStack: left and right change the section, and down, A and B are
## reported. The screen it's in decides what going into a section or cancelling means.

#region Signals
## The open section changed, by the player or through change_section.
signal section_changed(index: int)
## The player pressed down or A, to go into the open section. by_confirm is true for A.
signal entered(by_confirm: bool)
## The player pressed B.
signal cancelled
## The player clicked the tabs while they didn't have focus. The screen decides whether
## to give it; if it does, the tabs go on to use the click.
signal focus_requested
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
## The sections' names, as shown to the player. The screen fills them in.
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
## True while the tabs are on MenuStack: fills the open section with the selection bar.
## Its outline always shows. It's always true in the editor, to show the bar.
var active: bool = true:
	set(value):
		active = value
		queue_redraw()
## The first section showing.
var _first: int = 0
## True after a sideways move, so a held direction changes the section only once.
var _sideways_is_done: bool = false
#endregion

#region Engine Callbacks
func _ready() -> void:
	_scroll_to_current()
	if not Engine.is_editor_hint():
		MenuStack.focus_changed.connect(_on_focus_changed)
		active = MenuStack.has(self)


func _gui_input(event: InputEvent) -> void:
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button == null or not mouse_button.pressed or mouse_button.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if not MenuStack.has_focus(self):
		focus_requested.emit()
		if not MenuStack.has_focus(self):
			return
	var index: int = _section_at(mouse_button.position)
	if index >= 0:
		open_section(index)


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

#region Public Functions
## Called by MenuStack while the tabs have focus.
func menu_navigate(direction: Vector2i) -> void:
	_sideways_is_done = direction.x != 0
	if direction.x != 0:
		change_section(direction.x)
	elif direction.y > 0:
		entered.emit(false)


## Called by MenuStack.
func menu_is_busy() -> bool:
	return _sideways_is_done


## Called by MenuStack while the tabs have focus.
func menu_confirm() -> void:
	entered.emit(true)


## Called by MenuStack while the tabs have focus.
func menu_cancel() -> void:
	cancelled.emit()


## Opens the section before (-1) or after (1) the open one, wrapping around.
func change_section(direction: int) -> void:
	open_section(posmod(current + direction, sections.size()))


## Opens a section with the tab sound, and reports it. Does nothing if it's already open.
func open_section(index: int) -> void:
	if index == current:
		return
	current = index
	UiSounds.play(UiSoundBank.TAB)
	section_changed.emit(index)
#endregion

#region Private Functions
## The section under a point, or -1. The arrows count as the sections past each end.
func _section_at(point: Vector2) -> int:
	if point.x < ARROW_SPACE:
		return posmod(_first - 1, sections.size())
	if point.x >= size.x - ARROW_SPACE:
		return posmod(_last() + 1, sections.size())
	for index in range(_first, _last() + 1):
		if _tab_rect(index).has_point(point):
			return index
	return -1


func _on_focus_changed(_menu: Node) -> void:
	active = MenuStack.has(self)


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
