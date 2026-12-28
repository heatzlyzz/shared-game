shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Flakes that sink and sway. INSTANCE_CUSTOM holds four random numbers.

uniform float height = 12.0;
uniform vec4 dry = vec4(0.0);
uniform float roof = 0.0;
varying float shown;

void vertex() {
	vec4 dice = INSTANCE_CUSTOM;
	vec3 home = MODEL_MATRIX[3].xyz;
	float fall = fract(TIME * (0.055 + 0.045 * dice.y) + dice.x);
	vec3 at = home + vec3(sin(TIME * 0.7 + dice.z * 6.3) * 0.7 + fall * 1.8, height * (1.0 - fall), cos(TIME * 0.6 + dice.w * 6.3) * 0.7);
	bool inside = at.x > dry.x && at.x < dry.z && at.z > dry.y && at.z < dry.w && at.y < roof;
	shown = inside ? 0.0 : smoothstep(0.0, 0.04, fall) * (1.0 - smoothstep(0.97, 1.0, fall));
	float size = inside ? 0.0 : 0.5 + dice.y;
	vec3 seen = at + (INV_VIEW_MATRIX * vec4(VERTEX * size, 0.0)).xyz;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(seen, 1.0)).xyz;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}

void fragment() {
	ALBEDO = vec3(0.92, 0.96, 1.0);
	EMISSION = vec3(0.16, 0.2, 0.3);
	ALPHA = smoothstep(0.5, 0.12, distance(UV, vec2(0.5))) * shown * 0.9;
}
