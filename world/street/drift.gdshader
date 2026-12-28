shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Many tiny things that fly by themselves. mode 0: moths round a lamp, 1: fireflies, 2: falling leaves.
// Each copy stands at its home; INSTANCE_CUSTOM holds four random numbers.

uniform int mode = 0;
varying vec4 dice;

void vertex() {
	dice = INSTANCE_CUSTOM;
	float t = TIME + dice.x * 50.0;
	vec3 home = MODEL_MATRIX[3].xyz;
	vec3 to = vec3(0.0);
	vec3 point = VERTEX;
	if (mode == 0) {
		float r = 0.3 + 0.4 * dice.y + 0.12 * sin(t * 5.0);
		to = vec3(cos(t * (2.0 + dice.z * 2.0)) * r, sin(t * 2.7 + dice.w * 6.0) * 0.3, sin(t * (2.3 + dice.z * 2.0)) * r);
		point.y += abs(point.x) * sin(t * 28.0) * 1.4; // wing beat
	} else if (mode == 1) {
		to = vec3(sin(t * 0.31 + dice.y * 6.0), 0.5 * sin(t * 0.47 + dice.z * 6.0), cos(t * 0.27 + dice.w * 6.0)) * 0.9;
	} else {
		float fall = fract(t * 0.035 + dice.y);
		to = vec3(sin(t * 0.9) * 0.6 + fall * 1.6, -home.y * fall, cos(t * 0.7 + dice.z * 6.0) * 0.5);
		float c = cos(t * 2.0 + dice.w * 6.0); float s = sin(t * 2.0 + dice.w * 6.0);
		point.yz = mat2(vec2(c, s), vec2(-s, c)) * point.yz;
	}
	if (mode == 1) {
		VERTEX = (inverse(MODEL_MATRIX) * vec4(home + to + (INV_VIEW_MATRIX * vec4(point, 0.0)).xyz, 1.0)).xyz;
	} else {
		VERTEX = (inverse(MODEL_MATRIX) * vec4(home + to + point, 1.0)).xyz;
	}
}

void fragment() {
	if (mode == 0) {
		ALBEDO = vec3(0.95, 0.88, 0.72);
		EMISSION = vec3(0.5, 0.4, 0.24);
	} else if (mode == 1) {
		float dot_ = smoothstep(0.5, 0.0, distance(UV, vec2(0.5)));
		ALBEDO = vec3(0.0);
		EMISSION = vec3(0.85, 1.0, 0.3) * 3.0;
		ALPHA = dot_ * dot_ * smoothstep(0.1, 0.8, sin(TIME * 1.4 + dice.x * 40.0));
	} else {
		if (abs(UV.x - 0.5) > 0.5 * sin(UV.y * PI)) { discard; }
		ALBEDO = mix(vec3(0.75, 0.32, 0.08), vec3(0.8, 0.58, 0.14), dice.z);
	}
}
