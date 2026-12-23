shader_type canvas_item;

uniform bool collectible = true;
varying vec2 local_uv;
varying vec2 atlas_uv;

void vertex() {
	// Expand the quad for the halo, keeping the original sprite scale.
	float expansion = collectible ? 2.35 : 1.0;
	local_uv = sign(VERTEX) * expansion;
	atlas_uv = UV + VERTEX * TEXTURE_PIXEL_SIZE * (expansion - 1.0);
	VERTEX *= expansion;
}

void fragment() {
	vec4 paint = texture(TEXTURE, atlas_uv);
	if (max(abs(local_uv.x), abs(local_uv.y)) <= 1.0 && paint.a > 0.68) {
		float gray = dot(paint.rgb, vec3(0.299, 0.587, 0.114));
		vec3 muted = mix(vec3(gray), paint.rgb, 0.53);
		COLOR = vec4(muted * vec3(0.80, 0.86, 0.97), 1.0);
	} else {
		float pulse = 0.5 + 0.5 * sin(TIME * 3.1);
		float haze = 1.0 - smoothstep(0.8, 1.75 + 0.5 * pulse, length(local_uv));
		COLOR = vec4(1.0, 0.88, 0.61, collectible ? haze * (0.09 + pulse * 0.33) : 0.0);
	}
}
