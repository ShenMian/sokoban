shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform vec3 wall_color : source_color;

const float BEVEL_WIDTH = 0.035;
const float SEAM_WIDTH = 0.009;
const float SEAM_DARKNESS = 0.43;

varying vec2 tile_position;
varying float tile_shade;

void vertex() {
	tile_position = VERTEX.xz;

	vec2 cell = floor(MODEL_MATRIX[3].xz);
	tile_shade = 0.90 + 0.10 * fract(dot(cell, vec2(0.75488, 0.56984)));
}

void fragment() {
	vec2 edge = 0.5 - abs(tile_position);
	float inset = min(edge.x, edge.y);
	float aa = max(fwidth(inset), 0.0001);

	float bevel_mask = 1.0 - smoothstep(
		BEVEL_WIDTH - aa * 0.5,
		BEVEL_WIDTH + aa * 0.5,
		inset
	);

	float seam_mask = 1.0 - smoothstep(
		SEAM_WIDTH - aa * 0.5,
		SEAM_WIDTH + aa * 0.5,
		inset
	);

	float edge_direction = edge.x < edge.y ? tile_position.x : -tile_position.y;
	float bevel_light = edge_direction > 0.0 ? 1.18 : 0.72;

	float shading = mix(1.0, bevel_light, bevel_mask);
	shading = mix(shading, SEAM_DARKNESS, seam_mask);

	ALBEDO = wall_color * tile_shade * shading;
}
