shader_type canvas_item;
// The CRT filter. GameView draws the game's small picture scaled up to fill the window
// and uses this as its material, so it runs once per window pixel and can draw details
// finer than one game pixel, such as thin scanlines and phosphor stripes.
//
// Each preset is a ShaderMaterial in this folder (CrtPresets lists them). Tune a preset
// by opening its .tres and changing the values under its groups. Distances are in game
// pixels unless they say otherwise.
//
// Colours are blended in a rough linear space (squared on the way in, square-rooted on
// the way out), so glow and scanlines brighten and darken the way light does.

// Set by GameView. Don't set these in a preset.
#include "tube_shape.gdshaderinc"

uniform vec2 game_size = vec2(384.0, 216.0);
// How many window pixels one game pixel covers.
uniform float view_scale = 1.0;
// The Use TV Size setting: whether tv_size counts.
uniform bool use_tv_size = true;
// How far the picture bends at its edges, from CrtPresets.CURVATURE.
uniform vec2 curvature = vec2(0.0);
// From CrtPresets.CORNER_RADIUS.
uniform float corner_radius = 0.0;
// The game's picture as it reaches the tube: through the set's colour decoder (see
// decoder.gdshader) when the preset uses it, or the game's own picture otherwise. This is
// what the filter draws, never TEXTURE.
uniform sampler2D signal_texture : filter_linear, repeat_disable;
// The TV's Contrast control: multiplies the picture's light. See TvControls.
uniform float contrast = 1.0;
// The TV's Color Temp control: multiplies red, green and blue light. See ColorTemps.
uniform vec3 color_temp = vec3(1.0);
// The game's picture blurred by glow_radius (see glow_blur.gdshader), stored as square
// roots. Black, so no haze, when GameView hasn't set it.
uniform sampler2D glow_texture : hint_default_black, filter_linear, repeat_disable;
// The haze spread right across the screen (see glass_scatter.gdshader), as square roots.
uniform sampler2D scatter_texture : hint_default_black, filter_linear, repeat_disable;
// One pixel: how bright the whole picture is, eased over time (see breathing.gdshader),
// as a square root.
uniform sampler2D breathing_texture : hint_default_black, filter_nearest, repeat_disable;
// A column: how strained the set's voltage is at each row, built up down the frame (see
// scan_sag.gdshader), from 0 to 1.
uniform sampler2D sag_texture : hint_default_black, filter_linear, repeat_disable;
// The game's own picture, before the decoder. Only the teeth on colour edges read it.
uniform sampler2D game_picture : hint_default_black, filter_nearest, repeat_disable;
// How far down the picture the world's origin is, in game pixels. The teeth are counted from
// there, so they scroll with the world. Fixed to the screen, they'd flicker as it scrolls.
uniform int world_top = 0;

group_uniforms Scanlines;
// How dark the gaps between lines get. 0 means no scanlines.
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.5;
// How tall each line's beam is, in rows. Small is crisp, large is blurry.
uniform float scanline_width : hint_range(0.1, 0.6) = 0.25;
// How much thicker bright lines get than dark ones.
uniform float bright_line_widen : hint_range(0.0, 1.0) = 0.0;

group_uniforms Beam;
// 0 keeps game pixels sharp side to side; 1 blends them smoothly.
uniform float horizontal_softness : hint_range(0.0, 1.0) = 0.0;
// The same, between rows.
uniform float vertical_softness : hint_range(0.0, 1.0) = 0.0;
// Extra softness towards the corners: a real tube is sharpest in the middle. Added to
// both softnesses, in full at the corners.
uniform float edge_softness : hint_range(0.0, 1.0, 0.01) = 0.0;
// Red and blue drift out of line with green towards the edges, by this many game pixels
// at the corners: the three beams never quite meet away from the middle.
uniform float convergence : hint_range(0.0, 2.0, 0.05) = 0.0;
// Crisper edges along each line, like the sharpness control and velocity modulation of
// late sets (Sony's especially), which sped the beam up and slowed it down at edges.
// Every edge gets a thin bright rim on its light side and a dark one on its dark side,
// which also wins back crispness lost to horizontal softness. 0 is off.
uniform float sharpness : hint_range(0.0, 1.0, 0.05) = 0.0;

group_uniforms Phosphor_Mask;
// The pattern of red, green and blue dots. Left off while a game pixel covers fewer than
// 3 window pixels (counting picture_size and tv_size), where it can't be drawn finely enough
// and only makes stripes. Aperture Grille is tall, unbroken stripes of red, green and blue with
// a dark gap after each set, like the grille of fine wires in a Trinitron-style tube.
uniform int mask_type : hint_enum("None", "Fine Stripes", "Slot Mask", "Coarse Dots", "Aperture Grille") = 0;
uniform float mask_strength : hint_range(0.0, 1.0) = 0.0;
// Bright phosphors glow past the mask's gaps, so the pattern fades on bright colours (such
// as white text) and shows most in mid-tones. How much of it is gone at full white.
uniform float mask_highlight_fade : hint_range(0.0, 1.0, 0.05) = 0.7;
// An aperture grille is held steady by two thin wires stretched across it, which show as
// faint dark lines about a third of the way down and up. How dark they are (0 is none).
// They're part of the tube, so they stay put while the picture moves.
uniform float grille_wires : hint_range(0.0, 0.5, 0.01) = 0.0;
// How wide one set of red, green and blue is, in game pixels, so the mask keeps a real
// tube's size at any window size: fine on a studio monitor, coarse on a small cheap set.
// Each stripe is a whole number of window pixels, and never less than one, so a fine
// mask can only be as fine as the window allows. 0 is always the finest.
uniform float mask_pitch : hint_range(0.0, 2.0, 0.05) = 0.0;

