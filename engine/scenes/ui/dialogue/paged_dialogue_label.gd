@tool
class_name PagedDialogueLabel
extends DialogueLabel
## A DialogueLabel that shows long lines a page at a time. Its parent is the space for
## one page: a Control that clips its contents. When that's full, typing stops until
## next_page is called, then carries on from the top.

#region Variables
## True while a page is full and there's more to come.
var is_waiting_for_page: bool = false

## The line of text at the top of the page, counted from 0.
var _top_line: int = 0
#endregion

#region Public Functions
func type_out() -> void:
	is_waiting_for_page = false
	_scroll_to_line(0)
	super()


## Shows the rest of the page at once. On the last page, that finishes the line.
func skip_typing() -> void:
	if is_waiting_for_page:
		return
	var page_end: int = _find_page_end()
	if page_end >= get_total_character_count():
		super()
		return
	# Run whatever the skipped text would have, such as [do ...] tags.
	_is_skipping_mutations = true
	for index in range(visible_characters, page_end):
		_mutate_inline_mutations(index)
	_is_skipping_mutations = false
	visible_characters = page_end
	is_waiting_for_page = true


## Starts the next page, if the label is waiting for it.
func next_page() -> void:
	if not is_waiting_for_page:
		return
	_scroll_to_line(get_character_line(visible_characters))
	is_waiting_for_page = false
	_waiting_seconds = 0.0
	# The player has already paused here, so don't also pause for a full stop.
	_last_wait_index = visible_characters
#endregion

#region Private Functions
func _type_next(delta: float, seconds_needed: float) -> void:
	if is_waiting_for_page:
		return
	if visible_characters < get_total_character_count() and visible_characters >= _find_page_end():
		is_waiting_for_page = true
		return
	super(delta, seconds_needed)


## The first character that doesn't fit on this page, or the number of characters if
## the rest all fits.
func _find_page_end() -> int:
	var page_height: float = (get_parent() as Control).size.y
	var page_top: float = get_line_offset(_top_line)
	var line_height: float = get_theme_font(&"normal_font").get_height(get_theme_font_size(&"normal_font_size"))
	var next_top_line: int = _top_line + 1  # Always at least one line a page.
	while next_top_line < get_line_count() and get_line_offset(next_top_line) + line_height - page_top <= page_height:
		next_top_line += 1
	if next_top_line >= get_line_count():
		return get_total_character_count()
	var index: int = maxi(visible_characters, 0)
	while index < get_total_character_count() and get_character_line(index) < next_top_line:
		index += 1
	return index


func _scroll_to_line(line: int) -> void:
	_top_line = line
	position.y = 0.0 if line == 0 else -get_line_offset(line)
#endregion
