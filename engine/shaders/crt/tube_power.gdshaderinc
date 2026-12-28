// How hard the set drives its tube. The CRT filter uses it for the picture and the edge glow for
// the light on the frame, so the two always agree.
//
// The Contrast control asks for a stronger beam, but the set caps the total power to the tube. So
// on a dark picture Contrast gives all it's asked for, and on a bright one much less.

// Set by GameView. Don't set these in a preset.
// The TV's Contrast control: 1 is its middle. See TvControls.
uniform float contrast = 1.0;
// One pixel: how bright the whole picture is, eased over time (see breathing.gdshader),
// as a square root.
uniform sampler2D breathing_texture : hint_default_black, filter_nearest, repeat_disable;

group_uniforms Screen;
// How much of what Contrast adds above its middle the set holds back on a bright picture (0.8 is
// 80%). Dark pictures still get all of it. At the middle and below, this does nothing.
uniform float contrast_limit : hint_range(0.0, 1.0, 0.05) = 0.0;
group_uniforms;

// How bright the picture is, on average, when the set holds Contrast back as far as it goes.
const float FULL_LOAD = 0.5;

// How bright the whole picture is, from 0 to 1, before Contrast.
float picture_level() {
	float eased = texelFetch(breathing_texture, ivec2(0), 0).r;
	return eased * eased;
}


// What Contrast multiplies the beam by, once the set has held it back. level is picture_level().
float limited_contrast(float level) {
	float held_back = contrast_limit * smoothstep(0.0, FULL_LOAD, level);
	return contrast > 1.0 ? 1.0 + (contrast - 1.0) * (1.0 - held_back) : contrast;
}
