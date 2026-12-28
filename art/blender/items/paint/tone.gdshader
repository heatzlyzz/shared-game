shader_type canvas_item;
void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	float g = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(vec3(g), c, 0.95);
	c = mix(c, c * vec3(1.08, 1.0, 0.86) + vec3(0.03, 0.03, 0.02), 0.8);
	float d = sin(UV.x * 37.0 + sin(UV.y * 21.0) * 2.0) * sin(UV.y * 29.0 + sin(UV.x * 17.0) * 2.0);
	COLOR = vec4(c * (0.95 + d * 0.05), 1.0);
}