group_uniforms Glow;
// Light scattering in the screen's glass: a faint, wide haze, so dark areas beside
// bright ones turn dark grey.
uniform float glow : hint_range(0.0, 0.5) = 0.0;
// How far the haze reaches. GameView reads this and blurs the picture that far.
uniform float glow_radius : hint_range(2.0, 24.0) = 10.0;
// Light scattering right across the glass: the brighter the whole picture, the more
// every dark area lifts, even far from anything bright.
uniform float glass_scatter : hint_range(0.0, 0.1, 0.001) = 0.0;
// Bright areas swell into their surroundings.
uniform float bloom : hint_range(0.0, 2.0) = 0.0;
// How far they swell.
uniform float bloom_radius : hint_range(0.5, 6.0) = 2.0;
// How bright a colour must be before it blooms.
uniform float bloom_threshold : hint_range(0.0, 1.0) = 0.5;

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
// How round the picture's corners are: 0 is square, 1 is CrtPresets.CORNER_RADIUS (the
// most, so the curvature guide always shows the worst case). Older tubes are rounder;
// later, flatter ones squarer.
uniform float corner_roundness : hint_range(0.0, 1.0, 0.05) = 0.0;
// Darkens towards the edges.
uniform float vignette : hint_range(0.0, 1.0) = 0.0;
// How grey black is: the unlit glass, the room's light on it, and a brightness knob set
// a little high. Only on the screen, not the black border round a smaller picture.
uniform float glass_level : hint_range(0.0, 0.15, 0.005) = 0.0;
// The set's brightness. 1 is the game's own: the scanlines and mask already give back
// the light they take away.
uniform float brightness : hint_range(0.5, 2.0, 0.01) = 1.0;
// A CRT's response is steeper than a modern screen's, so mid-tones come out darker and
// colours richer, while black and white stay where they are. 1 is the game's own;
// about 1.1 is a real tube's.
uniform float gamma : hint_range(0.8, 1.5, 0.01) = 1.0;
// The set's colour knob: how strong colours are. 1 is the game's own; higher is more
// vivid, like the bright picture modes of later sets. Too high and strong colours flatten
// into solid patches.
uniform float saturation : hint_range(0.5, 1.5, 0.01) = 1.0;
// Bright colours ease into full brightness instead of hitting a hard ceiling, like
// phosphors nearing their limit. How far below full brightness the easing starts (0 is
// off: a hard ceiling).
uniform float highlight_rolloff : hint_range(0.0, 0.6, 0.01) = 0.0;
// The set caps the power to the tube, so a mostly bright screen is dimmer than a small
// bright spot on a dark one. How much dimmer a fully white screen gets (0.2 is 20%).
// Eased in and out with the breathing.
uniform float brightness_limit : hint_range(0.0, 0.5, 0.01) = 0.0;
// The colour of white, in kelvin. 6500 is a modern screen's (and the game's own); many
// consumer sets, Japanese ones especially, ran a cooler, bluish 9300. Brightness stays
// the same; only the colour of white changes.
uniform float white_point : hint_range(5000.0, 10000.0, 100.0) = 6500.0;
// Leans white a little towards red, on top of white_point and the Color Temp control. How
// much more red light it gets (0.03 is 3%).
uniform float white_red : hint_range(0.0, 0.1, 0.01) = 0.0;

// Light from the screen on the frame around it, so the picture doesn't end in a hard step to
// black. How bright it starts, next to the glass beside it (1 is just as bright). GameView
// reads this and draws the glow with edge_glow.gdshader; this shader doesn't use it itself.
uniform float edge_glow : hint_range(0.0, 1.0, 0.05) = 0.0;

// The picture dims over its last few game pixels, where the glass meets the frame, instead of
// stopping dead. How many. 0 is a sharp edge.
uniform float edge_fade : hint_range(0.0, 6.0, 0.25) = 0.0;

// The TV's red power light, below the picture: how bright it is. PowerLight draws it, outside
// the picture, where there's room. 0 is off.
uniform float power_light : hint_range(0.0, 1.0, 0.05) = 0.0;

