shader_type spatial;

uniform vec3 base_color : source_color;
uniform float checkerboard = 0.15;

varying float cell_parity;

void vertex() {
	vec2 cell = floor(MODEL_MATRIX[3].xz);
	cell_parity = mod(cell.x + cell.y, 2.0);
}

void fragment() {
	float shade = 1.0 - checkerboard * cell_parity;
	ALBEDO = base_color * pow(shade, 2.2);
}
