shader_type canvas_item;
render_mode blend_disabled;
// Draws a map of where everything in the game's picture shows on a CRT preset's screen, so the
// mouse can point at it. Each pixel holds which part of the game's picture shows there, found
// with the same code the CRT filter draws it with. GameView draws this only when the shape
// changes, and looks the mouse's position up in it.
//
// The place across is in red and green, and the place down in blue and alpha. Each is split in
// two because one channel only has 256 steps, fewer than there are game pixels across.

#include "picture_shape.gdshaderinc"

// The map holds places from start to start + range, where the game's picture is 0 to 1. The
// rest is room for the black border round a small picture. GameView sets both.
uniform float start = 0.0;
uniform float range = 1.0;

// Splits a value from 0 to 1 into a coarse and a fine part.
vec2 pack(float value) {
	float steps = floor(clamp(value, 0.0, 1.0) * 65535.0 + 0.5);
	float coarse = floor(steps / 256.0);
	return vec2(coarse, steps - coarse * 256.0) / 255.0;
}


void fragment() {
	vec2 place = (picture_at((UV * 2.0 - 1.0) / picture_shrink()) - start) / range;
	COLOR = vec4(pack(place.x), pack(place.y));
}
