shader_type canvas_item;
// The CRT filter's afterglow: the light still left in the phosphors where the picture has just
// gone darker. It's what they remember (see phosphor_memory.gdshader) beyond what's on screen
// now, so it's black wherever nothing has changed.
//
// GameView draws it at the game's own size. Like the glow passes, it works in linear colour and
// stores square roots.

// Both set by GameView: what the phosphors remember, and the picture as it reaches the tube.
uniform sampler2D memory : filter_nearest, repeat_disable;
uniform sampler2D source : filter_nearest, repeat_disable;

void fragment() {
	vec3 before = texture(memory, UV).rgb;
	vec3 now = texture(source, UV).rgb;
	COLOR = vec4(sqrt(max(before * before - now * now, vec3(0.0))), 1.0);
}
