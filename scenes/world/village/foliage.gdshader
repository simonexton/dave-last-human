shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;

uniform float wind_strength : hint_range(0.0, 2.0) = 1.0;
uniform float wind_speed : hint_range(0.0, 2.0) = 1.0;
uniform vec2 wind_direction = vec2(0.91, 0.41);
uniform float near_range = 12.0;
uniform float far_range = 27.0;
varying vec3 soft_normal;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float height = length(MODEL_MATRIX[1].xyz);
	float reach = mix(near_range, far_range, smoothstep(0.05, 0.28, height));
	reach *= mix(0.67, 1.0, smoothstep(0.032, 0.057, height));
	float dist = distance(root, CAMERA_POSITION_WORLD);
	// Fine outer leaves merge into the clump before the dominant blades.
	reach *= 1.0 - UV.y;
	float weight = 1.0 - smoothstep(0.57 * reach, reach, dist);
	// Recede into the underlying turf without alpha sorting or screen-door noise.
	float tip = max(VERTEX.y, 0.0);
	VERTEX *= weight;
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * wind_speed;
	float phase = dot(root.xz, vec2(1.10, 0.53));
	float wave = sin(phase - t * 1.15);
	wave += 0.23 * sin(dot(root.xz, vec2(-1.8, 2.4)) - t * 1.71 + INSTANCE_CUSTOM.a * 0.27);
	wave *= 0.68 + 0.32 * sin(phase * 0.39 - t * 0.47);
	float bend = height * (0.026 + 0.23 * height) * UV.x;
	world.xz += wind_direction * wave * bend * tip * tip * weight * wind_strength;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(world, 1.0));
	// Soft normals stay consistent on either side of the thin opaque leaves.
	soft_normal = normalize(mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * NORMAL);
	COLOR.rgb *= INSTANCE_CUSTOM.rgb;
}

void fragment() {
	NORMAL = normalize(soft_normal);
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.94;
}
