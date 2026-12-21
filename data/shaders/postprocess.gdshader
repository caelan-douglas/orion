shader_type spatial;

render_mode cull_disabled, unshaded;
uniform sampler2D depth_texture : source_color, hint_depth_texture;
uniform sampler2D screen_texture : source_color, hint_screen_texture, repeat_disable, filter_nearest;
uniform int bands : hint_range(8, 128) = 32;

vec3 quantize_colour(vec3 color, int levels) {
	float quantizer = float(levels - 1);
	return floor(color * quantizer + 0.5) / quantizer;
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	ALBEDO = quantize_colour(texture(screen_texture, SCREEN_UV).xyz, bands);
}
