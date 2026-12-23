shader_type canvas_item;
// How bright the whole picture is, eased over time, for the CRT filter's breathing and
// bright-area distortion. GameView draws it into a single pixel that's never cleared,
// and this draws over it partly see-through, so each frame moves the stored value only
// part of the way to the new brightness: it eases in and out instead of jumping.
//
// Stored as a square root, like the glow passes, so dim scenes keep their precision.

// The glass scatter's tiny blurred copy of the picture, set by GameView. It's already
// smooth, so a grid of samples is a fair average.
uniform sampler2D source : filter_linear, repeat_disable;

// How much of the way to the new brightness each frame goes. At 60 frames a second, 0.08
// gets most of the way in about a third of a second.
const float EASE = 0.08;

void fragment() {
	float sum = 0.0;
	for (int y = 0; y < 6; y++) {
		for (int x = 0; x < 8; x++) {
			vec3 c = texture(source, (vec2(float(x), float(y)) + 0.5) / vec2(8.0, 6.0)).rgb;
			sum += dot(c * c, vec3(0.299, 0.587, 0.114));
		}
	}
	COLOR = vec4(vec3(sqrt(sum / 48.0)), EASE);
}
