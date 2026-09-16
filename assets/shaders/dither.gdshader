shader_type canvas_item;

uniform float pixel_size : hint_range(1.0, 16.0) = 6.0;
uniform vec3 dark_color : source_color = vec3(0.05, 0.05, 0.08);
uniform vec3 light_color : source_color = vec3(0.85, 0.83, 0.78);
uniform float dither_strength : hint_range(0.0, 1.0) = 0.5;
uniform float contrast_boost : hint_range(0.5, 6.0) = 3.0;

// Raw index values, NOT pre-divided — normalization now happens per-pixel below.
const mat4 bayer_matrix = mat4(
	vec4(0.0, 8.0, 2.0, 10.0),
	vec4(12.0, 4.0, 14.0, 6.0),
	vec4(3.0, 11.0, 1.0, 9.0),
	vec4(15.0, 7.0, 13.0, 5.0)
);

void fragment() {
	vec2 pixel_uv = floor(UV * (1.0 / SCREEN_PIXEL_SIZE) / pixel_size) * pixel_size * SCREEN_PIXEL_SIZE;
	vec4 tex_color = texture(TEXTURE, pixel_uv);
	float lum = dot(tex_color.rgb, vec3(0.299, 0.587, 0.114));

	lum = clamp((lum - 0.5) * contrast_boost + 0.5, 0.0, 1.0);

	ivec2 pixel_coord = ivec2(mod(FRAGCOORD.xy / pixel_size, 4.0));

	// +0.5 centers each threshold in its bucket, so lum=0.0 always resolves
	// fully dark and lum=1.0 always resolves fully light — no more sparkle
	// leaking through on flat pure-black/pure-white regions.
	float threshold = (bayer_matrix[pixel_coord.x][pixel_coord.y] + 0.5) / 16.0;

	float dithered = step(threshold, lum);
	COLOR = vec4(mix(dark_color, light_color, dithered), tex_color.a);
}