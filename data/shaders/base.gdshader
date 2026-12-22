shader_type spatial;
render_mode blend_mix,depth_draw_opaque,cull_back,diffuse_lambert,specular_schlick_ggx;
uniform vec4 albedo : source_color = vec4(1, 1, 1, 1);
uniform vec4 emission : source_color = vec4(0, 0, 0, 1);
uniform sampler2D texture_albedo : source_color, filter_nearest;
uniform sampler2D texture_albedo_2 : source_color, filter_nearest, hint_default_white;
uniform bool blend_albedo_by_normal = false;
uniform sampler2D texture_emission : hint_default_white, filter_nearest;
uniform float metallic;
uniform float roughness : hint_range(0,1) = 1;
uniform float alpha_clip : hint_range(0,1) = 1;
uniform bool alpha_dither;
uniform vec3 uv1_scale = vec3(1, 1, 1);
uniform vec3 uv1_offset;
uniform vec3 uv2_scale;
uniform vec3 uv2_offset;
void vertex() {
	UV=UV*uv1_scale.xy+uv1_offset.xy;
}
void fragment() {
	vec2 base_uv = UV;
	vec4 albedo_tex = texture(texture_albedo,base_uv);
	// Clip texture based on alpha clip.
	float alpha_tex = albedo_tex.a;
	if(alpha_tex < alpha_clip)
		alpha_tex = 0.0f;
	float opacity = albedo.a * alpha_tex;
	// Calculate what pixels are to be discarded. This is as early as
	// possible to reduce the amount of pixels that need to be computed.
	{
		//If Alpha Dither is enabled, discard alpha clip, along with the fade, instead of making it the ALPHA parameter. This seems to help performance.
		if ((alpha_dither && opacity == 0.0f))
			discard;
		}
		if (blend_albedo_by_normal) {
			vec4 albedo_tex_2 = texture(texture_albedo_2, base_uv);
			vec4 albedo_tex_mixed = mix(albedo_tex_2, albedo_tex, clamp((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).g, 0.0, 1.0));
			ALBEDO = albedo.rgb * albedo_tex_mixed.rgb * COLOR.rgb;
		} else {
			ALBEDO = albedo.rgb * albedo_tex.rgb * COLOR.rgb;
		}
		METALLIC = metallic;
		ROUGHNESS = roughness;
		SPECULAR = 0.0;
		EMISSION = emission.rgb * texture(texture_emission,base_uv).rgb;
	}
