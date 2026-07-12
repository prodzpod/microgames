shader_type canvas_item;

uniform vec4 color1 : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 color2 : source_color = vec4(0.9, 0.9, 0.9, 1.0);

uniform float count = 8.0;
uniform float speed = 1.5;
uniform float amp = 0.12;
uniform float freq = 2.0;

void fragment() {
    vec2 uv = UV;
    float t = TIME * speed;
    float wave = sin((uv.x * freq * PI * 2.0) + t) * amp;
    float index = floor(uv.y * count);
	float stripe = step(0.5, fract(uv.y * count + wave));
	COLOR = mix(color1, color2, stripe);
}