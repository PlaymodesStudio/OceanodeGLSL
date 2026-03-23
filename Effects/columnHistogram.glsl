//column:0:0:max

#version 410

uniform sampler2D tSource;
uniform float column;

out vec4 out_color;

void main() {
    vec2 size = textureSize(tSource, 0).xy;
    vec2 uv = gl_FragCoord.xy / size;
    
    // If we're at the rightmost column, sample from the specified input column
    if (gl_FragCoord.x >= size.x - 1.0) {
        // Sample from the specified column of the input texture
        vec2 columnUv = vec2(column / size.x, uv.y);
        out_color = texture(tSource, columnUv);
    } else {
        // Otherwise, shift the existing data one pixel to the left
        // Sample from one pixel to the right in the previous frame
        vec2 shiftUv = vec2((gl_FragCoord.x + 1.0) / size.x, uv.y);
        out_color = texture(tSource, shiftUv);
    }
}