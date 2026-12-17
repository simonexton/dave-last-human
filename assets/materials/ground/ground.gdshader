shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

group_uniforms VillageGrass;
uniform sampler2D grass_colour : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_detail : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float grass_metres : hint_range(0.5, 5.0, 0.05) = 2.15;
uniform vec4 grass_tint : source_color = vec4(1.0, 0.99, 1.0, 1.0);
uniform float grass_normal : hint_range(0.0, 1.0) = 0.43;
uniform float grass_roughness : hint_range(0.0, 1.0) = 0.92;

group_uniforms GoldenGravel;
uniform sampler2D gravel_colour : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel_detail : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float gravel_metres : hint_range(0.5, 5.0, 0.05) = 1.85;
uniform vec4 gravel_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float gravel_normal : hint_range(0.0, 1.0) = 0.48;
uniform float gravel_roughness : hint_range(0.0, 1.0) = 0.86;

group_uniforms Coverage;
uniform int surface : hint_enum("Village routes", "VillageGrass", "GoldenGravel") = 0;
// R = signed distance in metres encoded over +/-2.5 m. G = verge noise. B = broad variation.
uniform sampler2D routes : filter_linear_mipmap, repeat_disable;
uniform vec2 map_origin = vec2(-50.0);
uniform vec2 map_extent = vec2(100.0);
uniform float blend_metres : hint_range(0.05, 1.0) = 0.44;
uniform float encroachment : hint_range(0.0, 0.7) = 0.36;
uniform float variation : hint_range(0.0, 0.5) = 0.18;

varying vec2 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec3 mask = texture(routes, (ground - map_origin) / map_extent).rgb - 0.5;
	float patchiness = mask.b * 2.0;
	// Gradual UV drift breaks up the tile grid without changing scale at mesh joins.
	vec2 p = ground + vec2(mask.b, mask.g * 0.12) * 0.32;
	vec2 guv = p / grass_metres;
	vec2 ruv = p / gravel_metres;
	vec3 grass = texture(grass_colour, guv).rgb;
	vec3 gravel = texture(gravel_colour, ruv).rgb;
	// Linear detail channels contain normal XY, relative roughness and relative height.
	vec4 g = texture(grass_detail, guv) - 0.5;
	vec4 r = texture(gravel_detail, ruv) - 0.5;
	float distance_in = mask.r * 5.0;
	float edge = distance_in + encroachment * (mask.g * 2.0 + r.a - g.a - 0.12);
	float width = max(blend_metres, fwidth(edge));
	float weight = smoothstep(-width * 0.5, width * 0.5, edge);
	if (surface != 0) {
		weight = float(surface - 1);
	}
	float wear = smoothstep(0.32, 1.85, distance_in);
	float soil = 4.0 * weight * (1.0 - weight);
	grass = mix(grass, vec3(dot(grass, vec3(0.3, 0.6, 0.1))), 0.21) * grass_tint.rgb;
	grass *= 1.0 + variation * patchiness * vec3(1.35, 0.85, -0.4);
	gravel = mix(gravel, vec3(dot(gravel, vec3(0.3, 0.6, 0.1))), 0.16) * gravel_tint.rgb;
	gravel *= (1.0 + variation * patchiness * 0.6) * mix(0.96, 1.04, wear);
	ALBEDO = mix(grass, gravel, weight) * mix(vec3(1.0), vec3(0.85, 0.72, 0.65), soil);
	ROUGHNESS = clamp(mix(grass_roughness + g.b * 0.2, gravel_roughness + r.b * 0.25 - wear * 0.03, weight), 0.5, 1.0);
	vec2 slope = 2.0 * mix(g.rg * grass_normal, r.rg * gravel_normal * (1.0 - wear * 0.25), weight);
	// Use east and north in world space, independent of rotated box and disk tangents.
	NORMAL = normalize(mat3(VIEW_MATRIX) * vec3(slope.x, 1.0, -slope.y));
}
