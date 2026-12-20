shader_type canvas_item;
// Brings a painted Adventure page to life (PathView): water flows and glints, leaves and grass
// sway in a gusty wind under moving dappled sunlight, lava flows and glows, warm windows flicker.
// What is what comes from the painting's own colours, so every page works without extra pictures.
// Stones, the path and the pads are none of these, so they stay still.
// Over every page soft cloud shadows drift, and white things (snow, frosting, foam) glitter.
// The vertex colour carries the page's fades (alpha) and switches: red 0 = its water is ice and
// stays still; green 0 = no cloud shadows (space); blue = how much white things glitter.

// How far things move, as a part of the page (x, y).
uniform vec2 sway = vec2(0.006, 0.0024);
uniform vec2 flow = vec2(0.0065, 0.002);
// Each page gets its own wind.
uniform float page_seed = 0.0;
// How strongly white things glitter overall (the game backgrounds keep it low: Art.make_living).
uniform float glitter_scale = 1.0;
// Water only counts below this height (0..1 of the picture): a game background's blue sky is not water.
uniform float water_from_y = 0.0;
// 1: cloud shadows fall on everything (Adventure pages). 0: they skip open sky and white clouds, where
// a drifting dark patch reads as a smudge on the screen (game backgrounds are mostly sky: Art.make_living).
uniform float shade_sky = 1.0;

varying vec4 vertex_color;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

// Painted water is a bright blue or turquoise.
float water_amount(vec3 c) {
	return smoothstep(0.12, 0.25, c.b - c.r) * smoothstep(0.45, 0.6, c.b) * step(c.g, c.b + 0.05);
}

// Glowing orange lava.
float lava_amount(vec3 c) {
	return smoothstep(0.8, 0.9, c.r) * smoothstep(0.25, 0.4, c.g) * (1.0 - smoothstep(0.7, 0.8, c.g))
		* (1.0 - smoothstep(0.25, 0.35, c.b));
}

// Warm light in windows and lamps: bright yellow-orange.
float lamp_amount(vec3 c) {
	return smoothstep(0.9, 0.98, c.r) * smoothstep(0.7, 0.85, c.g) * (1.0 - smoothstep(0.55, 0.7, c.b));
}

// Cotton-candy trees and frosting bushes: soft pink or lilac.
float candy_amount(vec3 c) {
	return smoothstep(0.75, 0.85, c.r) * smoothstep(0.03, 0.1, c.b - c.g) * (1.0 - smoothstep(0.9, 0.97, c.g));
}

// Melted chocolate: a dark warm brown.
float choc_amount(vec3 c) {
	return smoothstep(0.08, 0.16, c.r - c.g) * smoothstep(0.02, 0.06, c.g - c.b) * (1.0 - smoothstep(0.5, 0.62, c.r))
		* smoothstep(0.15, 0.25, c.r);
}

// Leaves and grass: green clearly above red and blue.
float leaf_amount(vec3 c) {
	return smoothstep(0.04, 0.14, c.g - max(c.r, c.b));
}

void vertex() {
	// The page's fades (alpha at its edges) come in the vertex colour.
	vertex_color = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec4 base = texture(TEXTURE, uv);
	float water = water_amount(base.rgb) * vertex_color.r * step(water_from_y, uv.y);
	float lava = lava_amount(base.rgb);
	// Candy land (blue switch exactly 0.8): chocolate flows like water, pink trees sway like leaves.
	float candy_land = 1.0 - smoothstep(0.02, 0.06, abs(vertex_color.b - 0.8));
	float choc = choc_amount(base.rgb) * candy_land;
	water = max(water, choc);
	float leaf = max(leaf_amount(base.rgb), candy_amount(base.rgb) * candy_land) * (1.0 - water);
	float t = TIME;
	float gust = 0.55 + 0.45 * noise(vec2(uv.y * 3.0 + t * 0.3, page_seed * 7.0));
	vec2 wind = vec2(sin(t * 1.7 + uv.y * 55.0 + uv.x * 18.0 + page_seed),
		cos(t * 1.3 + uv.x * 47.0 + page_seed)) * sway * gust * leaf;
	vec2 ripple = vec2(sin(uv.y * 160.0 + t * 2.4), sin(uv.x * 90.0 - t * 1.8)) * flow * water
		+ vec2(sin(uv.y * 90.0 + t * 0.9), sin(uv.x * 60.0 - t * 0.7)) * flow * 0.8 * lava;
	vec4 moved = texture(TEXTURE, uv + wind + ripple);
	// Only take the moved colour if it is the same kind of thing (no stone or path pulled along).
	float same = max(max(water_amount(moved.rgb), leaf_amount(moved.rgb)), lava_amount(moved.rgb));
	same = max(same, max(choc_amount(moved.rgb), candy_amount(moved.rgb)) * candy_land);
	vec3 color = mix(base.rgb, moved.rgb, clamp(same * 1.5, 0.0, 1.0));
	// Glints running over the water.
	float glint = noise(vec2(uv.x * 140.0 - t * 1.5, uv.y * 260.0 + t * 0.7));
	color += vec3(1.0) * smoothstep(0.8, 0.95, glint) * (water - choc * 0.6) * 0.5;
	// Lava glows brighter and dimmer in slow waves.
	float heat = noise(uv * vec2(30.0, 50.0) + vec2(t * 0.4, -t * 0.6));
	color += vec3(0.3, 0.1, 0.0) * (heat - 0.3) * lava;
	// Window light flickers softly.
	color *= 1.0 + 0.07 * sin(t * 3.0 + noise(uv * 12.0) * 6.0) * lamp_amount(base.rgb);
	// Dappled sunlight drifting over the leaves.
	float sun = noise(uv * vec2(18.0, 10.0) + vec2(t * 0.15, t * 0.08) + page_seed);
	color *= 1.0 + (sun - 0.5) * 0.22 * leaf;
	// Soft cloud shadows drifting slowly over the whole land.
	float cloud = smoothstep(0.55, 0.85, noise(uv * vec2(2.2, 1.4) + vec2(t * 0.05, t * 0.03) + page_seed));
	float white = smoothstep(0.8, 0.92, min(base.r, min(base.g, base.b)));
	float sky = max(smoothstep(0.65, 0.8, base.b) * smoothstep(0.05, 0.12, base.b - base.r), white);
	color *= 1.0 - 0.2 * cloud * vertex_color.g * mix(1.0 - sky, 1.0, shade_sky);
	// Tiny glints popping on and off on snow, frosting and foam.
	vec2 cell = floor(uv * vec2(140.0, 250.0));
	float h = hash(cell + page_seed);
	float spark = pow(max(0.0, sin(t * 1.6 + h * 60.0)), 16.0) * step(0.86, h);
	color += vec3(0.9) * spark * white * vertex_color.b * glitter_scale;
	COLOR = vec4(color, base.a * vertex_color.a);
}
