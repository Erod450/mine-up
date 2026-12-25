//shader_type canvas_item;
//
//uniform sampler2D noise_texture : repeat_enable;
//uniform vec2 scroll = vec2(0.025, 0.025);
//uniform float base_strenght = 0.005;
//uniform float strength = 0.007;
//
//void fragment() {
	//vec2 uv_with_time = UV + (scroll * TIME/vec2(3, 3));
	//
	//vec2 offset = (texture(noise_texture, uv_with_time).rg-0.5) * strength;
	//
	//vec4 realtex = texture(TEXTURE, UV + offset + 0.004);
	//
	//COLOR = realtex;
//}

shader_type canvas_item;

uniform vec2 rect_size = vec2(1600.0, 640.0);

// Pixelizace: velikost jednoho "pixelu" v px. Mělo by dělit 32 (1, 2, 4, 8, 16)
uniform float pixel_size = 2.0;

// Barvy a hloubka (zelená)
uniform vec4 shallow_color : source_color = vec4(0.30, 0.80, 0.40, 0.65);
uniform vec4 deep_color : source_color = vec4(0.02, 0.30, 0.12, 0.92);
uniform float depth_fade = 300.0;
uniform int color_bands = 5;           // počet barevných pásů podle hloubky

// Vlny
uniform float wave_amplitude = 4.0;
uniform float wave_speed = 2.0;
uniform float wave_freq = 0.03;

// Pěna
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 0.8);
uniform float foam_width = 4.0;

// Volitelná textura
uniform bool use_texture = false;
uniform sampler2D water_tex : source_color, repeat_enable, filter_nearest;
uniform float tex_size_px = 128.0;
uniform vec2 tex_scroll = vec2(0.03, -0.05);
uniform float tex_strength = 0.5;

void fragment() {
	// Zaokrouhlení na pixelovou mřížku (střed pixelu)
	vec2 px = (floor(UV * rect_size / pixel_size) + 0.5) * pixel_size;

	// Hladina (vlny se počítají už z pixelizovaných souřadnic -> schodovitý okraj)
	float wave = sin(px.x * wave_freq + TIME * wave_speed) * wave_amplitude
			   + sin(px.x * wave_freq * 2.3 - TIME * wave_speed * 1.3) * wave_amplitude * 0.5;
	float surface_y = wave_amplitude * 2.0 + wave;

	float d = px.y - surface_y;
	if (d < 0.0) {
		discard;   // ostrá hrana, žádné vyhlazování
	}

	// Barva po pásech
	float depth = clamp(d / depth_fade, 0.0, 1.0);
	float banded = floor(depth * float(color_bands)) / float(color_bands - 1);
	banded = clamp(banded, 0.0, 1.0);
	vec4 col = mix(shallow_color, deep_color, banded);

	// Textura (souřadnice zaokrouhlené na pixelovou mřížku)
	if (use_texture) {
		vec2 tuv = px / tex_size_px + tex_scroll * TIME;
		tuv = floor(tuv * tex_size_px / pixel_size) * pixel_size / tex_size_px;
		vec4 t = texture(water_tex, tuv);
		col.rgb = mix(col.rgb, t.rgb, tex_strength);
	}

	// Pěna (tvrdá hrana)
	if (d < foam_width) {
		col.rgb = mix(col.rgb, foam_color.rgb, foam_color.a);
		col.a = max(col.a, foam_color.a);
	}

	COLOR = col;
}
