shader_type canvas_item;
// A TV's small, round, red power light. PowerLight sets everything here. It adds its light to
// what's behind it, so it sits on top of the glow round the screen.
render_mode blend_add;

// How bright the light is, from 0 to 1.
uniform float light_level = 0.0;
// The light's radius and how far its glow reaches past it, in game pixels.
uniform float radius = 1.0;
uniform float glow_reach = 16.0;
// How many window pixels one game pixel covers.
uniform float picture_scale = 4.0;

const vec3 COLOUR = vec3(1.0, 0.07, 0.04);
// The middle of the light, where it's brightest. Without it, the light looks like red paint.
const vec3 HOT_COLOUR = vec3(1.0, 0.42, 0.3);
// The glow has two parts: a bright halo close to the light, and a soft spill on the TV round it.
// How bright each is right beside the light, and how far it gets before it's mostly gone.
const float HALO = 0.32;
const float HALO_FADE = 1.3;
const float SPILL = 0.14;
const float SPILL_FADE = 5.0;

// A random number from 0 to 1 for a window pixel, always the same one.
float speck(vec2 pixel) {
	return fract(sin(dot(pixel, vec2(12.9898, 78.233))) * 43758.5453);
}


void fragment() {
	// How far this is from the light's edge, in game pixels. Below 0 is inside it.
	float away = length(UV - 0.5) * 2.0 * (radius + glow_reach) - radius;
	float outside = max(away, 0.0);
	float left = clamp(1.0 - outside / glow_reach, 0.0, 1.0);
	float glow = (HALO * exp(-outside / HALO_FADE) + SPILL * exp(-outside / SPILL_FADE)) * left;
	vec3 light = mix(COLOUR, HOT_COLOUR, clamp(-away / radius, 0.0, 1.0));
	float lit = clamp(0.5 - away * picture_scale, 0.0, 1.0);
	vec3 colour = mix(COLOUR * glow, light, lit) * light_level;
	// Fine, still grain, so the glow doesn't fade in visible steps.
	colour.r += speck(floor(FRAGCOORD.xy)) / 255.0 * step(0.001, glow * light_level);
	COLOR = vec4(colour, 1.0);
}
