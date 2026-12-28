shader_type canvas_item;
// What the phosphors remember, for the CRT filter's afterglow: the picture, easing towards what's
// on screen now. GameView draws it into a picture that's never cleared, partly see-through, so
// something that has just gone dark fades out of it instead of vanishing. afterglow.gdshader
// turns it into the light that's left over.
//
// It works on the picture as stored, which is roughly the square root of its light, so dark
// areas keep their precision.

// The picture as it reaches the tube. Set by GameView.
uniform sampler2D source : filter_nearest, repeat_disable;
// How much of the way to the picture on screen this draw goes. GameView works it out from the
// time since the last one, so the frame rate doesn't change how fast the trail fades.
uniform float ease_amount : hint_range(0.0, 1.0) = 0.2;

void fragment() {
	COLOR = vec4(texture(source, UV).rgb, ease_amount);
}
