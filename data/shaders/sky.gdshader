shader_type sky;

uniform vec4 albedo : source_color = vec4(1, 1, 1, 1);

// Called for every visible pixel in the sky background, as well as all pixels
// in the radiance cubemap.
void sky() {
	float sun_dot = dot(EYEDIR, LIGHT0_DIRECTION);
	float sun = smoothstep(0.999, 0.999, sun_dot);
	
	vec3 HORIZON_DIRECTION = vec3(LIGHT0_DIRECTION.x, LIGHT0_DIRECTION.y - 2.0, LIGHT0_DIRECTION.z);
	float horizon_dot = dot(EYEDIR, HORIZON_DIRECTION) * 0.25;
	float horizon = smoothstep(-0.9, 0.9, horizon_dot);
	
	COLOR = albedo.rgb;
	COLOR = mix(albedo.rgb, LIGHT0_COLOR.rgb * 1.66, sun);
	COLOR = mix(COLOR, LIGHT0_COLOR.rgb * 1.33, horizon * 0.7);
}
