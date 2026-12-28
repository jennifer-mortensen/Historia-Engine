// The shape of a CRT preset's picture: how big it is, how it's bent, and how far out of
// adjustment its geometry is. The CRT filter draws the picture with it, and the pointer map
// (see pointer_map.gdshader) finds what the mouse is pointing at with it, so the two always
// agree. Everything that moves the picture from moment to moment, such as breathing, is only
// in the filter: it's too slight to matter to the mouse.
//
// These uniforms are part of any shader that includes this. A preset sets the grouped ones.

#include "tube_shape.gdshaderinc"

// Set by GameView. Don't set these in a preset.
uniform vec2 game_size = vec2(384.0, 216.0);
// The Use TV Size setting: whether tv_size counts.
uniform bool use_tv_size = true;
// How far the picture bends at its edges, from CrtPresets.CURVATURE.
uniform vec2 curvature = vec2(0.0);

group_uniforms Screen;
// Bends the picture like a real tube: 1 is a real TV's amount (CrtPresets.CURVATURE),
// smaller is flatter. Never more than 1.
uniform float curvature_amount : hint_range(0.0, 1.0, 0.05) = 0.0;
// How much the screen curves top to bottom, as a share of how much it curves side to side.
// 1 is a round tube, curved both ways. 0 is a Trinitron's, shaped like a slice of a
// cylinder: flat top to bottom, so its sides come out straight and only its top and
// bottom bow.
uniform float vertical_curve : hint_range(0.0, 1.0, 0.05) = 1.0;
// A flat screen that looks faintly dished, like an FD Trinitron's: straight lines near the
// edges bow the other way from a curved tube's. A fraction of CrtPresets.CURVATURE. The
// middle of each edge stays put; the corners hide a sliver of the picture.
uniform float concave : hint_range(0.0, 0.5, 0.05) = 0.0;
// How big the TV is next to the biggest one, a 27" set, which fills the screen at 1. Only used
// while the Use TV Size setting is on. Like picture_size, it needs some horizontal softness
// below 1.
uniform float tv_size : hint_range(0.4, 1.0, 0.01) = 1.0;
// Leaves a thin black border round the picture, whatever size the TV is. Below 1 the
// game's pixels no longer land evenly on window pixels, so a preset that uses it needs
// some horizontal softness, or columns come out unevenly wide.
uniform float picture_size : hint_range(0.5, 1.0, 0.01) = 1.0;

