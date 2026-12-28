shader_type canvas_item;
// The glass in front of the truck computer: scan lines, darker corners and a reflection.

void fragment() {
	vec2 v = UV - 0.5;
	float lines = 0.07 * step(0.5, fract(FRAGCOORD.y / 4.0));
	float corner = smoothstep(0.3, 0.75, length(v * vec2(1.0, 0.95))) * 0.45;
	float shine = 0.05 * smoothstep(0.02, 0.0, abs(v.x + v.y * 0.5 + 0.33) - 0.035);
	COLOR = vec4(vec3(shine * 8.0), max(lines + corner, 0.0) * (1.0 - step(0.001, shine)) + shine);
}
