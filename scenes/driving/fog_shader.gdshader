shader_type canvas_item;

uniform float fog_intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec3 fog_color : source_color = vec3(0.5, 0.5, 0.55);

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	
	// Efecto niebla: mezcla con color de niebla + ruido para textura
	float noise = sin(UV.x * 50.0 + TIME * 2.0) * sin(UV.y * 30.0 - TIME * 1.5) * 0.5 + 0.5;
	float vignette = 1.0 - length(UV - vec2(0.5)) * 1.2;
	
	float fog_alpha = fog_intensity * (0.7 + noise * 0.3) * vignette;
	
	COLOR = mix(base, vec4(fog_color, 1.0), fog_alpha);
	COLOR.a = base.a * (1.0 - fog_alpha * 0.5);
}