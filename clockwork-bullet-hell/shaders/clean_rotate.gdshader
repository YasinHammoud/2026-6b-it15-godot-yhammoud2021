shader_type canvas_item;
// Cleaner rotation for spinning pixel art. Samples the sprite as if it were drawn 2x
// bigger with the Scale2x rule, so diagonal edges get fewer stair-step jaggies while it turns.
// Keeps modulate (hit flashes) working. Use it only on sprites that rotate.

varying vec4 tint;

void vertex() {
	tint = COLOR;  // modulate; COLOR in fragment() already holds the texture sample
}

bool same(vec4 a, vec4 b) {
	return distance(a, b) < 0.02;
}

void fragment() {
	vec2 ps = TEXTURE_PIXEL_SIZE;
	vec2 px = UV / ps;
	vec2 f = fract(px);
	vec2 c = (floor(px) + 0.5) * ps;
	vec4 e = texture(TEXTURE, c);
	vec4 b = texture(TEXTURE, c + vec2(0.0, -ps.y));
	vec4 d = texture(TEXTURE, c + vec2(-ps.x, 0.0));
	vec4 r = texture(TEXTURE, c + vec2(ps.x, 0.0));
	vec4 h = texture(TEXTURE, c + vec2(0.0, ps.y));
	vec4 o = e;
	if (!same(b, h) && !same(d, r)) {
		bool left = f.x < 0.5;
		bool top = f.y < 0.5;
		if (top && left && same(d, b)) o = d;
		else if (top && !left && same(b, r)) o = r;
		else if (!top && left && same(d, h)) o = d;
		else if (!top && !left && same(h, r)) o = r;
	}
	COLOR = o * tint;
}
