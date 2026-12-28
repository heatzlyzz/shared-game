shader_type spatial;
render_mode cull_disabled;
#include "common.gdshaderinc"

void fragment() {
	float n = cloud(UV * 2.0 + COLOR.a);
	vec3 col = to_linear(COLOR.rgb) * (0.7 + 0.5 * n + 0.3 * (COLOR.a - 0.5));
	ALBEDO = col;
	BACKLIGHT = col * 0.6;
	ROUGHNESS = 0.45;
}
