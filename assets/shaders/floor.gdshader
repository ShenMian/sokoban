shader_type spatial;

uniform vec3 light_color : source_color;
uniform vec3 dark_color : source_color;
uniform bool checkerboard = true;

varying float cell_parity;

void vertex() {
	vec2 cell = floor(MODEL_MATRIX[3].xz);
	cell_parity = mod(cell.x + cell.y, 2.0);
}

void fragment() {
	bool is_dark_cell = cell_parity > 0.5;
	ALBEDO = checkerboard && is_dark_cell ? dark_color : light_color;
}
