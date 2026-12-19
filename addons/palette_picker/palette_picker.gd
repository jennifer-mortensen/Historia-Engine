@tool
extends EditorProperty
## A palette color picker: a swatch of the current color, with its name beside it. Clicking
## the swatch opens a grid of every color, laid out like an NES palette: one ramp per column,
## dark at the top to light at the bottom. Hover over a swatch for its name.

const BUTTON_SWATCH: Vector2i = Vector2i(40, 14)
const GRID_SWATCH: Vector2i = Vector2i(20, 20)
const EDGE: Color = Color(0.4, 0.4, 0.4)
## For the grid only: black has no ramp of its own there. It sits at the top of the grey
## column that holds Ash and Silver.
const BLACK_RAMP: StringName = &"black"
const ASH_RAMP: StringName = &"ash"
## Colors drawn twice in a row, like the NES palette's repeated black and white.
const REPEATED: Array[StringName] = [Palette.BLACK, Palette.WHITE]
const ID_META: StringName = &"palette_id"
## Colors brighter than this get a black outline, and darker ones a white one.
const OUTLINE_SWITCH: float = 0.3

var _button: Button = Button.new()
var _name_label: Label = Label.new()
var _popup: PopupPanel = PopupPanel.new()
## Every swatch in the grid. Each remembers its palette ID in its metadata (see ID_META). The
## palette ID is also what _colors is keyed by.
var _swatches: Array[TextureButton] = []
var _colors: Dictionary[StringName, Color] = {}


func _init() -> void:
	var row: HBoxContainer = HBoxContainer.new()
	add_child(row)
	_button.pressed.connect(_on_button_pressed)
	row.add_child(_button)
	add_focusable(_button)
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_label.clip_text = true
	row.add_child(_name_label)
	add_child(_popup)
	_build_grid()


func _update_property() -> void:
	var current: StringName = get_edited_object()[get_edited_property()]
	_button.icon = _framed(_colors.get(current, Palette.MISSING), BUTTON_SWATCH, EDGE, 1)
	_name_label.text = _name_of(current)
	_button.tooltip_text = _name_of(current)
	for swatch in _swatches:
		var id: StringName = swatch.get_meta(ID_META)
		var selected: bool = id == current
		swatch.texture_normal = _framed(_colors[id], GRID_SWATCH, _outline_for(_colors[id]), 2 if selected else 0)
		swatch.texture_hover = _framed(_colors[id], GRID_SWATCH, _outline_for(_colors[id]), 2 if selected else 1)


## One ramp per column, so a row is one shade of every ramp, with no gaps between swatches.
func _build_grid() -> void:
	var columns: Array[PackedStringArray] = _grid_columns()
	var rows: int = 0
	for column in columns:
		rows = maxi(rows, column.size())
	var grid: GridContainer = GridContainer.new()
	grid.columns = columns.size()
	grid.add_theme_constant_override(&"h_separation", 0)
	grid.add_theme_constant_override(&"v_separation", 0)
	_popup.add_child(grid)
	for row in rows:
		for column in columns:
			if row >= column.size():
				grid.add_child(Control.new())  # A short column is empty below.
				continue
			var swatch: TextureButton = TextureButton.new()
			swatch.custom_minimum_size = GRID_SWATCH
			swatch.tooltip_text = Palette.name_of(StringName(column[row]))
			swatch.pressed.connect(_on_swatch_pressed.bind(StringName(column[row])))
			grid.add_child(swatch)
			swatch.set_meta(ID_META, StringName(column[row]))
			_swatches.append(swatch)


## The palette IDs in each column of the grid, dark to light. This is also where each color
## is remembered.
func _grid_columns() -> Array[PackedStringArray]:
	var columns: Array[PackedStringArray] = []
	var black_ids: PackedStringArray = []
	for ramp in Palette.DEFINITIONS.ramps:
		for shade in ramp.colors.size():
			_colors[ramp.color_id(shade)] = ramp.colors[shade]
		if ramp.id == BLACK_RAMP:
			for shade in ramp.colors.size():
				for _copy in _copies(ramp.color_id(shade)):
					black_ids.append(ramp.color_id(shade))
	for ramp in Palette.DEFINITIONS.ramps:
		if ramp.id == BLACK_RAMP:
			continue
		var column: PackedStringArray = black_ids.duplicate() if ramp.id == ASH_RAMP else PackedStringArray()
		for shade in ramp.colors.size():
			for _copy in _copies(ramp.color_id(shade)):
				column.append(ramp.color_id(shade))
		columns.append(column)
	return columns


## The outline that shows up best on a color: black on light colors, white on dark ones.
func _outline_for(color: Color) -> Color:
	return Color.BLACK if color.get_luminance() > OUTLINE_SWITCH else Color.WHITE


## A color filling an image, with an edge of a set width around it.
func _framed(color: Color, size: Vector2i, edge_color: Color, edge: int) -> ImageTexture:
	var image: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(edge_color)
	image.fill_rect(Rect2i(edge, edge, size.x - edge * 2, size.y - edge * 2), color)
	return ImageTexture.create_from_image(image)


func _name_of(id: StringName) -> String:
	return Palette.name_of(id) if Palette.has_color(id) else "%s (not in the palette)" % id


func _on_button_pressed() -> void:
	var below: Vector2i = Vector2i(_button.get_screen_position()) + Vector2i(0, int(_button.size.y))
	_popup.popup(Rect2i(below, Vector2i.ZERO))


func _on_swatch_pressed(id: StringName) -> void:
	_popup.hide()
	emit_changed(get_edited_property(), id)


## How many times a color appears in the grid: twice if it's one of REPEATED, or once.
func _copies(id: StringName) -> int:
	return 2 if id in REPEATED else 1
