shader_type spatial;

uniform sampler2D heightMap : repeat_enable, filter_linear;
uniform float amplitude = 50.0;

varying vec3 world_pos;

void vertex() {
	VERTEX.y = texture(heightMap, VERTEX.xz).r * amplitude;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Get the world coordinate of the pixel
	ALBEDO = world_pos/100.0;
}
