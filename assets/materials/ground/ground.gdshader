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
uniform int surface : hint_enum("Village routes", "VillageGrass", "GoldenGravel", "Stone") = 0;
// R = signed distance in metres encoded over +/-2.5 m. G = verge noise. B = broad variation.
uniform sampler2D routes : filter_linear_mipmap, repeat_disable;
uniform vec2 map_origin = vec2(-50.0);
uniform vec2 map_extent = vec2(100.0);
uniform float blend_metres : hint_range(0.05, 1.0) = 0.44;
uniform float encroachment : hint_range(0.0, 0.7) = 0.36;
uniform float variation : hint_range(0.0, 0.5) = 0.18;

group_uniforms Stone;
uniform sampler2D stone_colour : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_detail : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float stone_metres : hint_range(0.5, 5.0, 0.01) = 1.65;
uniform vec4 stone_tint : source_color = vec4(1.0);
uniform float stone_normal : hint_range(0.0, 1.0) = 0.6;
uniform float stone_roughness : hint_range(0.0, 1.0) = 0.83;
uniform float stone_blend : hint_range(0.01, 1.0) = 0.25;
uniform float stone_variation : hint_range(0.0, 0.3) = 0.09;
// Leave bounds zero for continuous stone in local metres. For overlays,
// XY is the world XZ centre, ZW the half extents (zero W for a disk).
instance uniform vec4 stone_bounds = vec4(0.0);
// Optional local half-size for a worn slab edge on a rectangular module.
instance uniform vec2 slab_half_size = vec2(0.0);
// Only the development Green supplies these world-space wear landmarks.
// XY is the foot position and ZW the bench's horizontal axis.
instance uniform vec4 bench_wear = vec4(0.0);
instance uniform vec2 pump_wear = vec2(0.0);
instance uniform vec3 oak_0 = vec3(0.0);
instance uniform vec3 oak_1 = vec3(0.0);
instance uniform vec3 oak_2 = vec3(0.0);
instance uniform vec3 oak_3 = vec3(0.0);
varying vec3 local_position;
varying vec3 local_normal;
varying vec3 world_side;

varying vec2 ground;

