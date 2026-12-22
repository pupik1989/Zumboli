shader_type canvas_item;
// A picture as a sticker: fitted into the square, with a white paper rim and a soft shadow under it.

// The painted part of the picture (0..1 of the texture): its middle, and the square around it.
uniform vec2 middle = vec2(0.5);
uniform vec2 span = vec2(1.0);
uniform float lift = 0.0;

const float MARGIN = 1.2;
const float RIM = 0.034;

float paint(sampler2D tex, vec2 p) {
	vec2 uv = middle + (p - 0.5) * span;
	vec2 inside = step(vec2(0.0), uv) * step(uv, vec2(1.0));
	return texture(tex, uv).a * inside.x * inside.y;
}

float rim(sampler2D tex, vec2 p) {
	float a = paint(tex, p);
	for (int i = 0; i < 12; i++) {
		float angle = float(i) * 0.5235988;
		a = max(a, paint(tex, p + vec2(cos(angle), sin(angle)) * RIM));
	}
	return smoothstep(0.25, 0.6, a);
}

void fragment() {
	vec2 p = (UV - 0.5) * MARGIN + 0.5;
	vec4 picture = texture(TEXTURE, middle + (p - 0.5) * span);
	picture.a = paint(TEXTURE, p);
	float paper = rim(TEXTURE, p);
	float shadow = rim(TEXTURE, p - vec2(0.0, 0.018 + 0.025 * lift)) * (0.24 - 0.06 * lift);
	vec3 face = mix(vec3(1.0), picture.rgb, picture.a);
	float a = paper + shadow * (1.0 - paper);
	COLOR = vec4(mix(vec3(0.12, 0.1, 0.2), face, paper / max(a, 0.001)), a);
}
