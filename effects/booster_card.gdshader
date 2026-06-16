shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 1.0); 
uniform float outline_width : hint_range(0.0, 10.0) = 2.0;

void fragment() {
    vec4 col = texture(TEXTURE, UV);
    vec2 ps = TEXTURE_PIXEL_SIZE * outline_width;
    float maxa = col.a;

    maxa = max(maxa, texture(TEXTURE, UV + vec2(0.0, -ps.y)).a);
    maxa = max(maxa, texture(TEXTURE, UV + vec2(0.0, ps.y)).a);
    maxa = max(maxa, texture(TEXTURE, UV + vec2(-ps.x, 0.0)).a);
    maxa = max(maxa, texture(TEXTURE, UV + vec2(ps.x, 0.0)).a);
    maxa = max(maxa, texture(TEXTURE, UV + vec2(-ps.x, -ps.y)).a);
    maxa = max(maxa, texture(TEXTURE, UV + vec2(ps.x, -ps.y)).a);
    maxa = max(maxa, texture(TEXTURE, UV + vec2(-ps.x, ps.y)).a);
    maxa = max(maxa, texture(TEXTURE, UV + vec2(ps.x, ps.y)).a);

    COLOR = mix(col, outline_color, maxa - col.a);
}