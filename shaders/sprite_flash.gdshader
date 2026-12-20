shader_type canvas_item;

uniform float flash = 0.0;                 // 0..1
uniform vec4  flash_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
    vec4 c = texture(TEXTURE, UV);
    // Cool reflected light in the shadows, warm brass highlights.
    float light = smoothstep(0.04, 0.82, c.r);
    c.rgb += mix(vec3(0.02, 0.055, 0.14), vec3(0.05, 0.08, 0.025), light);
    c.rgb = mix(c.rgb, flash_color.rgb, clamp(flash, 0.0, 1.0));
    COLOR = c; // simple sprite tint, preserves alpha
}
