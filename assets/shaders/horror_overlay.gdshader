shader_type canvas_item;

// Full-screen horror filter: vignette, film grain, scanlines, a red pulse for
// damage and a slow flicker. Reads the screen so it tints what is below it.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float damage : hint_range(0.0, 1.0) = 0.0;
uniform float dread : hint_range(0.0, 1.0) = 0.0;
uniform float grain : hint_range(0.0, 0.3) = 0.08;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	// Dread makes the picture breathe and split slightly.
	float wobble = dread * 0.0025 * sin(TIME * 1.7 + uv.y * 9.0);
	vec3 col;
	col.r = texture(screen_texture, uv + vec2(wobble + dread * 0.002, 0.0)).r;
	col.g = texture(screen_texture, uv + vec2(wobble, 0.0)).g;
	col.b = texture(screen_texture, uv - vec2(wobble + dread * 0.002, 0.0)).b;
	// Desaturate toward a sick, cold palette and push reds.
	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(luma) * vec3(1.05, 0.92, 0.88), 0.35);
	col.r += col.r * 0.08;
	// Vignette tightens with dread.
	vec2 d = uv - 0.5;
	float vig = smoothstep(0.85 - dread * 0.2, 0.25, length(d * vec2(1.0, 0.75)));
	col *= mix(0.25, 1.0, vig);
	// Scanlines and grain.
	col *= 0.93 + 0.07 * sin(FRAGCOORD.y * 1.6);
	col += (hash(uv * 911.0 + fract(TIME * 13.0)) - 0.5) * grain;
	// Flicker.
	float flick = step(0.985 - dread * 0.03, hash(vec2(floor(TIME * 18.0), 3.1)));
	col *= 1.0 - flick * 0.35;
	// Damage: red flood from the edges.
	col = mix(col, vec3(0.55, 0.0, 0.03), damage * (0.25 + 0.6 * (1.0 - vig)));
	COLOR = vec4(col, 1.0);
}
