shader_type canvas_item;
// One direction of the CRT filter's glow. GameView runs it twice on the game's small
// picture, across and then down, and the CRT filter reads the result as its haze. Doing
// it here, once per game pixel and over every pixel in reach, makes the haze perfectly
// smooth. Sampling a few scattered points per window pixel instead made it streaky.
//
// Everything here is set by GameView, from the preset's glow_radius.
//
// It blurs in linear colour (squared on the way in) and stores the square root, so the
// faint haze in dark areas keeps its precision in an ordinary 8-bit picture. Both passes
// read and write the same way, and the CRT filter squares the result again.

// The picture to blur: the game, or the first pass's result.
uniform sampler2D source : filter_nearest, repeat_disable;
// (1, 0) to blur across, (0, 1) to blur down.
uniform vec2 direction = vec2(1.0, 0.0);
// The blur's size, in game pixels: the falloff is down to 5% here, and fades out
// completely by half as far again.
uniform float radius = 10.0;

void fragment() {
	ivec2 size = textureSize(source, 0);
	ivec2 pixel = ivec2(floor(UV * vec2(size)));
	ivec2 stride = ivec2(direction);
	// Samples go on past radius until the falloff is almost nothing (0.1%). Stopping at
	// radius, where it's still 5%, left a visible edge round the haze: on black, the square
	// root back from linear colour makes even faint steps show.
	int reach = int(ceil(radius * 1.5));
	vec3 sum = vec3(0.0);
	float total = 0.0;
	for (int d = -reach; d <= reach; d++) {
		float x = float(d) / radius;
		// The same falloff the old glow used, so presets keep their look.
		float weight = exp(-3.0 * x * x);
		ivec2 p = clamp(pixel + stride * d, ivec2(0), size - 1);
		vec3 c = texelFetch(source, p, 0).rgb;
		sum += c * c * weight;
		total += weight;
	}
	COLOR = vec4(sqrt(sum / total), 1.0);
}
