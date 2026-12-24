shader_type canvas_item;
// The picture with no CRT filter, while the TV's controls change it or its display is
// showing. GameView uses no shader at all otherwise.

// Set by GameView, and the same as in crt.gdshader.
uniform sampler2D signal_texture : filter_nearest, repeat_disable;
uniform float tv_contrast = 1.0;

void fragment() {
	vec4 picture = texture(signal_texture, UV);
	// Contrast multiplies light, which is roughly the square of the stored colour. The
	// TV's own display (alpha 0, see decoder.gdshader) keeps its brightness.
	COLOR = vec4(picture.rgb * mix(1.0, sqrt(tv_contrast), picture.a), 1.0);
}
