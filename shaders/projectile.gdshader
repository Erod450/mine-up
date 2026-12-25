shader_type canvas_item;

uniform sampler2D noise_texture : repeat_enable;
uniform float ramp_position : hint_range(0.0, 1.0) = 0;
uniform float edge_softness : hint_range(0.0, 0.5) = 0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float noise = texture(noise_texture, UV).r;

	float mask = smoothstep(ramp_position, ramp_position + edge_softness, noise);

	COLOR = vec4(tex.rgb, tex.a * mask);
}