group_uniforms Geometry;
// Lines brighter than the picture's average get a little wider and dimmer ones a little
// narrower, so edges beside a bright band bow outward and beside a dark one pinch in.
// How much a white line on a black screen widens (and a black line on white narrows).
uniform float bright_distortion : hint_range(0.0, 0.05, 0.001) = 0.0;
// One corner out of adjustment, pulled in by this many game pixels. It fades out well
// before the middle of the screen.
uniform float corner_warp : hint_range(0.0, 8.0, 0.1) = 0.0;
// Which corner: (-1, -1) top left, (1, -1) top right, (-1, 1) bottom left, (1, 1)
// bottom right.
uniform vec2 warp_corner = vec2(1.0, -1.0);
// Lines that aren't straight: the top few hook sideways, as on a worn set, and vertical
// lines below sway in a gentle S. The hook's size at the very top, in game pixels.
uniform float line_bend : hint_range(0.0, 8.0, 0.1) = 0.0;
// Off, the picture is enlarged a touch so its flaws never pull it in from the bezel: they
// move the picture inside a fixed outline. On, they move its edges too, as on flat sets,
// whose picture often sat visibly crooked inside the bezel, leaving a black border of
// uneven thickness.
uniform bool flaws_move_edges = false;
// The shape of each edge of the picture, in game pixels pulled inward (below 0, pushed
// out). A real set's edges are mostly straight lines leaning at slightly different angles,
// plus a gentle bow that rarely peaks in the middle; centred, symmetrical bumps look
// engineered. Each is: x, how far in the edge's first end is pulled (the top of a side,
// the left of the top or bottom); y, its other end; z, how far its bow pulls in beyond
// that straight line (below 0, bulges out); w, where along the edge the bow peaks, from
// -1 (first end) through 0 (middle) to 1 (other end). The middle of the picture follows
// smoothly between opposite edges.
uniform vec4 left_edge = vec4(0.0);
uniform vec4 right_edge = vec4(0.0);
uniform vec4 top_edge = vec4(0.0);
uniform vec4 bottom_edge = vec4(0.0);
// The beam doesn't sweep across each line evenly, so columns of the picture come out
// different widths. Flat tubes needed heavy correction for this: a simple curve fighting
// a less simple fault, so what's left over swings back and forth. Columns are widest in
// the middle, narrowest partway out, and wide again at the edges. How much wider the
// widest columns are than the narrowest (0.05 is about 5%); below 0 swaps wide and narrow.
// The edges stay put. Columns come out unevenly wide unless the preset has some
// horizontal softness.
uniform float linearity_wave : hint_range(-0.1, 0.1, 0.0005) = 0.0;
// Where the narrowest columns are, from the middle (0) to the edges (1).
uniform float wave_dip : hint_range(0.2, 0.8, 0.05) = 0.5;
// Moves the narrow columns further out on the right and further in on the left (below 0,
// the other way), by this fraction of the way to the edge, so the two sides don't mirror
// each other.
uniform float wave_skew : hint_range(-0.2, 0.2, 0.01) = 0.0;
// A lopsided linearity fault: columns get steadily wider from one side to the other. How
// much wider one at the right edge is than one at the left (0.05 is about 5%); below 0,
// the left is wider. Needs horizontal softness too.
uniform float side_stretch : hint_range(-0.1, 0.1, 0.0005) = 0.0;
// The same fault up and down: rows get steadily taller from the top to the bottom. How
// much taller one at the bottom is than one at the top (0.02 is about 2%); below 0, the
// top is taller. The top and bottom edges stay put.
uniform float vertical_stretch : hint_range(-0.05, 0.05, 0.001) = 0.0;

group_uniforms Signal;
// A weak sync signal: every few seconds on average, a band of lines jolts sideways by up
// to this many game pixels for a split second, then snaps back. Still the rest of the time.
uniform float line_jitter : hint_range(0.0, 1.0, 0.05) = 0.0;

group_uniforms;

// How far one edge (left_edge and the rest) is pulled in at a point along it, t, from -1 at
// its first end to 1 at its other, in game pixels: a straight line between its two ends,
// plus its bow. The bow rises from nothing at each end, leaving the corner at a slant
// rather than flat, to a smooth peak wherever its w puts it.
float edge_pull(vec4 edge, float t) {
	t = clamp(t, -1.0, 1.0);
	float line = mix(edge.x, edge.y, t * 0.5 + 0.5);
	float peak = clamp(edge.w, -0.95, 0.95);
	float towards_peak = t < peak ? (t + 1.0) / (peak + 1.0) : (1.0 - t) / (1.0 - peak);
	return line + edge.z * sin(towards_peak * PI * 0.5);
}

// The furthest an edge pulls in anywhere along it, in game pixels (0 if it only pushes out).
float most_pull(vec4 edge) {
	return max(max(edge.x, edge.y) + max(edge.z, 0.0), 0.0);
}