group_uniforms Geometry;
// The picture grows a little when the screen is bright, easing in and out: the set's
// power sags under the load. How much bigger a fully white screen gets (0.01 is 1%).
uniform float breathing : hint_range(0.0, 0.05, 0.001) = 0.0;
// Lines brighter than the picture's average get a little wider and dimmer ones a little
// narrower, so edges beside a bright band bow outward and beside a dark one pinch in.
// How much a white line on a black screen widens (and a black line on white narrows).
uniform float bright_distortion : hint_range(0.0, 0.05, 0.001) = 0.0;
// The set's voltage sags as the beam draws bright lines, and only recovers slowly, so on a
// bright picture the lines get wider towards the bottom of the screen. How much wider the
// bottom gets on a white screen (0.01 is 1%). Lines only ever widen, so the outline stays.
uniform float scan_sag : hint_range(0.0, 0.05, 0.001) = 0.0;
// How long the voltage takes to recover, in picture heights of scanning. Longer lets the
// strain from the top reach further down. GameView reads this.
uniform float scan_sag_recovery : hint_range(0.1, 2.0, 0.05) = 0.5;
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
// Red and blue slide apart sideways, by this many game pixels.
uniform float colour_fringing : hint_range(0.0, 1.0) = 0.0;
// A faint copy of the picture trailing to the right.
// Very faint values already show: on black, 0.01 reads as about 10% grey.
uniform float ghosting : hint_range(0.0, 0.5, 0.001) = 0.0;
// How far right the copy sits, in game pixels.
uniform float ghost_offset : hint_range(0.0, 6.0, 0.05) = 2.5;
// RF grain over the picture: how far each speck strays from the true brightness.
uniform float noise : hint_range(0.0, 0.2, 0.005) = 0.0;
// Coloured speckle in strong colours, most in reds and magentas; greys get none. Coarser
// than the brightness grain, and drifts at the same speed.
uniform float colour_noise : hint_range(0.0, 0.5, 0.005) = 0.0;
// How many new grain patterns a second. Each fades into the next. Low drifts; high
// fizzes like snow.
uniform float noise_speed : hint_range(1.0, 60.0, 1.0) = 8.0;
// The whole picture slowly brightens and dims. Kept slow: never fast flashing.
uniform float flicker : hint_range(0.0, 0.1) = 0.0;
// A wide, faint dark band rolling slowly up the picture: mains hum leaking into the
// signal. How much it darkens at its middle (0.05 is 5%).
uniform float hum_bar : hint_range(0.0, 0.2, 0.005) = 0.0;
// How many seconds the band takes to roll up the whole picture. On a real set it's the
// gap between the mains and the picture's timing, about 16 seconds.
uniform float hum_period : hint_range(4.0, 40.0, 1.0) = 16.0;
// A weak sync signal: every few seconds on average, a band of lines jolts sideways by up
// to this many game pixels for a split second, then snaps back. Still the rest of the time.
uniform float line_jitter : hint_range(0.0, 1.0, 0.05) = 0.0;
// Fine teeth down the upright edges between two strong colours, as on the NES's composite. Over
// three lines the edge steps from a little left to a little right, then snaps back, because
// the NES's colour signal shifts by a third of a cycle on each line. How far the edge moves
// each way, in game pixels. The teeth hold still.
uniform float edge_sawtooth : hint_range(0.0, 1.0, 0.05) = 0.0;

group_uniforms Decoder;
// The set's colour decoder, drawn before the tube by decoder.gdshader. GameView reads
// these and passes them on; this shader doesn't use them itself.
// How far colour smears sideways, in game pixels, as on composite and RF: colours bleed
// past their edges while the edges in brightness stay sharp.
uniform float colour_blur : hint_range(0.0, 8.0, 0.1) = 0.0;
// The set's hue, in degrees round the colour wheel. Below 0, reds lean orange and faces go
// golden; above 0, reds lean pink and faces go purplish.
uniform float hue : hint_range(-20.0, 20.0, 0.5) = 0.0;
// Boosts the red-minus-brightness signal (R-Y), as Sony's decoders did: reds, oranges and
// skin tones get redder, and greys stay grey. How much stronger it gets (0.15 is 15%).
uniform float red_push : hint_range(0.0, 0.5, 0.01) = 0.0;
group_uniforms;

// One game pixel, in linear colour.
vec3 fetch(sampler2D tex, vec2 pixel) {
	ivec2 p = ivec2(clamp(pixel, vec2(0.0), game_size - 1.0));
	vec3 c = texelFetch(tex, p, 0).rgb;
	return c * c;
}

// The colour at a point in game pixels (pixel centres sit at .5), blended with its
// neighbours as much as soft says, across and down: none at 0, smoothly at 1.
vec3 beam(sampler2D tex, vec2 point, vec2 soft) {
	vec2 q = point - 0.5;
	vec2 base = floor(q);
	soft = max(soft, vec2(0.001));
	vec2 t = smoothstep(0.5 - soft * 0.5, 0.5 + soft * 0.5, fract(q));
	vec3 top = mix(fetch(tex, base), fetch(tex, base + vec2(1.0, 0.0)), t.x);
	vec3 bottom = mix(fetch(tex, base + vec2(0.0, 1.0)), fetch(tex, base + vec2(1.0, 1.0)), t.x);
	return mix(top, bottom, t.y);
}

// The colour at a point, with red and blue pulled out of line with green: red by
// misalign, blue the opposite way.
vec3 signal(sampler2D tex, vec2 point, vec2 soft, vec2 misalign) {
	if (misalign == vec2(0.0)) {
		return beam(tex, point, soft);
	}
	return vec3(beam(tex, point + misalign, soft).r, beam(tex, point, soft).g,
		beam(tex, point - misalign, soft).b);
}

