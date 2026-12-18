shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled, depth_draw_opaque;

uniform sampler2D field : filter_linear_mipmap, repeat_enable;
uniform vec3 light_dir;
uniform vec3 zenith : source_color;
uniform vec3 middle : source_color;
uniform vec3 horizon : source_color;
uniform vec3 highlight : source_color;
uniform vec3 shadow : source_color;
uniform vec3 disc : source_color;
uniform float moon;
uniform float coverage;
uniform float density;
uniform float cloud_scale;
uniform float wisps;
uniform float drift = 0.0;

varying vec3 ray;

void vertex() {
	// Forward+ reversed depth. Opaque geometry wins the depth test.
	POSITION = vec4(VERTEX.xy, 0.000001, 1.0);
	vec4 view_ray = INV_PROJECTION_MATRIX * POSITION;
	ray = mat3(INV_VIEW_MATRIX) * view_ray.xyz;
}

vec3 random_cell(vec2 cell) {
	vec3 p = fract(cell.xyx * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.xxy + p.yzz) * p.zyx);
}

float stars(vec3 d) {
	// Stereographic star chart has no longitude seam or polar singularity.
	vec2 uv = d.xz * (105.0 / (1.0 + max(d.y, 0.0)));
	vec3 seed = random_cell(floor(uv));
	vec2 delta = fract(uv) - (0.17 + 0.66 * seed.xy);
	float width = max(0.036, length(dFdx(uv)) * 0.74);
	float power = max(0.0, (seed.z - 0.925) / 0.075);
	return exp(-dot(delta, delta) / (width * width)) * power * power * 0.95;
}

vec3 clouds(vec3 d, vec3 sky, float alignment) {
	// Stereographic coordinates keep local horizontal and vertical scales
	// equal from horizon to zenith. Only wispy profiles flatten radially.
	float y = max(d.y, 0.0);
	vec2 chart = d.xz / (1.0 + y);
	vec2 p = chart * (0.43 / cloud_scale);
	p *= mix(1.0, 0.64 + 0.65 * dot(chart, chart), wisps);
	vec2 wind = vec2(2.0, 1.0) * drift;
	p += wind + vec2(0.64, 0.23);

	// Advect the broad shapes together. The smaller curls evolve slightly
	// faster, with an integral number of repeats per wind cycle.
	vec2 curl = vec2(texture(field, p * 5.0 + wind).r,
	                 texture(field, p * 7.0 - wind).r) - 0.5;
	p += curl * mix(0.009, 0.016, wisps);
	vec2 bank = texture(field, p).rg;
	float fine = texture(field, p * 17.0 + wind).r - 0.5;
	float height = bank.g + (bank.r - 0.5) * 0.18 + fine * 0.14;
	float edge = 1.24 - 2.0 * coverage;
	float softness = mix(0.1, 0.16, wisps);
	float opacity = smoothstep(edge - softness, edge + softness, height) * smoothstep(0.0, 0.12, bank.g);

	// Local slope from paired samples. The top of each billow faces the
	// zenith, with a second softer highlight towards the sun or moon.
	vec2 up = -d.xz + 0.48 * (light_dir.xz - chart * light_dir.y);
	vec2 step_uv = up * 0.0055;
	float upper = texture(field, p + step_uv).g;
	float lower = texture(field, p - step_uv).g;
	float slope = lower - upper + dot(curl, vec2(0.14)) + fine * 0.17;
	float light = smoothstep(-0.52, 0.45, slope);
	float rim = 1.0 - smoothstep(edge, edge + 0.29, height);
	float glow = pow(alignment, 10.0);
	vec3 colour = mix(shadow, highlight * mix(1.78, 0.65, moon), light);
	colour += highlight * rim * (0.15 + glow * 0.56) * (1.0 - 0.8 * moon);
	return mix(sky, colour, density * opacity * smoothstep(0.025, 0.145, y));
}

void fragment() {
	vec3 d = normalize(ray);
	float y = max(0.0, d.y);
	float alignment = max(dot(d, light_dir), 0.0);
	float angle = length(d - light_dir);
	float radius = mix(0.016, 0.022, moon);
	float aa = max(fwidth(angle), 0.00025);
	float body = 1.0 - smoothstep(radius - aa, radius + aa, angle);
	vec3 sky = mix(horizon, middle, 1.0 - exp(-y * 6.5));
	sky = mix(sky, zenith, smoothstep(0.03, 0.79, y));
	sky *= mix(1.22, 0.85, moon);
	if (moon > 0.0) {
		sky += vec3(0.76, 0.87, 1.0) * stars(d) * moon * smoothstep(0.08, 0.32, y);
	}
	float halo = 0.44 * exp(-angle * 8.0) + 0.89 * exp(-angle * 35.0);
	sky += disc * halo * mix(1.0, 0.32, moon);
	if (body > 0.0) {
		vec2 lunar = (d.xy + d.z * vec2(0.4, -0.3)) * 1.9;
		float maria = smoothstep(0.31, 0.71, textureLod(field, lunar, 0.0).r * 0.73 + textureLod(field, lunar * 4.0, 1.0).r * 0.27);
		sky = mix(sky, disc * mix(5.5, 0.82 + maria * 1.36, moon), body);
	}
	ALBEDO = clouds(d, sky, alignment);
}
