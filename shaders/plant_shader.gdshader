shader_type canvas_item;

uniform float wind_strength : hint_range(0.0, 10.0) = 5.0;
uniform float wind_speed : hint_range(0.0, 5.0) = 0.5;
uniform float bend_power : hint_range(0.5, 3.0) = 2;

void fragment() {
	vec2 uv = UV;

	// 0 = spodek, 1 = vršek
	float height = 1.0 - uv.y;

	// Spodek se téměř nehýbe, vršek nejvíc
	float bend = pow(height, bend_power);

	float wind =
		sin(TIME * wind_speed) +
		sin(TIME * wind_speed * 0.47) * 0.35;

	uv.x += wind * bend * wind_strength / 96.0;

	COLOR = texture(TEXTURE, uv);
}