// How bright a row of the picture is, from 0 to 1, read from the glass scatter's blurred
// copy. v is the row, from 0 at the top to 1 at the bottom.
float row_brightness(float v) {
	float sum = 0.0;
	for (int i = 0; i < 8; i++) {
		vec3 c = texture(scatter_texture, vec2((float(i) + 0.5) / 8.0, v)).rgb;
		sum += dot(c * c, vec3(0.299, 0.587, 0.114));
	}
	return sum / 8.0;
}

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

// A soft blur around a point, out to radius: samples spread evenly over a disc in a
// spiral, weighted so they fade smoothly towards the edge (no rings). Uses the texture's
// own smooth filtering, which GameView turns on while a filter is in use. Only good for a
// small radius (bloom): over a wide one the samples are too far apart and the result goes
// streaky, which is why the glow is blurred beforehand instead.
vec3 diffuse(sampler2D tex, vec2 point, float radius, int samples) {
	vec3 sum = vec3(0.0);
	float total = 0.0;
	for (int i = 0; i < samples; i++) {
		float r = sqrt((float(i) + 0.5) / float(samples));
		float angle = float(i) * 2.39996; // The golden angle, so samples never line up.
		float weight = exp(-3.0 * r * r);
		vec3 c = texture(tex, (point + vec2(cos(angle), sin(angle)) * r * radius) / game_size).rgb;
		sum += c * c * weight;
		total += weight;
	}
	return sum / total;
}

// How much of a scanline's beam lights a window pixel at row offset f from the row's
// centre. Averaged over three points in the window pixel, so thin lines don't shimmer.
// scale is how many window pixels one game pixel covers on screen.
float scanline(float f, float width, float scale) {
	float spread = 1.0 / (3.0 * scale);
	float sum = 0.0;
	for (int i = -1; i <= 1; i++) {
		float d = f + float(i) * spread;
		d -= round(d); // The next row's beam, where it's nearer.
		sum += exp(-0.5 * d * d / (width * width));
	}
	return sum / 3.0;
}

// How much of a row a scanline's beam lights on average, at this width: what the
// scanlines take away, so it can be given back exactly. (The area under the beam's
// curve, out to half a row each side; erf is approximated.)
float scanline_coverage(float width) {
	float x = 0.5 / (1.41421 * width);
	float x2 = x * x;
	float e = sqrt(1.0 - exp(-x2 * (1.27324 + 0.147 * x2) / (1.0 + 0.147 * x2)));
	return width * 2.50663 * e;
}

// Leaves each channel alone up to knee, then eases it towards 1 instead of clipping it
// there. Smooth where it starts, and never quite reaches 1.
vec3 soft_ceiling(vec3 c, float knee) {
	vec3 over = max(c - knee, vec3(0.0)) / (1.0 - knee);
	vec3 eased = knee + (1.0 - knee) * (1.0 - exp(-over));
	return mix(c, eased, step(vec3(knee), c));
}

// White at a colour temperature, in linear sRGB, before balancing against the game's own
// white. Follows the CIE daylight curve, which is good from 4000 to 25000 kelvin.
vec3 daylight_white(float kelvin) {
	float t = 1000.0 / kelvin;
	float x = kelvin <= 7000.0
		? ((-4.6070 * t + 2.9678) * t + 0.09911) * t + 0.244063
		: ((-2.0064 * t + 1.9018) * t + 0.24748) * t + 0.237040;
	float y = (-3.0 * x + 2.870) * x - 0.275;
	vec3 xyz = vec3(x / y, 1.0, (1.0 - x - y) / y);
	return mat3(vec3(3.2406, -0.9689, 0.0557), vec3(-1.5372, 1.8758, -0.2040),
		vec3(-0.4986, 0.0415, 1.0570)) * xyz;
}

// What to multiply colours by to show white at white_point. Balanced so brightness stays
// the same: only the colour of white changes. The brightest spots can then go a touch
// past full in blue (cool) or red (warm), which highlight_rolloff eases.
vec3 white_tint() {
	vec3 white = daylight_white(white_point) / daylight_white(6504.0);
	white.r *= 1.0 + white_red;
	return white / dot(white, vec3(0.2126, 0.7152, 0.0722));
}

