shader_type canvas_item;
// The light a TV's screen casts on the frame around it, so the picture doesn't end in a hard
// step to black. GameView draws it behind the picture, over the whole window. It starts at the
// tube's outline at a fraction (edge_glow) of the glass's own brightness there, and fades to
// black. It's made from the glass scatter, so it follows what's on the screen: brighter and
// coloured beside bright things, and nearly nothing in a dark scene. Right beside the glass,
// the frame also catches a soft reflection of the picture's edge.
//
// GameView sets everything here, from the preset.

#include "tube_shape.gdshaderinc"
#include "tube_power.gdshaderinc"

// The haze spread right across the screen (see glass_scatter.gdshader), as square roots.
uniform sampler2D scatter_texture : hint_default_black, filter_linear, repeat_disable;
// The blurred picture (see glow_blur.gdshader), as square roots. The reflection is made from it.
uniform sampler2D glow_texture : hint_default_black, filter_linear, repeat_disable;
uniform vec2 game_size = vec2(384.0, 216.0);
uniform vec2 window_size = vec2(1536.0, 864.0);
// The middle of the picture, in window pixels.
uniform vec2 picture_middle = vec2(768.0, 432.0);
// How many window pixels one game pixel covers.
uniform float scale = 4.0;
uniform vec2 curve = vec2(0.0);
uniform float vertical_curve = 1.0;
// The rounded corners' radius, in game pixels.
uniform float corner_radius = 0.0;
// How bright the glow is where it starts, next to the glass beside it.
uniform float edge_glow = 0.0;
// These are the CRT filter's own, to work out how bright the glass is.
uniform float glass_scatter = 0.0;
uniform float glass_level = 0.0;
uniform float vignette = 0.0;
uniform vec3 tint = vec3(1.0);

// How far the glow reaches, in game pixels. Kept short: a wide glow looks like a light behind the
// TV, not light falling on its frame.
const float REACH = 12.0;
// The same for the reflection, and how much of the picture's light it catches where it starts.
const float REFLECTION_REACH = 6.0;
const float REFLECTION = 0.05;
// How far in from the picture's edge the glow is still drawn, in game pixels. The picture's rim is
// see-through, and it can bend inwards a little. Further in, the picture always covers it.
const float UNDERLAP = 16.0;

// A random number from 0 to 1 for a window pixel, always the same one.
float speck(vec2 pixel) {
	return fract(sin(dot(pixel, vec2(12.9898, 78.233))) * 43758.5453);
}


void fragment() {
	// Where this window pixel is on the screen's face, from -1 to 1 across it, and past that
	// outside it.
	vec2 pixel = floor(UV * window_size) + 0.5;
	vec2 bezel = (pixel - picture_middle) / (0.5 * game_size * scale);
	vec3 colour = vec3(0.0);
	// Only a thin ring round the picture ever shows, so the rest skips the work. It matters on weak
	// graphics chips: most of the window is past the glow or behind the picture.
	float from_edge = rounded_box(bezel * game_size * 0.5, game_size * 0.5, 0.0);
	if (from_edge < REACH && from_edge > -UNDERLAP) {
		vec2 outline = bend(bezel, curve, vertical_curve);
		// How far outside the outline it is, in game pixels: past the bent edge or the rounded
		// corner, whichever is further.
		float outside = max(rounded_box(outline * game_size * 0.5, game_size * 0.5, 0.0),
			rounded_box(bezel * game_size * 0.5, game_size * 0.5, corner_radius));
		float left = clamp(1.0 - max(outside, 0.0) / REACH, 0.0, 1.0);

		vec3 scatter = textureLod(scatter_texture, clamp(outline * 0.5 + 0.5, 0.0, 1.0), 0.0).rgb;
		vec3 colour_of_light = tint * limited_contrast(picture_level());
		vec3 light = scatter * scatter * glass_scatter * (1.0 - vignette) * colour_of_light;
		// Mirrored at the edge: further out, it shows the picture from further in.
		vec2 edge = clamp(outline, vec2(-1.0), vec2(1.0));
		vec3 mirrored = textureLod(glow_texture, (2.0 * edge - outline) * 0.5 + 0.5, 0.0).rgb;
		float near = clamp(1.0 - max(outside, 0.0) / REFLECTION_REACH, 0.0, 1.0);
		light += mirrored * mirrored * REFLECTION * near * near * near * colour_of_light;
		vec3 glass = glass_level + sqrt(light) * (1.0 - glass_level);
		// Squared, so it falls quickly at first, then eases to nothing without an edge.
		colour = glass * edge_glow * left * left;
		// Fine, still grain, less than one step of brightness: without it, a fade this dark shows
		// its steps as bands.
		colour += (speck(pixel) - 0.5) / 255.0 * step(0.001, left);
	}
	COLOR = vec4(max(colour, vec3(0.0)), 1.0);
}
