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

float cloud_height(vec2 p, vec2 fluff) {
	vec2 base = texture(field, p).rg;
	vec2 detail = texture(field, p * 3.0 + vec2(0.31, 0.47)).rg;
	return dot(base, vec2(0.65, 0.21)) + dot(detail, vec2(0.08, 0.06))
		+ 0.055 * (fluff.x + fluff.y - 1.0);
}

vec3 clouds(vec3 d, vec3 sky, float alignment) {
	// Intersect a curved cloud deck, limiting foreshortening near the horizon.
	float altitude = max(d.y, 0.0);
	vec2 p = d.xz * (0.26 / (sqrt(altitude * altitude + 0.075) + altitude));
	p.x *= mix(1.0, 0.58, wisps);
	p /= cloud_scale;
	vec2 wind = vec2(drift * 2.0, drift);
	p += wind + vec2(0.64, 0.23);
	vec2 fluff = texture(field, p * 8.0 - wind).rg;
	p += (texture(field, p * 2.0 + wind).rg - 0.5) * 0.014;
	float h = cloud_height(p, fluff);
	float edge = 0.995 - coverage;
	float opacity = smoothstep(edge - 0.045, edge + 0.052, h);
	// Probe up the dome and towards the light for a softly scalloped rim.
	vec2 toward = light_dir.xz * 0.45 - d.xz;
	float lit = cloud_height(p + toward * 0.009, fluff);
	float rim = smoothstep(-0.04, 0.075, h - lit);
	float shade = smoothstep(0.0, 0.21, h - edge);
	float glow = pow(alignment, 10.0);
	float light = clamp(0.15 + 0.62 * rim + 0.27 * (1.0 - shade) + 0.2 * glow, 0.0, 1.0);
	vec3 colour = mix(shadow, highlight * mix(1.8, 0.86, moon), light * light);
	colour += highlight * glow * (1.0 - shade) * 0.6;
	return mix(sky, colour, density * opacity * smoothstep(0.025, 0.145, altitude));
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