void vertex() {
	local_position = VERTEX;
	local_normal = NORMAL;
	world_side = MODEL_NORMAL_MATRIX * NORMAL;
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float root_wear(vec2 pos, vec3 oak) {
	vec2 delta = pos - oak.xy;
	return oak.z > 0.0 ? dot(delta, delta) * oak.z : 100.0;
}

void meadow(vec2 pos, out vec3 base, out float rough, out vec2 slope, out vec3 mask) {
	mask = texture(routes, (pos - map_origin) / map_extent).rgb - 0.5;
	float patchiness = mask.b * 2.0;
	// Gradual UV drift breaks up the tile grid without changing scale at mesh joins.
	vec2 p = pos + vec2(mask.b, mask.g * 0.12) * 0.32;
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
	if (surface == 1 || surface == 2) {
		weight = float(surface - 1);
	}
	float wear = smoothstep(0.32, 1.85, distance_in);
	float soil = 4.0 * weight * (1.0 - weight);
	grass = mix(grass, vec3(dot(grass, vec3(0.3, 0.6, 0.1))), 0.21) * grass_tint.rgb;
	grass *= 1.0 + variation * patchiness * vec3(1.35, 0.85, -0.4);
	// Use existing height and route samples to vary turf and break up dry margins.
	float dry = smoothstep(0.15, 0.79, patchiness + mask.g * 0.31 + g.a * 0.25);
	grass *= mix(vec3(0.98, 1.0, 1.045), vec3(1.095, 1.012, 0.94), dry);
	float wear_mask = soil * smoothstep(0.09, 0.49, mask.g + r.a * 0.45) * 0.26;
	if (oak_0.z > 0.0) {
		float roots = min(min(root_wear(pos, oak_0), root_wear(pos, oak_1)),
				min(root_wear(pos, oak_2), root_wear(pos, oak_3)));
		wear_mask += 0.21 * (1.0 - smoothstep(0.52, 2.32, roots + mask.g + g.a * 0.65));
	}
	if (dot(bench_wear.zw, bench_wear.zw) > 0.5) {
		vec2 seat = pos - bench_wear.xy;
		vec2 across = bench_wear.zw;
		vec2 feet = vec2(dot(seat, across), dot(seat, vec2(-across.y, across.x)));
		float irregular = mask.g * 0.45 + g.a * 0.58 + mask.b * 0.27;
		float scuff = length(feet / vec2(0.58, 0.42)) + irregular;
		vec2 approach = pos - pump_wear - vec2(-0.07, 2.15);
		approach.x += 0.32 * approach.y;
		float trail = length(approach / vec2(0.74, 1.44)) + irregular;
		wear_mask += 0.56 * (1.0 - smoothstep(0.30, 1.30, scuff));
		wear_mask += 0.26 * (1.0 - smoothstep(0.21, 1.47, trail));
	}
	grass = mix(grass, gravel * vec3(0.65, 0.55, 0.48), wear_mask);
	gravel = mix(gravel, vec3(dot(gravel, vec3(0.3, 0.6, 0.1))), 0.16) * gravel_tint.rgb;
	gravel *= (1.0 + variation * patchiness * 0.6) * mix(0.96, 1.04, wear);
	base = mix(grass, gravel, weight) * mix(vec3(1.0), vec3(0.85, 0.72, 0.65), soil);
	rough = clamp(mix(grass_roughness + g.b * 0.2, gravel_roughness + r.b * 0.25 - wear * 0.03, weight), 0.5, 1.0);
	slope = 2.0 * mix(g.rg * grass_normal, r.rg * gravel_normal * (1.0 - wear * 0.25), weight);
}

void fragment() {
	bool overlay = stone_bounds.z > 0.0;
	vec3 base = vec3(0.0);
	float rough = 1.0;
	vec2 slope = vec2(0.0);
	vec3 mask = vec3(0.0);
	if (surface != 3 || overlay) {
		meadow(ground, base, rough, slope, mask);
	}
	if (surface == 3) {
		vec2 pos = overlay ? ground - stone_bounds.xy : local_position.xz;
		vec2 uv = pos / stone_metres + 0.5;
		vec4 detail = texture(stone_detail, uv) - 0.5;
		vec3 stone = texture(stone_colour, uv).rgb * stone_tint.rgb;
		float tone = sin(dot(pos, vec2(1.7, 0.85))) * sin(dot(pos, vec2(0.63, -1.14)));
		stone *= 1.0 + stone_variation * (0.65 * tone + mask.b);
		float coverage = 1.0;
		if (overlay) {
			vec2 inset = stone_bounds.zw - abs(pos);
			bool disk = stone_bounds.w == 0.0;
			float inside = disk ? stone_bounds.z - length(pos) : min(inset.x, inset.y);
			// Keep the broken rim inside the apron and finish the road fade before the bends.
			float chip = clamp(mask.g + detail.a * 0.72, -0.65, 0.65);
			float edge = inside + chip * (disk ? 0.29 : 0.22);
			float width = max(stone_blend, fwidth(edge));
			coverage = smoothstep(-width * 0.5, width * 0.5, edge);
			// Taper before the straight mesh ends, even on a protruding joint.
			if (!disk) {
				coverage *= smoothstep(-0.15, 0.03, inset.x);
			}
			stone *= mix(0.84, 1.0, coverage);
		} else if (slab_half_size.x > 0.0) {
			vec2 inset = slab_half_size - abs(pos);
			float rim = min(inset.x, inset.y) + detail.a * 0.025;
			float border = 1.0 - smoothstep(0.0, max(stone_blend, fwidth(rim)), rim);
			stone *= 1.0 - border * 0.22;
			vec2 outward = inset.x < inset.y ? vec2(sign(pos.x), 0.0) : vec2(0.0, -sign(pos.y));
			detail.rg += outward * border * 0.35;
		}
		base = mix(base, stone, coverage);
		rough = mix(rough, clamp(stone_roughness + detail.b * 0.25, 0.55, 1.0), coverage);
		slope = mix(slope, detail.rg * 2.0 * stone_normal, coverage);
	}
	ALBEDO = base;
	ROUGHNESS = rough;
	vec3 up = vec3(slope.x, 1.0, -slope.y);
	if (surface == 3 && !overlay) {
		// Standalone flags follow the pavement's rotation, including its narrow edge.
		up = local_normal.y > 0.5 ? mat3(MODEL_MATRIX) * up : world_side;
	}
	NORMAL = normalize(mat3(VIEW_MATRIX) * up);
}
