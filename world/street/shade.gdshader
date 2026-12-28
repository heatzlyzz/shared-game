shader_type spatial;
render_mode unshaded, shadows_disabled;
// Grandpa's shadow: now and then someone in a nightcap shuffles past the window.

uniform float offset = 0.0;

void fragment() {
	float t = mod(TIME + offset, 34.0) / 11.0; // on screen for a third of the time
	float way = mod(floor((TIME + offset) / 34.0), 2.0) * 2.0 - 1.0;
	vec2 p = vec2((UV.x - 0.5) * way - (t * 2.4 - 1.2), 1.0 - UV.y + 0.02 * sin(TIME * 5.0));
	float body = step(length(vec2(p.x / 0.27, max(p.y - 0.18, 0.0) / 0.32)), 1.0);
	float head = step(length((p - vec2(0.02, 0.6)) / vec2(0.13, 0.15)), 1.0);
	float nose = step(length((p - vec2(0.16, 0.57)) / vec2(0.055, 0.04)), 1.0);
	vec2 c = p - vec2(-0.02, 0.68);
	float hat = step(0.0, c.y) * step(abs(c.x + c.y * 0.35), 0.13 * (1.0 - c.y / 0.27)) + step(length(c - vec2(-0.11, 0.24)), 0.04);
	float shape = clamp(body + head + nose + hat, 0.0, 1.0) * step(t, 1.0);
	ALBEDO = vec3(0.16, 0.07, 0.03);
	ALPHA = shape * 0.85;
}
