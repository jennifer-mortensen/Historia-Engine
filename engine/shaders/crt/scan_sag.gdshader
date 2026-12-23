shader_type canvas_item;
// How strained the set's high voltage is at each row, for the CRT filter's scan sag. The
// beam draws from top to bottom, and every bright line it draws pulls the voltage down a
// little more; it only recovers slowly. So the strain builds up down the frame, and on a
// bright picture the lines widen towards the bottom.
//
// GameView draws this into a column one pixel wide, with one pixel per row of the glass
// scatter's picture. Each pixel adds up the brightness of every row above it and its own,
// the older ones counting less as the voltage recovers. A screen that's white all the way
// down reaches 1 near the bottom; black gives 0.

// The glass scatter's tiny blurred copy of the picture, set by GameView, as square roots.
uniform sampler2D source : filter_linear, repeat_disable;
// How many rows the column has (the scatter picture's height). Set by GameView.
uniform int rows = 27;
// How long the voltage takes to recover, in picture heights of scanning: 0.5 means the
// strain from a bright line has mostly faded half a picture further down. Set by GameView
// from the preset's scan_sag_recovery.
uniform float recovery = 0.5;

const int MAX_ROWS = 64;

// How bright one row of the picture is, from 0 to 1.
float row_brightness(int row) {
	float v = (float(row) + 0.5) / float(rows);
	float sum = 0.0;
	for (int x = 0; x < 8; x++) {
		vec3 c = texture(source, vec2((float(x) + 0.5) / 8.0, v)).rgb;
		sum += dot(c * c, vec3(0.299, 0.587, 0.114));
	}
	return sum / 8.0;
}

void fragment() {
	int row = int(UV.y * float(rows));
	// How much of the strain is still there one row further down.
	float keep = exp(-1.0 / (max(recovery, 0.01) * float(rows)));
	float strain = 0.0;
	for (int i = 0; i < MAX_ROWS; i++) {
		if (i > row || i >= rows) {
			break;
		}
		// Each row adds its share, and everything before it fades a step.
		strain = strain * keep + row_brightness(i) * (1.0 - keep);
	}
	COLOR = vec4(vec3(strain), 1.0);
}
