shader_type spatial;
render_mode unshaded, shadows_disabled;
// Lamp bulbs, candle tips and standby lights.
uniform float strength = 3.0;

void fragment() {
	ALBEDO = COLOR.rgb * COLOR.rgb * strength;
}
