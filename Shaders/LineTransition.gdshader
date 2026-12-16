shader_type canvas_item;
/** Makes lines that slide across the screen.
https://www.desmos.com/calculator/0eomyysmxz */ 

/** The current progress in the transition, ranging 0.0 - 1.0 */
uniform float threshold :hint_range(0.0, 1.0, 0.1) = 0.5;

/** The number of vertical bars there are.*/
uniform int bars = 24;

/** The offset of each bar's width. Effectively how long the entire screen is black. */
uniform float width_offset = 0.2;
/** A multiplier to the noise used for the width. Effectively how varying the widths are.*/
uniform float width_scale = 0.6;

/** How much of each bar is a fade on each end.*/
uniform float fade = 0.2;

/** The easing applied to the threshold. */
uniform float easing = 0.5;

uniform sampler2D noise;

float warp(float x, float amount)
{
	return (1. + 2. * amount) * (x - 0.5) + 0.5;
}

float ease(float x, float amount)
{
	float a = (1. - pow(abs(1. - 2. * x), amount)) / 2.;
	float b = (pow(abs(2. * x - 1.), amount) + 1.) / 2.;
	
	if (x < 0.5)
	{
		return min(a,b);
	}
	else
	{
		return max(a,b);
	}
}

void fragment() {
	
	COLOR.a = 0.0;
	
	vec2 bar_vector = vec2(0.0, UV.y);
	bar_vector.y *= float(bars);
	bar_vector = floor(bar_vector);
	bar_vector.y /= float(bars);
	
	// Use the noise to make a random width.
	float width = texture(noise, vec2(bar_vector), 0.0).r;
	width = (width * width_scale) + width_offset;
	
	// Draw a bar with the above width at the snapped height,
	// offset so that at 0.0 its right edge is at 0, at 1.0
	// its left edge is at one, and at 0.5 it's in the center.
	float center_dist = abs(UV.x - warp(ease(threshold, easing), width_scale + width_offset));
	if (center_dist < width)
	{
		COLOR.a = 1.0;
		
		if (center_dist > width - fade)
		{
			COLOR.a = abs(center_dist - width) / fade;
		}
	}
	
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}