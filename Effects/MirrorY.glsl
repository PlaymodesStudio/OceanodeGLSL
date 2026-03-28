#version 410

uniform sampler2D tSource;

out vec4 out_color;

void main() {
    vec2 size = textureSize(tSource, 0).xy;
    vec2 uv = gl_FragCoord.xy / size;
    
    // Adjust UV coordinates for the mirrored texture
    if (uv.y > 0.5) {
        // Original texture (top half)
        uv.y = (uv.y - 0.5) * 2.0;
    } else {
        // Mirrored texture (bottom half)
        uv.y = (0.5 - uv.y) * 2.0;
    }
    
    out_color = texture(tSource, uv);
}