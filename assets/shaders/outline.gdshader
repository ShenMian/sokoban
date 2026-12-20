shader_type spatial;
render_mode cull_front, unshaded;

uniform vec3 hover_color : source_color;
uniform vec3 selected_color : source_color;
uniform float width_px : hint_range(0.0, 8.0, 0.5) = 3.0;
instance uniform bool selected = false;

void vertex() {
	// Expand away from this box's projected center, so off-center boxes stay evenly outlined
	vec4 center = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	vec4 corner = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec2 offset = corner.xy * center.w - center.xy * corner.w;
	corner.xy += sign(offset) * (2.0 * width_px / VIEWPORT_SIZE) * corner.w;
	POSITION = corner;
}

void fragment() {
	ALBEDO = selected ? selected_color : hover_color;
}
