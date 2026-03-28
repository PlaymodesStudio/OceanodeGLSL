//x:3482:0:max

#version 410

uniform float x;

uniform sampler2D tSource;
uniform sampler2D xTex;

out vec4 outputColor;

void main()
{
    vec2 size = textureSize(tSource, 0).xy;
    vec2 uv = gl_FragCoord.xy / size.xy;
    float yIndex = (gl_FragCoord.y / size.y);
    float stretchX = texture(xTex, vec2(0, yIndex), 0).r;
    
    // Ensure stretchX is within the texture bounds
    stretchX = clamp(stretchX, 0.0, size.x);
    
    if (gl_FragCoord.x <= stretchX) {
        // Stretch the left part
        uv.x = stretchX / size.x;
    }
    
    // Ensure we're sampling within the texture bounds
    uv = clamp(uv, vec2(0.0), vec2(1.0));
    
    outputColor = texture(tSource, uv);
}
