shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec4 albedo : source_color = vec4(1, 1, 1, 1);
uniform sampler2D texture_albedo : source_color, filter_nearest, hint_default_white;
 
const vec3 magic = vec3(0.06711056f, 0.00583715f, 52.9829189f);

void fragment() {
	vec4 color = COLOR * texture(texture_albedo, UV);
	ALBEDO.rgb = COLOR.rgb * albedo.rgb;
	if (color.a < 0.001 || color.a < fract(magic.z * fract(dot(FRAGCOORD.xy, magic.xy)))) {
		discard;
	}
}
