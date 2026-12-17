shader_type spatial;
render_mode unshaded;

const vec3 magic = vec3(0.06711056f, 0.00583715f, 52.9829189f);

void fragment() {
	vec4 color = COLOR;
	ALBEDO.rgb = COLOR.rgb;
	if (color.a < 0.001 || color.a < fract(magic.z * fract(dot(FRAGCOORD.xy, magic.xy)))) {
		discard;
	}
}
