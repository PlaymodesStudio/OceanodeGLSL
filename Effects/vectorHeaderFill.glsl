//x:3482:0:max

#version 410

uniform float x;

uniform sampler2D tSource;
uniform sampler2D xTex;

out vec4 outputColor;

void main()
{
    vec2 size = textureSize(tSource, 0).xy;
    float yIndex = gl_FragCoord.y / size.y;
    
    // Get the x position from xTex for the current row
    float xPos = texture(xTex, vec2(0, yIndex)).r;
    
    // Ensure xPos is within the texture bounds
    xPos = clamp(xPos, 0.0, size.x);
    
    // Sample the color at (xPos, yIndex)
    vec4 sampledColor = texture(tSource, vec2(xPos / size.x, yIndex));
    
    // Output the sampled color for the entire row
    outputColor = sampledColor;
}