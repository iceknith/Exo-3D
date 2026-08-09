shader_type spatial;

uniform vec3 albedo : source_color = vec3(0.01, 0.03, 0.05);
uniform float metallic : hint_range(0.0, 1.0) = 0;
uniform float roughness : hint_range(0.0, 1.0) = 0.02;
uniform float rim : hint_range(0.0, 1.0) = 0.2;

uniform sampler2D normal1_texture : repeat_enable;
uniform sampler2D normal2_texture : repeat_enable;
uniform float normal_time_scale : hint_range(0.0, 1.0) = 0.1;
uniform vec2 normal1_dir = vec2(2,0);
uniform vec2 normal2_dir = vec2(0,1);
uniform float normal1_pos_scale : hint_range(0.0, 1.0) = 0.1;
uniform float normal2_pos_scale : hint_range(0.0, 1.0) = 0.1;

uniform sampler2D wave_noise;
uniform float wave_height = 5;
uniform float wave_time_scale = 0.001;
uniform vec2 wave_dir = vec2(1,0);
uniform float wave_pos_scale: hint_range(0.0, 1.0) = 0.01;

//render_mode specular_toon;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float height = texture(wave_noise, world_pos.xz * wave_pos_scale + wave_dir * TIME * wave_time_scale).x;
	VERTEX.y += height * wave_height;
}

void fragment() {
	vec3 normal1 = texture(normal1_texture, normal1_pos_scale * world_pos.xz + normal1_dir * TIME * normal_time_scale).xyz;
	vec3 normal2 = texture(normal2_texture, normal2_pos_scale * world_pos.xz + normal2_dir * TIME * normal_time_scale).xyz;
	vec3 normal_blend = mix(normal1, normal2, 0.5);
	
	METALLIC = metallic;
	ROUGHNESS = roughness;
	ALBEDO = albedo;
	NORMAL_MAP = normal_blend;
	RIM = rim;
}
