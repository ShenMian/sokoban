shader_type spatial;
render_mode cull_front, unshaded;

uniform vec3 hover_color : source_color;
uniform vec3 selected_color : source_color;
uniform float width_px : hint_range(0.0, 8.0, 0.5) = 3.0;
instance uniform bool selected = false;

void vertex() {
	vec4 projected_center = PROJECTION_MATRIX * MODELVIEW_MATRIX
		* vec4(0.0, 0.0, 0.0, 1.0);

	vec4 projected_vertex = PROJECTION_MATRIX * MODELVIEW_MATRIX
		* vec4(VERTEX, 1.0);

	vec2 outline_direction = projected_vertex.xy * projected_center.w
		- projected_center.xy * projected_vertex.w;

	projected_vertex.xy += sign(outline_direction)
		* (2.0 * width_px / VIEWPORT_SIZE)
		* projected_vertex.w;

	POSITION = projected_vertex;
}

void fragment() {
	ALBEDO = selected ? selected_color : hover_color;
}
