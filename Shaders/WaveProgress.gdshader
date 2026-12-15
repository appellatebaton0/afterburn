shader_type canvas_item;

uniform float threshold :hint_range(0.0, 1.0, 0.01) = 0.0;

uniform vec4 overlay_color : source_color;
uniform float overlay_opacity = 0.0;

uniform vec4 border_color : source_color;
uniform float border_width = 0.5;

uniform float amplitude = 0.3;
uniform float speed = 0.5;
uniform float frequency = 1.3;

// Stretches the threshold so the wave is fully offscreen
// at 0.0 and fully covering at 1.0. Accounts for amplitude.
float get_threshold()
{
	return (1. + 2. * (amplitude + border_width)) * ((1. - threshold) - 0.5) + 0.5;
}

void fragment()
{
	
	float height = amplitude * sin((frequency * UV.x) + (speed * TIME));
	
	height += get_threshold();
	
	if (height < UV.y)
	{
		if (abs(height - UV.y) < border_width)
		{
			COLOR = mix(COLOR, border_color, overlay_opacity);
		}
		else
		{
			COLOR = mix(COLOR, overlay_color, overlay_opacity);
		}
		
		
	}
}