// How far out of shape the set's geometry is at a point on the picture (-1 to 1 across):
// an out-of-adjustment corner, bent lines, an uneven sweep and the shape of each edge.
// Returned in the same units, to add to it.
vec2 geometry_flaws(vec2 p) {
	vec2 game_pixel = 2.0 / game_size;
	vec2 offset = vec2(0.0);
	if (corner_warp > 0.0) {
		// Reading from further out near the corner pulls the picture in there.
		vec2 from_corner = p - warp_corner;
		float reach = exp(-1.5 * dot(from_corner, from_corner));
		offset += warp_corner * corner_warp * game_pixel * reach;
	}
	if (line_bend > 0.0) {
		// The hook fades out over the top tenth or so; the S runs the full height.
		float hook = exp(-8.0 * (p.y + 1.0));
		float sway = 0.3 * sin(p.y * 2.4 + 0.6);
		offset.x += line_bend * game_pixel.x * (hook + sway);
	}
	// Both are nothing at the left and right edges, so the picture never pulls in from the
	// bezel and needs no overscan margin. Reading from further apart squeezes columns
	// there, and from closer together stretches them.
	if (linearity_wave != 0.0) {
		// How far apart columns are read swings like a cosine: closest (widest) in the
		// middle, furthest (narrowest) at wave_dip, closest again at the edge. Each half
		// swing averages out, so the picture is back in place at the dip and the edge.
		// This is that swing added up; columns are read 1 - s to 1 + s apart.
		// Each side has its own dip. Both sides start at the same width in the middle, so
		// there's no seam there.
		float a = min(abs(p.x), 1.0);
		float s = linearity_wave * 0.5;
		float dip = clamp(wave_dip + wave_skew * sign(p.x), 0.1, 0.9);
		float swing = a < dip
			? -dip * sin(PI * a / dip)
			: (1.0 - dip) * sin(PI * (a - dip) / (1.0 - dip));
		offset.x += sign(p.x) * s / PI * swing;
	}
	if (left_edge != vec4(0.0) || right_edge != vec4(0.0)) {
		// Reading from further out pulls the picture in, so the left edge reads further
		// left and the right further right. Between them it blends evenly across.
		float left = edge_pull(left_edge, p.y);
		float right = edge_pull(right_edge, p.y);
		float across = clamp(p.x * 0.5 + 0.5, 0.0, 1.0);
		offset.x += game_pixel.x * mix(-left, right, across);
	}
	if (top_edge != vec4(0.0) || bottom_edge != vec4(0.0)) {
		float top = edge_pull(top_edge, p.x);
		float bottom = edge_pull(bottom_edge, p.x);
		float down = clamp(p.y * 0.5 + 0.5, 0.0, 1.0);
		offset.y += game_pixel.y * mix(-top, bottom, down);
	}
	if (side_stretch != 0.0) {
		// Reads columns 1 + s/2 apart at the left edge and 1 - s/2 at the right.
		offset.x += side_stretch / 4.0 * (1.0 - p.x * p.x);
	}
	if (vertical_stretch != 0.0) {
		// Reads rows 1 + v/2 apart at the top and 1 - v/2 at the bottom.
		offset.y += vertical_stretch / 4.0 * (1.0 - p.y * p.y);
	}
	return offset;
}

// The most the geometry flaws and the narrowing of dim lines can pull the picture in, in
// the same units. The picture is enlarged by this much first (overscan), so neither ever
// pulls it in from the bezel and leaves a gap there. None when flaws_move_edges is on: the
// gaps are wanted then.
vec2 flaw_margin() {
	if (flaws_move_edges) {
		return vec2(0.0);
	}
	vec2 game_pixel = 2.0 / game_size;
	// The hook and the S together never pass 1.3 times the bend.
	// Edges pushed out never leave a gap, so only pulling in needs a margin.
	vec2 edges = vec2(max(most_pull(left_edge), most_pull(right_edge)),
		max(most_pull(top_edge), most_pull(bottom_edge)));
	return corner_warp * game_pixel
		+ vec2((1.3 * line_bend + line_jitter) * game_pixel.x + bright_distortion, 0.0)
		+ edges * game_pixel;
}

// How much of the view the picture fills, from 0 to 1.
float picture_shrink() {
	return picture_size * (use_tv_size ? tv_size : 1.0);
}

// Which part of the game's picture (0 to 1 across, and past that outside it) shows at a point
// on the screen's face (-1 to 1 across).
vec2 picture_at(vec2 on_screen) {
	vec2 p = on_screen * (1.0 - flaw_margin()) + geometry_flaws(on_screen);
	// The bend: pushes points outward more the further they are from the centre, so a
	// little is hidden along every edge and most in the corners.
	vec2 c = bend(p, curvature * curvature_amount, vertical_curve);
	if (concave > 0.0) {
		// Read further in towards the corners and a touch further out in the middle, with
		// the middle of each edge exactly in place. Never reads past the picture's edge.
		c *= 1.0 - curvature * concave * (dot(p, p) - 1.0);
	}
	return c * 0.5 + 0.5;
}
