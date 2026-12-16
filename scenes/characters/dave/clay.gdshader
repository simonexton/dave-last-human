shader_type spatial;

uniform vec4 tint : source_color;
instance uniform float proximity_fade = 0.0;

void fragment() {
	// A stable screen-door fade keeps overlapping clay pieces from accumulating opacity.
	vec2 pixel = floor(FRAGCOORD.xy);
	float coverage = fract(52.982 * fract(dot(pixel, vec2(0.06711, 0.00584))));
	if (coverage < proximity_fade) {
		discard;
	}
	ALBEDO = tint.rgb;
	ROUGHNESS = 0.89;
}
