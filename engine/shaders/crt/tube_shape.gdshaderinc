// The shape of a tube's face. The CRT filter cuts the picture out with it, and the edge glow
// starts from it, so the two always meet.

// A point on the picture (-1 to 1 across) bent like the tube's face: pushed outward more the
// further it is from the centre. curve is how much, across and down. It's bent less up and
// down when vertical_curve is below 1.
vec2 bend(vec2 p, vec2 curve, float vertical_curve) {
	return p * (1.0 + curve * (p.x * p.x + vertical_curve * p.y * p.y));
}


// Distance from a point to a rounded rectangle's edge, negative inside.
float rounded_box(vec2 point, vec2 half_size, float radius) {
	vec2 d = abs(point) - half_size + radius;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - radius;
}
