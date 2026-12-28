shader_type canvas_item;
// Night-vision look for the security cameras.

uniform float strength = 1.0;

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	float light = pow(dot(c, vec3(0.3, 0.55, 0.15)), 0.62) * 1.25;
	vec3 night = light * mix(vec3(0.25, 0.95, 0.55), c * 1.6 + 0.12, 0.35);
	night *= 0.9 + 0.1 * sin(UV.y * 540.0);
	night += 0.045 * (fract(sin(dot(UV + fract(TIME), vec2(12.9898, 78.233))) * 43758.5453) - 0.5);
	night += 0.05 * smoothstep(0.03, 0.0, abs(fract(TIME * 0.17) - UV.y));
	vec2 v = UV - 0.5;
	night *= 1.0 - 0.9 * dot(v, v);
	COLOR = vec4(mix(c, night, strength), 1.0);
}
