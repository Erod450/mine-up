shader_type canvas_item;

uniform sampler2D noise_texture : repeat_enable;
uniform vec2 scroll = vec2(0.025, 0.025);
uniform float base_strenght = 0.002;
uniform float strength = 0.002;

void fragment() {
	vec2 uv_with_time = UV + (scroll * TIME/vec2(3, 3));
	
	vec2 offset = (texture(noise_texture, uv_with_time).rg-0.5) * strength;
	
	vec4 realtex = texture(TEXTURE, UV + offset);
	
	COLOR = realtex;
}
