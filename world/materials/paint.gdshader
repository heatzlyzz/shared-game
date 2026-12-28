shader_type spatial;
#include "common.gdshaderinc"
// Plain painted, glazed or cardboard surface in the piece's own colour.
uniform float roughness = 0.45;
uniform float metallic = 0.0;
uniform float unevenness = 0.18;

void fragment() {
	float n = cloud(UV * 0.9 + COLOR.a * 3.0);
	ALBEDO = to_linear(COLOR.rgb) * (1.0 - unevenness * 0.5 + unevenness * n);
	ROUGHNESS = clamp(roughness + (n - 0.5) * 0.25, 0.04, 1.0);
	METALLIC = metallic;
}
