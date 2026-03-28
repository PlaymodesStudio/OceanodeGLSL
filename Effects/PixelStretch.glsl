//x:2600:0:max

#version 410

uniform sampler2D tSource;
uniform float x;

out vec4 out_color;

void main() {
    vec2 size = textureSize(tSource, 0).xy;
    vec2 uv = gl_FragCoord.xy / size;
    
    if (uv.x <= x / size.x) {
        uv.x = x / size.x;
    }
    
    out_color = texture(tSource, uv);
}
