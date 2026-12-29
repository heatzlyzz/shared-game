shader_type spatial;
render_mode depth_draw_opaque, cull_back;
// Harbor water at night: slow swell, small ripples, a long glitter under the moon, and foam round whatever stands in it.

uniform sampler2D ripples : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 deep : source_color = vec3(0.02, 0.15, 0.21);
uniform vec3 shallow : source_color = vec3(0.07, 0.4, 0.42);
varying vec3 world;
varying float swell;

float wave(vec2 p, float t) {
	return sin(p.x * 0.32 + t * 0.7) * 0.5 + sin(p.y * 0.45 - t * 0.55 + p.x * 0.12) * 0.35 + sin((p.x + p.y) * 0.9 + t * 1.1) * 0.15;
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	swell = wave(world.xz, TIME);
	VERTEX.y += swell * 0.07;
}

void fragment() {
	vec2 p = world.xz;
	vec3 a = texture(ripples, p * 0.085 + vec2(TIME * 0.011, TIME * 0.017)).xyz * 2.0 - 1.0;
	vec3 b = texture(ripples, p * 0.21 - vec2(TIME * 0.022, TIME * 0.009)).xyz * 2.0 - 1.0;
	float far = length(CAMERA_POSITION_WORLD - world);
	vec2 tilt = (a.xy + b.xy * 0.8) * mix(0.3, 0.07, smoothstep(8.0, 70.0, far));
	vec3 up = normalize(vec3(tilt.x, 1.0, tilt.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(up, 0.0)).xyz);
	// painted crests, thin and curly
	float crest = smoothstep(0.62, 0.7, a.x * 0.5 + b.y * 0.6 + swell * 0.28 + 0.22) * smoothstep(60.0, 12.0, far);
	// lighter by the quay
	float near = smoothstep(16.0, 0.0, 9.0 - p.y) * step(p.y, 9.2);
	float lap = smoothstep(0.55, 0.15, 9.0 - p.y + a.x * 0.45 + 0.12 * sin(TIME * 1.3 + p.x * 0.7)) * step(p.y, 9.2);
	ALBEDO = mix(mix(deep, shallow, near * 0.6 + swell * 0.1 + 0.12), vec3(0.62, 0.82, 0.84), max(crest * 0.42, lap * 0.7));
	EMISSION = ALBEDO * 0.07;
	ROUGHNESS = mix(0.09, 0.6, max(crest, lap));
	SPECULAR = 0.7;
	METALLIC = 0.0;
}
