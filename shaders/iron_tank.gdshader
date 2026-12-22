shader_type canvas_item;

uniform float flash = 0.0;
uniform vec4 flash_color = vec4(1.0);
uniform float charge = 0.0;
uniform float exposed = 0.0;
uniform float recoil = 0.0;

void fragment() {
	// Atlas pixels within the cannon sleeve. Keep the hull and turret mount fixed.
	vec2 source_uv = UV;
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	float sleeve = (1.0 - smoothstep(575.0, 680.0, pixel.x))
		* smoothstep(200.0, 210.0, pixel.y)
		* (1.0 - smoothstep(266.0, 280.0, pixel.y));
	source_uv.x -= recoil * sleeve * 32.0 * TEXTURE_PIXEL_SIZE.x;
	vec4 c = texture(TEXTURE, source_uv);
	float ember = smoothstep(0.18, 0.6, c.r - c.b) * smoothstep(0.55, 0.9, c.r);
	c.rgb += vec3(0.02, 0.04, 0.08) * (1.0 - c.r);
	c.rgb = mix(c.rgb, vec3(1.0, 0.94, 0.58), ember * (0.5 * charge + 0.35 * exposed));
	c.rgb = mix(c.rgb, c.rgb * vec3(1.16, 1.08, 0.65), exposed);
	c.rgb = mix(c.rgb, flash_color.rgb, clamp(flash, 0.0, 1.0));
	COLOR = c;
}
