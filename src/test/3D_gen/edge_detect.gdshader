shader_type canvas_item;

uniform mat3 Mx = mat3(vec3(-1, 0, 1), vec3(-2, 0, 2), vec3(-1, 0, 1));
uniform mat3 My = mat3(vec3(-1, -2, -1), vec3(0), vec3(1, 2, 1));
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, repeat_disable, filter_nearest;

uniform vec4 music_vec4 = vec4(0);

uniform float intensity = 1.0;
uniform float max_threshold = 2.0;
uniform float attenuation = 2.0;

void vertex() {
	// Called for every vertex the material is visible on.
}

float grayscale_sampling(vec2 uv) {
	vec3 color = texture(SCREEN_TEXTURE, uv).rgb;
	return color.r*0.2126 + color.g*0.7152 + color.b*0.0722;
}

vec3 hsv_to_rgb(vec3 hsv) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(hsv.xxx + K.xyz) * 6.0 - K.www);
	return hsv.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), hsv.y);
}

void fragment() {
	// Grayscale Test
	//COLOR.rgb = vec3(grayscale_sampling(SCREEN_UV));
	
	float Gx = .0;
	float Gy = .0;
	// Calculate Gx and Gy
	for (int x = 0; x < 3; x++) {
		for (int y = 0; y < 3; y++) {
			vec2 offset = vec2(float(x-1), float(y-1)) * SCREEN_PIXEL_SIZE;
			Gx += texture(SCREEN_TEXTURE, SCREEN_UV + offset).r * Mx[x][y];
			Gy += texture(SCREEN_TEXTURE, SCREEN_UV + offset).r * My[x][y];
	    }
	}
	
	float G = sqrt(Gx*Gx + Gy*Gy);
	float angle = atan(Gx, Gy);
	
	float value = G * (1.0 + music_vec4.x*music_vec4.x * intensity) ;
	if (value > max_threshold * (1.0 - music_vec4.y)) {value = 1.0/value;}
	
	vec3 color = hsv_to_rgb(vec3(angle/(2.0*PI), value * (1.0 + music_vec4.q), value * (1.0 + music_vec4.z)));
	
	//COLOR.rgb = texture(SCREEN_TEXTURE, SCREEN_UV).rgb * color / attenuation;
	COLOR.rgb = texture(SCREEN_TEXTURE, SCREEN_UV).rgb * value / attenuation;
}