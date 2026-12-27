class_name DialOverlay
extends TvOverlay
## Shows the selected control as a small dial seen edge on, like a combination lock's: its
## face turns smoothly under a pointer that stays put. Its name and number are above its two ends. For a
## TV with knobs and no display of its own, or speakers with theirs.
## It's a thing on the TV, not a picture on its tube, so it's drawn over the finished picture,
## in window pixels, and the CRT filter doesn't touch it: TvDisplay has it in a layer of its
## own. Distances are in units: the whole number of window pixels nearest to the size of a
## game pixel on this TV, so everything stays sharp and even.

#region Constants
## Half the dial's width: how far its face is from the middle it turns round.
const RADIUS: int = 45
const FACE_HEIGHT: int = 11
## How far the top of the face is above the bottom of the area.
const FACE_BOTTOM: int = 18
## How far apart lines are at the middle. They bunch together towards the ends, where the
## face curves away.
const LINE_SPACING: float = 5.0
## Lines run almost to the ends, getting thinner, then slip out of sight. This is how directly
## the face points at the player where they do: 1 is the middle, and 0 is the very end.
const LAST_LINE_FACING: float = 0.2
## How far the lines start below the top of the face, and how long they are: most of them,
## every 5th and every 10th.
const LINE_TOP: int = 3
const LINE_LENGTH: int = 3
const MEDIUM_LINE_LENGTH: int = 5
const LONG_LINE_LENGTH: int = 7
## How much of the pointer is above the face, and how much is over it.
const POINTER_ABOVE: int = 4
const POINTER_OVER: int = 2
## The space between the text and the pointer.
const TEXT_GAP: int = 4
## How much darker the face is at its very ends, where it has curved right away. It gets there
## smoothly from the middle.
const END_DARKNESS: float = 0.65
## Where the shine is and how far it spreads, in half-widths of the dial from its middle.
const SHINE_PLACE: float = -0.25
const SHINE_SPREAD: float = 0.22
## How quickly the dial turns to a new value. Higher is quicker.
const TURN_SPEED: float = 14.0
#endregion

#region Exports
@export var face_color: Color = Color(0.78, 0.8, 0.83, 1.0)
## How brightly light catches the face, a little left of its middle. 0 is matte.
@export_range(0.0, 1.0, 0.05) var shine: float = 0.0
## The thin edge round the face. A dark face needs a lighter one to show against black.
@export var rim_color: Color = OUTLINE
@export var line_color: Color = Color.BLACK
@export var pointer_color: Color = Color(0.72, 0.45, 0.2, 1.0)
#endregion

#region Variables
## The value under the pointer, which is between two while the dial turns.
var _shown_value: float = 0.0
## The face's shading, one pixel per window pixel across, and the unit it was made for.
var _face_shading: ImageTexture = null
var _face_shading_unit: int = 0
#endregion

#region Engine Callbacks
## Drawn again every frame while it shows, so it also keeps up with the window's size.
func _process(delta: float) -> void:
	if not visible or selected == RESET:
		return
	_shown_value = lerpf(_shown_value, _value_of(selected), 1.0 - exp(-TURN_SPEED * delta))
	queue_redraw()


func _draw() -> void:
	var unit: int = maxi(roundi(GameView.picture_scale()), 1)
	# The middle of the area's bottom edge. Everything is drawn from there.
	var origin: Vector2 = GameView.to_window(Vector2(area.get_center().x, area.end.y)).round()
	draw_set_transform(origin, 0.0, Vector2.ONE * unit)
	var top: int = -FACE_BOTTOM
	var baseline: int = top - POINTER_ABOVE - TEXT_GAP
	if selected == RESET:
		_draw_text(reset_name, -_text_width(reset_name, SMALL_FONT) / 2, baseline, SMALL_FONT, text_color)
		return
	_draw_face(top, unit)
	_draw_lines(top + LINE_TOP, unit)
	_draw_pointer(top)
	_draw_text(_name_of(selected), -RADIUS, baseline, SMALL_FONT, text_color)
	var value: String = str(_value_of(selected))
	_draw_text(value, RADIUS + 1 - _text_width(value, SMALL_FONT), baseline, SMALL_FONT, text_color)
#endregion

#region Hooks
## Only turns for a change to the same control. Another control is another dial, so it starts
## where it is.
func update(what: StringName, new_area: Rect2i) -> void:
	if what != RESET and (not visible or what != selected):
		_shown_value = _value_of(what)
	super(what, new_area)


func is_on_tube() -> bool:
	return false
#endregion

#region Private Functions
## How directly the face points at the player at x: 1 in the middle, and 0 at the ends.
static func _facing(x: float) -> float:
	return sqrt(maxf(1.0 - pow(x / RADIUS, 2.0), 0.0))


func _draw_face(top: int, unit: int) -> void:
	var face: Rect2 = Rect2(-RADIUS, top, RADIUS * 2 + 1, FACE_HEIGHT)
	draw_rect(face.grow(1.0), rim_color)
	if _face_shading == null or _face_shading_unit != unit:
		_face_shading = _shade_face(unit)
		_face_shading_unit = unit
	draw_texture_rect(_face_shading, face, false)


## The face's colors from end to end: darker as it curves away, and brighter where it shines.
func _shade_face(unit: int) -> ImageTexture:
	var width: int = (RADIUS * 2 + 1) * unit
	var shading: Image = Image.create_empty(width, 1, false, Image.FORMAT_RGB8)
	for pixel: int in width:
		# From the middle of the face, in units.
		var x: float = (pixel + 0.5) / unit - (RADIUS + 0.5)
		var from_shine: float = (x / RADIUS - SHINE_PLACE) / SHINE_SPREAD
		var color: Color = face_color.darkened(END_DARKNESS * (1.0 - _facing(x)))
		shading.set_pixel(pixel, 0, color.lightened(shine * exp(-from_shine * from_shine)))
	return ImageTexture.create_from_image(shading)


## Draws the lines, with the shown value's place under the pointer. They go all the way round
## the dial, so there are always lines on both sides. Each moves by whole window pixels.
func _draw_lines(top: int, unit: int) -> void:
	var turn: float = LINE_SPACING / RADIUS
	var reach: float = acos(LAST_LINE_FACING) / turn
	for mark in range(ceili(_shown_value - reach), floori(_shown_value + reach) + 1):
		var length: int = LINE_LENGTH
		if posmod(mark, 10) == 0:
			length = LONG_LINE_LENGTH
		elif posmod(mark, 5) == 0:
			length = MEDIUM_LINE_LENGTH
		var x: float = sin((mark - _shown_value) * turn) * RADIUS
		var width: float = maxf(roundf(_facing(x) * unit), 1.0) / unit
		draw_rect(Rect2(roundf(x * unit) / unit, top, width, length), line_color)


## Draws the pointer, a thin line that reaches down over the top of the face.
func _draw_pointer(face_top: int) -> void:
	var line: Rect2 = Rect2(0, face_top - POINTER_ABOVE, 1, POINTER_ABOVE + POINTER_OVER)
	draw_rect(line.grow(1.0), OUTLINE)
	draw_rect(line, pointer_color)
#endregion
