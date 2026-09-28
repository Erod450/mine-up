shader_type canvas_item;

uniform float wind_strength : hint_range(0.0, 10.0) = 4.0;
uniform float wind_speed : hint_range(0.0, 5.0) = 3;
uniform float bend_power : hint_range(0.5, 3.0) = 1.5;

uniform sampler2D noise_texture : repeat_enable;
uniform float ramp_position : hint_range(0.0, 1.0) = 0;
uniform float edge_softness : hint_range(0.0, 0.5) = 0;

void fragment() {
	//klasik
	vec2 uv = UV;

	float height = 1.0 - uv.y;

	float bend = pow(height, bend_power);

	float wind =
		sin(TIME * wind_speed) +
		sin(TIME * wind_speed * 0.47) * 0.35;

	uv.x += wind * bend * wind_strength / 96.0;
	
	//mizeni
	vec4 tex = texture(TEXTURE, uv);
	float noise = texture(noise_texture, UV).r;
	
	float mask = smoothstep(ramp_position, ramp_position + edge_softness, noise);
	
	COLOR = vec4(tex.rgb, tex.a * mask);
}
