shader_type spatial;
render_mode cull_disabled;
// Leaves, grass and washing that move in the wind.

uniform vec4 color : source_color = vec4(0.2, 0.42, 0.2, 1.0);
uniform float strength = 0.012;
uniform float hang = 0.0; // above zero: cloth on a line at this height; it swings at the bottom
varying vec3 world;

float hash(vec3 p) { return fract(sin(dot(floor(p), vec3(127.1, 311.7, 74.7))) * 43758.5453); }

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float free = hang > 0.0 ? max(hang - VERTEX.y, 0.0) * 1.4 : min(VERTEX.y, 3.5);
	float gust = 0.6 + 0.4 * sin(TIME * 0.5 + world.x * 0.12);
	vec3 push = vec3(sin(TIME * 1.3 + world.x * 0.8 + world.z * 0.4), 0.0, cos(TIME * 1.1 + world.z * 0.9)) * free;
	push += vec3(sin(TIME * 3.7 + world.y * 5.0 + world.x * 4.0), cos(TIME * 4.3 + world.z * 5.0), 0.0) * 0.5 * min(free, 1.0);
	VERTEX += (inverse(MODEL_MATRIX) * vec4(push * strength * gust, 0.0)).xyz;
}

void fragment() {
	float spot = hash(world * 7.0 + 0.5);
	vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	if (hang == 0.0) { NORMAL = normalize(mix(NORMAL, up, 0.35)); }
	ALBEDO = color.rgb * (0.85 + 0.3 * spot);
	BACKLIGHT = color.rgb * 0.35;
	ROUGHNESS = 0.75;
	SPECULAR = 0.3;
}
