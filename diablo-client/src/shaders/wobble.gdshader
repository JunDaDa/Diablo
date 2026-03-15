shader_type canvas_item;

instance uniform float wobble_speed : hint_range(0.5, 3.0) = 1.0;
instance uniform float amplitude : hint_range(0.0, 10.0) = 5.0;
instance uniform float squash_amount : hint_range(0.0, 0.5) = 0.15;

void vertex() {
    float t = sin(TIME * wobble_speed);
    VERTEX.y += t * amplitude;

    float abs_t = abs(t);
    vec2 center = vec2(0.5, 0.5);
    vec2 uv_offset = UV - center;
    uv_offset.x *= 1.0 + squash_amount * abs_t;
    uv_offset.y *= 1.0 - squash_amount * abs_t;
    UV = uv_offset + center;
}
