shader_type canvas_item;
// The CRT filter's glass scatter: light scattering across a tube's front glass, so a
// bright picture lifts dark areas, most near bright things and a little even far away.
// Dim scenes keep deep blacks; bright ones don't. The glow is the tight part close to
// bright things; this is everything beyond it.
//
// GameView draws it into a tiny picture (an eighth of the game's size), and the CRT
// filter stretches that smoothly over the screen. It reads the glow's haze rather than
// the game itself: the haze is already smooth, so samples a few pixels apart are enough.
//
// Like the glow passes it works in linear colour and stores square roots.

// The glow's haze (see glow_blur.gdshader), set by GameView.
uniform sampler2D source : filter_linear, repeat_disable;
// Set by GameView.
uniform vec2 game_size = vec2(384.0, 216.0);

// The falloff has a long tail, like real scattered light: strong near a bright area and
// fading slowly with distance, rather than a blob with an edge. Light this far away, in
// game pixels, counts half as much as light right beside.
const float CORE = 18.0;
// Where the tail has faded out completely, in game pixels. It eases to nothing, so the
// end leaves no edge.
const float REACH = 96.0;
// The gap between samples, in game pixels.
const float SPACING = 4.0;

void fragment() {
	vec2 centre = UV * game_size;
	int reach = int(ceil(REACH / SPACING));
	vec3 sum = vec3(0.0);
	float total = 0.0;
	for (int y = -reach; y <= reach; y++) {
		for (int x = -reach; x <= reach; x++) {
			vec2 offset = vec2(float(x), float(y)) * SPACING;
			float r2 = dot(offset, offset);
			float fade = 1.0 - r2 / (REACH * REACH);
			if (fade <= 0.0) {
				continue;
			}
			float weight = fade * fade / (1.0 + r2 / (CORE * CORE));
			total += weight;
			vec2 p = centre + offset;
			// Past the picture's edge there's no light to scatter, so it counts as black.
			if (p.x >= 0.0 && p.y >= 0.0 && p.x < game_size.x && p.y < game_size.y) {
				vec3 c = texture(source, p / game_size).rgb;
				sum += c * c * weight;
			}
		}
	}
	COLOR = vec4(sqrt(sum / total), 1.0);
}
