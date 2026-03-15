shader_type canvas_item;
render_mode unshaded;

uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 0.0, 1.0);
uniform float outline_width : hint_range(0.0, 5.0) = 1.0;

void vertex() {
    // Expand vertex bounds to prevent outline clipping
    VERTEX += normalize(VERTEX) * outline_width;
}

void fragment() {
    vec4 sprite_color = texture(TEXTURE, UV);

    if (sprite_color.a > 0.0) {
        // Already opaque — draw sprite, no outline here
        COLOR = sprite_color;
    } else {
        // Check if any neighbor within outline_width has alpha > 0
        vec2 pixel = TEXTURE_PIXEL_SIZE * outline_width;
        float neighbor_a = 0.0;
        neighbor_a += texture(TEXTURE, UV + vec2(pixel.x, 0.0)).a;
        neighbor_a += texture(TEXTURE, UV + vec2(-pixel.x, 0.0)).a;
        neighbor_a += texture(TEXTURE, UV + vec2(0.0, pixel.y)).a;
        neighbor_a += texture(TEXTURE, UV + vec2(0.0, -pixel.y)).a;
        neighbor_a += texture(TEXTURE, UV + vec2(pixel.x, pixel.y)).a;
        neighbor_a += texture(TEXTURE, UV + vec2(-pixel.x, pixel.y)).a;
        neighbor_a += texture(TEXTURE, UV + vec2(pixel.x, -pixel.y)).a;
        neighbor_a += texture(TEXTURE, UV + vec2(-pixel.x, -pixel.y)).a;

        if (neighbor_a > 0.0) {
            COLOR = outline_color;
        } else {
            COLOR = sprite_color;
        }
    }
}
