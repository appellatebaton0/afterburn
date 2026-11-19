shader_type canvas_item;

uniform float threshold = 0.0;

uniform sampler2D overlay_texture;
uniform float overlay_opacity = 0.0;

uniform float amplitude = 0.3;
uniform float speed = 0.5;
uniform float frequency = 1.3;

// Stretches the threshold so the wave is fully offscreen
// at 0.0 and fully covering at 1.0. Accounts for amplitude.
float get_threshold()
{
	return (1. + 2. * amplitude) * ((1. - threshold) - 0.5) + 0.5;
}

void fragment()
{
	
	float height = amplitude * sin((frequency * UV.x) + (speed * TIME));
	
	if (height + get_threshold() < UV.y)
	{
		COLOR = mix(COLOR, texture(overlay_texture, UV), overlay_opacity);
	}
}