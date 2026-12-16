shader_type canvas_item;

uniform float threshold :hint_range(0.0, 1.0, 0.01) = 0.0;

uniform vec4 overlay_color : source_color;
uniform vec4 danger_overlay_color : source_color;
uniform float overlay_opacity = 0.0;

uniform vec4 border_color : source_color;
uniform vec4 danger_border_color : source_color;
uniform float border_width = 0.5;

uniform float amplitude = 0.3;
uniform float speed = 0.5;
uniform float frequency = 1.3;
uniform float blink_speed = 1.2;

uniform vec2[8] points;
uniform float bubble_speed = 0.0;
uniform vec2 stretch;

float dist(vec2 from, vec2 to)
{
	vec2 diff = from - to;
	return sqrt(pow(diff.x * stretch.x, 2.) + pow(diff.y * stretch.y, 2.));
}

float closest_dist(vec2 to){
	
	float min_dist = 1000.0;
	for (int i = 0; i < points.length(); i++)
	{
		min_dist = min(min_dist, dist(to, points[i]));
	}
	
	return min_dist;
}

// Stretches the threshold so the wave is fully offscreen
// at 0.0 and fully covering at 1.0. Accounts for amplitude.
float get_threshold()
{
	return (1. + 2. * (amplitude + border_width)) * ((1. - threshold) - 0.5) + 0.5;
}

bool is_danger()
{
	return threshold < 0.3 && mod(blink_speed * TIME, 1) > 0.5;
}

void fragment()
{
	
	float height = amplitude * sin((frequency * UV.x) + (speed * TIME));
	
	height += get_threshold();
	
	if (height < UV.y)
	{
		vec4 real_bord_color = is_danger() ? danger_border_color : border_color;
		if (abs(height - UV.y) < border_width)
		{
			COLOR = mix(COLOR, real_bord_color, overlay_opacity);
		}
		else
		{
			vec4 real_color = is_danger() ? danger_overlay_color : overlay_color;
			COLOR = mix(COLOR, real_color, overlay_opacity);
		}
		
		
		float bubble_dist = closest_dist(mod(UV + vec2(0., bubble_speed * TIME), vec2(1.0)));
		if (bubble_dist < 0.2 && bubble_dist > 0.15)
		{
			COLOR = real_bord_color;
		}
		
		//COLOR.rgb = vec3(bubble_dist);
	}
	
	
}