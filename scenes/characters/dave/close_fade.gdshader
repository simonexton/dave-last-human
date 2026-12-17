shader_type spatial;
render_mode cull_disabled;

uniform sampler2D colour_map : source_color, filter_linear_mipmap;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap;
uniform sampler2D roughness_metallic : filter_linear_mipmap;
uniform float fade = 0.0;

void fragment() {
	// All layers of the skinned mesh must reject exactly the same pixels.
	// Keep the rest opaque so the nearest surface wins the depth test.
	vec2 pixel = floor(FRAGCOORD.xy);
	float coverage = fract(52.982 * fract(dot(pixel, vec2(0.06711, 0.00584))));
	if (coverage < fade) {
		discard;
	}
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
		TANGENT = -TANGENT;
		BINORMAL = -BINORMAL;
	}
	ALBEDO = texture(colour_map, UV).rgb;
	NORMAL_MAP = texture(normal_map, UV).rgb;
	vec2 rm = texture(roughness_metallic, UV).gb;
	ROUGHNESS = rm.x;
	METALLIC = rm.y;
}
