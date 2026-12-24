shader_type canvas_item;
render_mode blend_disabled;
// The set's colour decoder: what happens to the picture on its way in, before it ever
// reaches the tube. GameView runs it once per game pixel on the game's own picture, and the
// CRT filter draws the result instead of the game's picture. So the tube's own flaws (beam
// softness, convergence, glow) happen after it, as on a real set.
//
// Everything here is set by GameView, from the preset's Signal and Colour settings and the
// TV's controls (see TvControls). It's only drawn while something uses it.
//
// The TV's own display (see VideoAdjust) is added last, so nothing here changes it. Alpha
// marks where it is: 0 there, and 1 for the game's picture. The filters read that so
// Contrast, which they apply, leaves the display alone too.
//
// It works on the picture as stored (not in linear colour), like a real decoder: the
// signal carries brightness and colour the way NTSC does (YIQ, see below).

uniform sampler2D source : filter_nearest, repeat_disable;
// How far colour smears sideways, in game pixels. Composite and RF signals carry colour
// at much less detail than brightness, so colours bleed past their edges while the edges
// in brightness stay sharp.
uniform float colour_blur = 0.0;
// The tint knob, in degrees: turns every colour round the colour wheel. Below 0, reds lean
// orange and faces go golden; above 0, reds lean pink and faces go purplish.
uniform float tint = 0.0;
// Reds, oranges and skin tones get stronger and lean a little orange, as Sony's decoders
// did. How much stronger the reddest colours get (0.3 is 30%).
uniform float red_push = 0.0;
// The Color control: how strong every colour is. 0 is black and white.
uniform float colour_amount = 1.0;
// The Brightness control: added to the whole picture, so black sinks or turns grey.
uniform float black_shift = 0.0;
// The Sharpness control: above 0 exaggerates the edges along a line, below 0 softens them.
uniform float edge_boost = 0.0;
// The TV's own display, or clear when it isn't showing.
uniform sampler2D tv_display : hint_default_transparent, filter_nearest, repeat_disable;

// The furthest the colour blur reaches either side, in game pixels.
const int MAX_REACH = 9;
// Which way red points on the colour wheel (I and Q).
const vec2 RED = vec2(0.943, 0.334);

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


// A colour (I and Q) turned round the colour wheel by angle, in radians.
vec2 turn(vec2 iq, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return vec2(iq.x * c - iq.y * s, iq.x * s + iq.y * c);
}


// The game pixel dx to the side of pixel.
vec3 source_at(ivec2 pixel, int dx, ivec2 size) {
	ivec2 p = clamp(pixel + ivec2(dx, 0), ivec2(0), size - 1);
	return texelFetch(source, p, 0).rgb;
}


void fragment() {
	ivec2 size = textureSize(source, 0);
	ivec2 pixel = ivec2(floor(UV * vec2(size)));
	vec3 picture = source_at(pixel, 0, size);
	if (edge_boost != 0.0) {
		vec3 beside = 0.5 * (source_at(pixel, -1, size) + source_at(pixel, 1, size));
		picture += edge_boost * (picture - beside);
	}
	vec3 yiq = rgb_to_yiq(picture);

	if (colour_blur > 0.0) {
		// Brightness stays the pixel's own; colour is averaged with its neighbours along
		// the line, falling off smoothly (down to 5% at colour_blur).
		int reach = min(int(ceil(colour_blur)), MAX_REACH);
		vec2 sum = vec2(0.0);
		float total = 0.0;
		for (int d = -MAX_REACH; d <= MAX_REACH; d++) {
			if (abs(d) > reach) {
				continue;
			}
			float x = float(d) / colour_blur;
			float weight = exp(-3.0 * x * x);
			sum += rgb_to_yiq(source_at(pixel, d, size)).yz * weight;
			total += weight;
		}
		yiq.yz = sum / total;
	}

	if (red_push > 0.0) {
		float strength = length(yiq.yz);
		if (strength > 0.0) {
			// Full on red itself, fading out by about 60 degrees either side.
			float reds = smoothstep(0.5, 1.0, dot(yiq.yz / strength, RED));
			yiq.yz = turn(yiq.yz, -0.35 * red_push * reds) * (1.0 + red_push * reds);
		}
	}

	if (tint != 0.0) {
		yiq.yz = turn(yiq.yz, radians(tint));
	}

	yiq.yz *= colour_amount;

	vec4 display = texture(tv_display, UV);
	COLOR = vec4(mix(clamp(yiq_to_rgb(yiq) + black_shift, 0.0, 1.0), display.rgb, display.a),
		1.0 - display.a);
}