// Red, green and blue dots for a window pixel. scale is how many window pixels one game
// pixel covers on screen.
vec3 phosphor_mask(vec2 window_pixel, float scale) {
	float dark = 1.0 - mask_strength;
	float channel;
	float row_dim = 1.0;
	// How many mask pixels one set of stripes or dots takes up, gap included.
	float period = mask_type == 4 ? 4.0 : 3.0;
	// How many window pixels wide each mask pixel is, to keep the set's mask_pitch.
	float stripe = max(1.0, round(mask_pitch * scale / period));
	vec2 p = floor(window_pixel / stripe);
	if (mask_type == 4) {
		// Red, green, blue, then a gap (channel 3, which lights nothing), unbroken top to
		// bottom.
		channel = mod(p.x, 4.0);
	} else if (mask_type == 1) {
		channel = mod(p.x, 3.0);
	} else if (mask_type == 2) {
		channel = mod(p.x, 3.0);
		// Each slot is cut every 4 rows, staggered between neighbouring slots.
		float slot = floor(p.x / 3.0);
		if (mod(p.y + mod(slot, 2.0) * 2.0, 4.0) < 1.0) {
			row_dim = dark;
		}
	} else {
		channel = mod(floor(p.x / 2.0) + floor(p.y / 2.0), 3.0);
	}
	// 1 for the lit channel, 0 for the others; all 0 in an aperture grille's gap.
	vec3 lit = 1.0 - min(abs(vec3(channel) - vec3(0.0, 1.0, 2.0)), vec3(1.0));
	vec3 mask = mix(vec3(dark), vec3(1.0), lit);
	// Scale up so the average brightness stays the same. Each channel is lit in one pixel
	// of every period and dark in the rest.
	float average = (1.0 + (period - 1.0) * dark) / period;
	return mask * row_dim / average;
}

