shader_type canvas_item;

uniform sampler2D texture : source_color;

// Individual corner radii
uniform float top_left_radius : hint_range(0.0, 256.0) = 20.0;
uniform float top_right_radius : hint_range(0.0, 256.0) = 20.0;
uniform float bottom_left_radius : hint_range(0.0, 256.0) = 20.0;
uniform float bottom_right_radius : hint_range(0.0, 256.0) = 20.0;

void fragment() {
	vec2 uv = UV;
	vec2 size = vec2(textureSize(texture, 0));
	vec2 pixel_pos = uv * size;

	// Default: pixel is visible
	bool discard_pixel = false;

	// --- Top-left corner ---
	if (pixel_pos.x < top_left_radius && pixel_pos.y < top_left_radius) {
		vec2 corner_center = vec2(top_left_radius, top_left_radius);
		float dist_to_corner = distance(pixel_pos, corner_center);
		if (dist_to_corner > top_left_radius) discard_pixel = true;
	}

	// --- Top-right corner ---
	if (pixel_pos.x > size.x - top_right_radius && pixel_pos.y < top_right_radius) {
		vec2 corner_center = vec2(size.x - top_right_radius, top_right_radius);
		float dist_to_corner = distance(pixel_pos, corner_center);
		if (dist_to_corner > top_right_radius) discard_pixel = true;
	}

	// --- Bottom-left corner ---
	if (pixel_pos.x < bottom_left_radius && pixel_pos.y > size.y - bottom_left_radius) {
		vec2 corner_center = vec2(bottom_left_radius, size.y - bottom_left_radius);
		float dist_to_corner = distance(pixel_pos, corner_center);
		if (dist_to_corner > bottom_left_radius) discard_pixel = true;
	}

	// --- Bottom-right corner ---
	if (pixel_pos.x > size.x - bottom_right_radius && pixel_pos.y > size.y - bottom_right_radius) {
		vec2 corner_center = vec2(size.x - bottom_right_radius, size.y - bottom_right_radius);
		float dist_to_corner = distance(pixel_pos, corner_center);
		if (dist_to_corner > bottom_right_radius) discard_pixel = true;
	}

	if (discard_pixel) {
		discard;
	}

	COLOR = texture(texture, uv) * COLOR;
}
