shader_type spatial;
// One surface for every stolen item: glaze, plastic, metal, wood, clay, cloth.
// Vertex color red = open to the air (dark in creases), green = sharp edge (where paint wears off).

uniform vec3 tint : source_color = vec3(1.0);
uniform sampler2D picture : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D noise : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float roughness = 0.5;
uniform float coat = 0.0;
uniform float shine = 0.0; // 1 = polished metal
uniform float fuzz = 0.0; // 1 = plush
uniform float grain = 0.1; // how much the noise shades the color
uniform vec3 grain_size = vec3(6.0);
uniform float bumps = 0.0;
uniform vec4 wear : source_color = vec4(0.0); // what shows under the paint, and how much
uniform float glow = 0.0;
uniform float lamp = 0.0; // 1 = a shade with a bulb behind it
uniform float age = 0.0; // more = more bare patches

varying vec3 spot;
varying vec3 facing;

void vertex() {
	spot = VERTEX;
	facing = NORMAL;
}

float grit(vec3 at, vec3 side) {
	return texture(noise, at.zy).r * side.x + texture(noise, at.xz).r * side.y + texture(noise, at.xy).r * side.z;
}

void fragment() {
	vec3 side = abs(normalize(facing));
	side = side * side * side;
	side /= side.x + side.y + side.z;
	float fine = grit(spot * grain_size, side);
	float coarse = grit(spot * 3.1 + 0.37, side);

	vec3 paint = tint * texture(picture, UV).rgb;
	paint *= 1.0 + (fine - 0.5) * 2.0 * grain + (coarse - 0.5) * 0.1 * (1.0 - shine * 0.75);
	float bare = smoothstep(0.45, 0.62, COLOR.g * 0.75 + age + (fine + coarse - 1.0) * 0.9) * wear.a;
	paint = mix(paint, wear.rgb, bare);

	if (bumps > 0.0) {
		// Tilt the normal along the slope of the noise.
		vec3 slope = dFdx(VERTEX) * dFdx(fine) / max(dot(dFdx(VERTEX), dFdx(VERTEX)), 1e-9)
				+ dFdy(VERTEX) * dFdy(fine) / max(dot(dFdy(VERTEX), dFdy(VERTEX)), 1e-9);
		NORMAL = normalize(NORMAL - slope * bumps * 0.001);
	}

	// The rooms have no reflections, so shiny things get a painted one: floor, dark horizon, bright windows.
	vec3 mirror = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float up = mirror.y + (coarse - 0.5) * 0.04;
	float around = atan(mirror.x, mirror.z);
	float window = smoothstep(0.22, 0.32, up) * smoothstep(0.86, 0.76, up) * smoothstep(-0.1, 0.25, sin(around * 3.0 + 0.6));
	float room = mix(0.72, 1.0, smoothstep(-0.9, -0.15, up)) + 0.6 * smoothstep(0.1, 0.7, up);
	room *= 1.0 - 0.62 * smoothstep(0.2, 0.0, abs(up - 0.02));
	float edge_on = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	paint = mix(paint, pow(paint, vec3(1.25)) * room + (paint * 0.75 + 0.2) * window * 0.8, shine * (1.0 - bare * 0.5));
	paint += vec3(0.9, 0.95, 1.0) * window * coat * (0.05 + edge_on * 0.35) * (1.0 - shine);

	// Creases go dark but keep their color.
	float open = clamp(COLOR.r, 0.0, 1.0);
	paint *= pow(vec3(max(open, 0.02)), 0.75 + (1.0 - clamp(tint, 0.0, 1.0)) * 0.5);

	ALBEDO = clamp(paint, 0.0, 1.0);
	ROUGHNESS = clamp(roughness + bare * 0.25 + (fine - 0.5) * 0.12, 0.05, 1.0);
	METALLIC = shine * 0.35;
	SPECULAR = 0.5 + shine * 0.3;
	CLEARCOAT = coat * (1.0 - bare);
	CLEARCOAT_ROUGHNESS = 0.08;
	RIM = fuzz * 0.55;
	RIM_TINT = 0.75;
	AO = mix(1.0, open, 0.6);
	EMISSION = paint * glow;
	if (lamp > 0.0) {
		float near = smoothstep(0.0, 0.5, UV.y) * smoothstep(1.0, 0.5, UV.y);
		EMISSION = paint * paint * mix(vec3(0.55, 0.2, 0.05), vec3(1.25, 0.8, 0.36), near) * lamp;
	}
}
