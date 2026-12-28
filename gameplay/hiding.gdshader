shader_type canvas_item;
// Looking out through the crack of a wardrobe, or from under a bed.
uniform float amount = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float wide = mix(1.6, 0.62, amount);
	float tall = mix(1.6, 0.8, amount);
	float edge = max(abs(p.x) / wide, abs(p.y + 0.02 * sin(p.x * 6.0)) / tall);
	float dark = smoothstep(0.8, 1.05, edge);
	COLOR = vec4(0.03, 0.03, 0.07, dark * 0.96 * smoothstep(0.0, 0.3, amount));
}
