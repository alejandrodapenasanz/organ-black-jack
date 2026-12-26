shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_image : hint_screen_texture, filter_linear;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float clock_time = 0.0;
void fragment() {
	vec2 p = SCREEN_UV;
	vec2 step_uv = SCREEN_PIXEL_SIZE * 2.0;
	vec3 base = texture(screen_image, p).rgb;
	vec3 dx = texture(screen_image, p + vec2(step_uv.x, 0)).rgb - texture(screen_image, p - vec2(step_uv.x, 0)).rgb;
	vec3 dy = texture(screen_image, p + vec2(0, step_uv.y)).rgb - texture(screen_image, p - vec2(0, step_uv.y)).rgb;
	float edge = clamp(length(dx) + length(dy), 0.0, 1.0);
	float luminance = dot(base, vec3(.299, .587, .114));
	float scan = .94 + .06 * sin(FRAGCOORD.y * 1.5 + clock_time * 8.0);
	vec3 vision = (vec3(.07, .42, .32) * luminance * 2.1 + vec3(.35, .95, .74) * edge) * scan;
	COLOR = vec4(mix(base, vision, strength), 1.0);
}