// A random value from -0.5 to 0.5 for a grain cell and frame.
float rf_speck(vec2 pixel, float frame) {
	vec2 seed = pixel + frame * vec2(17.0, 31.0);
	return fract(sin(dot(seed, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
}

// RF grain at a point on the picture, from -0.5 to 0.5. It's sized to the picture rather
// than the window, so it shows at any size: specks width game pixels wide and a scanline
// tall, blending into each other along the line in short streaks, the way a weak aerial
// signal does. A new pattern comes noise_speed times a second, each fading into the next,
// so it drifts rather than fizzing like snow. Each seed gives a pattern of its own.
float grain_at(vec2 point, float width, float seed) {
	float along = point.x / width;
	vec2 cell = vec2(floor(along), floor(point.y)) + seed * vec2(397.0, 211.0);
	vec2 right = cell + vec2(1.0, 0.0);
	float blend = smoothstep(0.0, 1.0, fract(along));
	float time = TIME * noise_speed;
	float frame = floor(time);
	float now = mix(rf_speck(cell, frame), rf_speck(right, frame), blend);
	float next = mix(rf_speck(cell, frame + 1.0), rf_speck(right, frame + 1.0), blend);
	return mix(now, next, smoothstep(0.0, 1.0, fract(time)));
}

// How far sideways a line of the picture sits from a weak sync signal, in game pixels.
// Still nearly all the time; every few seconds on average, a band of lines jolts sideways
// together for a split second and snaps back, like a small tear. (Lines shuddering each
// on their own, or a wave running through them, read as heat haze or water instead.)
float sync_wobble(float row) {
	// Time in half-second slots; about one slot in ten has a jolt.
	float slot_time = TIME * 2.0;
	float slot = floor(slot_time);
	if (rf_speck(vec2(slot, 7.0), 0.0) < 0.4) {
		return 0.0;
	}
	// Snaps over in a frame or two, holds briefly, eases back: about a fifth of a second.
	float t = fract(slot_time);
	float envelope = smoothstep(0.0, 0.04, t) * (1.0 - smoothstep(0.2, 0.45, t));
	// A band somewhere on the picture, 20 to 80 lines tall, its edges slanting a little.
	float centre = (rf_speck(vec2(slot, 11.0), 0.0) + 0.5) * game_size.y;
	float half_height = mix(10.0, 40.0, rf_speck(vec2(slot, 13.0), 0.0) + 0.5);
	float band = 1.0 - smoothstep(half_height * 0.6, half_height, abs(row - centre));
	// Left or right, by between half and all of line_jitter.
	float shift = 2.0 * rf_speck(vec2(slot, 17.0), 0.0);
	shift = sign(shift) * mix(0.5, 1.0, abs(shift));
	return line_jitter * envelope * band * shift;
}


// Brightness (Y) and colour (I and Q) the way an NTSC signal carries them, and back.
vec3 rgb_to_yiq(vec3 c) {
	return vec3(
		dot(c, vec3(0.299, 0.587, 0.114)),
		dot(c, vec3(0.596, -0.274, -0.322)),
		dot(c, vec3(0.211, -0.523, 0.312)));
}


vec3 yiq_to_rgb(vec3 c) {
	return vec3(
		c.x + 0.956 * c.y + 0.621 * c.z,
		c.x - 0.272 * c.y - 0.647 * c.z,
		c.x - 1.106 * c.y + 1.703 * c.z);
}


// How wide the colour on each side of an edge must be for it to get teeth, in game pixels.
// Wider than a letter, so text stays clean.
const int BROAD = 8;
// The edge must also be taller than this, in game pixels, so a menu's sliders stay clean. They're
// 8 pixels tall (SliderControl.BAR_HEIGHT).
const int TALL = 8;

// The game's own colour at a pixel, as stored.
vec3 game_colour(ivec2 pixel) {
	return texelFetch(game_picture, clamp(pixel, ivec2(0), ivec2(game_size) - 1), 0).rgb;
}


// How far to the side to read the picture at a point, in game pixels, to give the upright edge
// near it its tooth. 0 away from edges. Similar colours get none, so textures such as grass
// stay clean. Nor does anything with black in it, or every outline would get teeth. Both sides
// must be broad, even areas, so text and fine detail get none either.
float tooth_at(vec2 point) {
	ivec2 pixel = ivec2(floor(point));
	// The colours a few pixels either side: if they're alike, there's no edge near.
	vec3 left = game_colour(pixel - ivec2(4, 0));
	vec3 right = game_colour(pixel + ivec2(4, 0));
	vec2 left_iq = rgb_to_yiq(left).yz;
	vec2 right_iq = rgb_to_yiq(right).yz;
	float darkest = min(max(left.r, max(left.g, left.b)), max(right.r, max(right.g, right.b)));
	float strength = smoothstep(0.15, 0.4, distance(left_iq, right_iq)) * smoothstep(0.1, 0.3, darkest);
	if (strength == 0.0) {
		return 0.0;
	}
	// The first pixel of the right side.
	int start = pixel.x + 4;
	for (int x = pixel.x - 3; x < pixel.x + 4; x++) {
		vec2 iq = rgb_to_yiq(game_colour(ivec2(x, pixel.y))).yz;
		if (distance(iq, right_iq) < distance(iq, left_iq)) {
			start = x;
			break;
		}
	}
	for (int i = 0; i < BROAD; i++) {
		vec3 on_left = game_colour(ivec2(start - 1 - i, pixel.y));
		vec3 on_right = game_colour(ivec2(start + i, pixel.y));
		if (distance(rgb_to_yiq(on_left).yz, left_iq) > 0.15
				|| distance(rgb_to_yiq(on_right).yz, right_iq) > 0.15
				|| max(on_left.r, max(on_left.g, on_left.b)) < 0.1
				|| max(on_right.r, max(on_right.g, on_right.b)) < 0.1) {
			return 0.0;
		}
	}
	// The same two colours must meet further up or down too.
	bool is_tall = false;
	for (int side = -1; side <= 1; side += 2) {
		vec3 on_left = game_colour(ivec2(start - 2, pixel.y + side * TALL));
		vec3 on_right = game_colour(ivec2(start + 1, pixel.y + side * TALL));
		is_tall = is_tall || (distance(rgb_to_yiq(on_left).yz, left_iq) < 0.15
				&& distance(rgb_to_yiq(on_right).yz, right_iq) < 0.15);
	}
	if (!is_tall) {
		return 0.0;
	}
	// Nor under the TV's own display, where the signal's alpha is below 1.
	for (int x = start - 2; x < start + 2; x++) {
		if (texelFetch(signal_texture, clamp(ivec2(x, pixel.y), ivec2(0), ivec2(game_size) - 1), 0).a < 1.0) {
			return 0.0;
		}
	}
	// Which line of its tooth this is: 0, 1 or 2, also above the world's origin.
	int line = ((pixel.y - world_top) % 3 + 3) % 3;
	// The whole edge moves, blur and all, and the picture eases back into place beside it.
	float near = 1.0 - smoothstep(1.0, 3.5, abs(point.x - float(start)));
	return float(line - 1) * edge_sawtooth * strength * near;
}


void fragment() {
	// How much of the view the picture fills.
	float shrink = picture_size * (use_tv_size ? tv_size : 1.0);
	// Where on the screen's face this window pixel is, from -1 to 1 across it. A smaller
	// picture makes each window pixel reach further across it, and past its edges. The
	// rounded corners are cut here: they're the set's bezel, which never moves.
	vec2 bezel = (UV * 2.0 - 1.0) / shrink;
	// How many window pixels one game pixel covers on screen.
	float scale = view_scale * shrink;

	// Where on the picture it shows, once the picture has breathed, bowed and warped.
	vec2 on_picture = bezel;
	float level = 0.0;
	if (breathing > 0.0 || bright_distortion > 0.0 || brightness_limit > 0.0) {
		float eased = texelFetch(breathing_texture, ivec2(0), 0).r;
		level = eased * eased;
	}
	if (breathing > 0.0) {
		on_picture /= 1.0 + breathing * level;
	}
	if (bright_distortion > 0.0) {
		// Lines brighter than the average widen and dimmer ones narrow, such as a mostly
		// black dialogue box under a bright scene. The overscan margin covers the
		// narrowing, so it never pulls the picture in from the bezel.
		float row = row_brightness(on_picture.y * 0.5 + 0.5);
		on_picture.x /= 1.0 + bright_distortion * (row - level);
	}
	if (scan_sag > 0.0) {
		float strain = texture(sag_texture, vec2(0.5, clamp(on_picture.y * 0.5 + 0.5, 0.0, 1.0))).r;
		on_picture.x /= 1.0 + scan_sag * strain;
	}
	on_picture = on_picture * (1.0 - flaw_margin()) + geometry_flaws(on_picture);

	// The bend: pushes points outward more the further they are from the centre, so a
	// little is hidden along every edge and most in the corners.
	vec2 c = bend(on_picture, curvature * curvature_amount, vertical_curve);
	if (concave > 0.0) {
		// Read further in towards the corners and a touch further out in the middle, with
		// the middle of each edge exactly in place. Never reads past the picture's edge.
		c *= 1.0 - curvature * concave * (dot(on_picture, on_picture) - 1.0);
	}
	vec2 uv = c * 0.5 + 0.5;
	vec2 point = uv * game_size;
	if (line_jitter > 0.0) {
		// The overscan margin covers the wobble, so it never pulls lines off the bezel.
		point.x += sync_wobble(floor(point.y));
	}
	if (edge_sawtooth > 0.0) {
		point.x += tooth_at(point);
	}

	// What's hidden: past the bent edge, and outside the rounded corners. Both fade over
	// about one window pixel, so the edge is smooth. The edge comes from the undistorted
	// picture, so it's always the same symmetrical shape, like a fixed bezel: breathing,
	// bowing and warping move the picture inside it, never the outline. The picture is
	// enlarged a touch first (see flaw_margin), so they never pull it in from the edge.
	vec2 outline = bend(bezel, curvature * curvature_amount, vertical_curve);
	vec2 outline_point = (outline * 0.5 + 0.5) * game_size;
	vec2 to_edge = min(outline_point, game_size - outline_point);
	float shown = clamp(min(to_edge.x, to_edge.y) * scale + 0.5, 0.0, 1.0);
	// How far inside the outline this is, in game pixels.
	float inside = min(to_edge.x, to_edge.y);
	if (flaws_move_edges) {
		// The picture's own edges, where the flaws have moved them: anywhere they've
		// pulled in from the bezel is black.
		vec2 to_picture_edge = min(point, game_size - point);
		shown *= clamp(min(to_picture_edge.x, to_picture_edge.y) * scale + 0.5, 0.0, 1.0);
		inside = min(inside, min(to_picture_edge.x, to_picture_edge.y));
	}
	if (corner_roundness > 0.0) {
		float d = rounded_box(bezel * game_size * 0.5, game_size * 0.5, corner_radius * corner_roundness);
		shown *= clamp(-d * scale + 0.5, 0.0, 1.0);
		inside = min(inside, -d);
	}
	if (edge_fade > 0.0) {
		shown *= smoothstep(0.0, edge_fade, inside);
	}

	// From 0 in the middle to 1 in the corners.
	float edge = clamp(dot(bezel, bezel) * 0.5, 0.0, 1.0);
	// Never sharper than one window pixel: a harder step lands between window pixels
	// wherever the picture is bent or shifted, as jagged edges (and, with convergence error,
	// broken coloured dashes along the gaps between lines). Where game pixels line up with
	// window pixels, a window pixel's worth changes nothing.
	vec2 soft = clamp(max(vec2(horizontal_softness, vertical_softness) + edge_softness * edge,
		vec2(1.0 / scale)), 0.0, 1.0);
	// Fringing is the same everywhere; convergence error grows towards the edges.
	vec2 misalign = vec2(colour_fringing, 0.0) + convergence * bezel * sqrt(edge);
	vec3 colour = signal(signal_texture, point, soft, misalign);
	if (sharpness > 0.0) {
		// Compared with the average half a game pixel either side: on flat colour that's
		// the same, so nothing changes; at an edge the difference pushes the bright side
		// brighter and the dark side darker, in rims half a game pixel wide.
		vec3 left = signal(signal_texture, point - vec2(0.5, 0.0), soft, misalign);
		vec3 right = signal(signal_texture, point + vec2(0.5, 0.0), soft, misalign);
		colour = max(colour + sharpness * (colour - 0.5 * (left + right)), vec3(0.0));
	}
	if (ghosting > 0.0) {
		colour += beam(signal_texture, point - vec2(ghost_offset, 0.0), soft) * ghosting;
	}
	if (bloom > 0.0) {
		vec3 swell = diffuse(signal_texture, point, bloom_radius, 12);
		colour += max(swell - bloom_threshold, vec3(0.0)) * bloom;
	}
	if (saturation != 1.0) {
		// On the signal, before the scanlines and mask, so it doesn't deepen the mask's
		// own coloured stripes.
		float grey = dot(colour, vec3(0.2126, 0.7152, 0.0722));
		colour = max(mix(vec3(grey), colour, saturation), vec3(0.0));
	}

	if (scanline_strength > 0.0) {
		float lum = clamp(dot(colour, vec3(0.299, 0.587, 0.114)), 0.0, 1.0);
		float width = scanline_width * (1.0 + bright_line_widen * lum);
		// The light the gaps lose goes into the line itself, so the average brightness
		// stays the game's, however thick the line. A thicker bright line spreads its
		// light more; it doesn't get brighter.
		vec3 lines = vec3(scanline(fract(point.y) - 0.5, width, scale));
		if (misalign.y != 0.0) {
			// Red and blue beams that land off target draw their whole lines off target,
			// not just their picture, so each colour's lines shift with it. Otherwise they'd
			// change rows away from the gap between lines, as broken coloured dashes.
			lines.r = scanline(fract(point.y + misalign.y) - 0.5, width, scale);
			lines.b = scanline(fract(point.y - misalign.y) - 0.5, width, scale);
		}
		colour *= mix(vec3(1.0), lines / scanline_coverage(width), scanline_strength);
	}
	// Scattered light leaves the spot it came from, so it's taken away there before the
	// haze spreads it: the glow and scatter move light around rather than adding it.
	colour *= 1.0 - glow - glass_scatter;
	// By the picture's own scale: a smaller picture has smaller game pixels.
	vec3 mask = vec3(1.0); // What the mask multiplies this window pixel's light by.
	if (mask_type > 0 && scale >= 3.0) {
		float lit = clamp(dot(colour, vec3(0.299, 0.587, 0.114)), 0.0, 1.0);
		mask = mix(vec3(1.0), phosphor_mask(FRAGCOORD.xy, scale), 1.0 - mask_highlight_fade * lit);
		colour *= mask;
	}
	// The haze comes after the scanlines and mask: it's light scattering in the glass in
	// front of them, so it fills the gaps between lines instead of being striped by them.
	if (glow > 0.0) {
		vec3 haze = texture(glow_texture, uv).rgb;
		colour += haze * haze * glow;
	}
	if (glass_scatter > 0.0) {
		vec3 scatter = texture(scatter_texture, uv).rgb;
		colour += scatter * scatter * glass_scatter;
	}
	if (vignette > 0.0) {
		float v = 16.0 * uv.x * uv.y * (1.0 - uv.x) * (1.0 - uv.y);
		colour *= mix(1.0, pow(clamp(v, 0.0, 1.0), 0.25), vignette);
	}
	colour *= brightness * (1.0 - brightness_limit * level);
	if (contrast != 1.0 || color_temp != vec3(1.0)) {
		// Not the TV's own display, where the signal's alpha is 0 (see decoder.gdshader).
		float game = texture(signal_texture, point / game_size).a;
		colour *= mix(vec3(1.0), contrast * color_temp, game);
	}
	if (white_point != 6500.0 || white_red != 0.0) {
		colour *= white_tint();
	}
	if (hum_bar > 0.0) {
		// One wide, soft band, rolling up the picture: it rides on the signal, so it
		// follows the picture, not the glass.
		float roll = uv.y + TIME / hum_period;
		float band = pow(0.5 + 0.5 * cos(6.28318 * roll), 3.0);
		colour *= 1.0 - hum_bar * band;
	}
	if (highlight_rolloff > 0.0) {
		colour = soft_ceiling(colour, 1.0 - highlight_rolloff);
	}
	if (flicker > 0.0) {
		// Two slow waves, so it never settles into an obvious beat.
		colour *= 1.0 + flicker * sin(TIME * 0.9) * sin(TIME * 2.3);
	}
	// Back from linear colour. Noise is added after, or the square root would turn the
	// faintest grain in black areas into a grey haze.
	colour = sqrt(max(colour, vec3(0.0)));
	colour = pow(colour, vec3(gamma));
	if (grille_wires > 0.0) {
		// Done here, on the colour as the screen shows it: earlier, the brightest parts
		// are still past full white (the scanlines brighten each line's middle to make up
		// for its gaps), and a dimmed value past white still shows as white. So the wires
		// would vanish in exactly the bright areas where real ones show best. Before the
		// glass level, which is light on the glass, in front of the wires.
		// Measured on the bezel, so the wires stay put. A third of the way exactly would
		// land on the dark gap between two scanlines, where there's no light to block, so
		// they sit a little further out. How far this window pixel is from the nearer
		// wire, in game pixels; each wire's shadow is about a third of a line thick, with
		// soft edges a window pixel wide.
		float from_wire = abs(abs(bezel.y) - 0.34) * 0.5 * game_size.y;
		float shadow = clamp((0.17 - from_wire) * scale + 0.5, 0.0, 1.0);
		colour = min(colour, vec3(1.0)) * (1.0 - grille_wires * shadow);
	}
	colour = glass_level + colour * (1.0 - glass_level);
	if (noise > 0.0 || colour_noise > 0.0) {
		// Grain rides on the beam, so it's on the lit lines, not in the gaps.
		float on_beam = mix(1.0, scanline(fract(point.y) - 0.5, scanline_width, scale), scanline_strength);
		// Brightness grain: fine specks everywhere.
		colour += grain_at(point, 0.5, 0.0) * noise * on_beam;
		if (colour_noise > 0.0) {
			// Colour grain: the colour part of the signal is weaker and carries less
			// detail than the brightness, so noise shows in it as coarser coloured
			// speckle, the stronger the colour the more, and most in reds and magentas.
			// Greys get none. How strong the colour is comes from the picture without the
			// mask: noise is in the signal, which knows nothing of the mask, and the mask's
			// own red, green and blue would give even greys some. The mask multiplied light,
			// before the square root and gamma above, so it's taken out the same way.
			vec3 unmasked = colour / pow(mask, vec3(0.5 * gamma));
			vec3 yiq = rgb_to_yiq(colour);
			float strength = length(rgb_to_yiq(unmasked).yz);
			float reds = clamp(unmasked.r - unmasked.g, 0.0, 1.0);
			vec2 jitter = vec2(grain_at(point, 1.0, 1.0), grain_at(point, 1.0, 2.0));
			yiq.yz += jitter * colour_noise * strength * (1.0 + 1.6 * reds) * on_beam;
			colour = yiq_to_rgb(yiq);
		}
	}

	// Clear where it's hidden, so the edge glow behind shows there (see edge_glow.gdshader).
	COLOR = vec4(colour, shown);
}
