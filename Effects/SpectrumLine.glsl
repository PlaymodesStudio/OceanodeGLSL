//column:2600:0:max
//amplitude:100:0:max
//lineWidth:10:0:max

#version 410

uniform sampler2D tSource;
uniform float column;
uniform float amplitude;
uniform float lineWidth;
uniform vec3 lineColor;

// Vertex Shader
#ifdef VERT

in vec4 position;
in vec2 texcoord;

out vec2 texCoordVarying;

void main()
{
    texCoordVarying = texcoord;
    gl_Position = position;
}

#endif

// Fragment Shader
#ifdef FRAG

in vec2 texCoordVarying;
out vec4 fragColor;

float getLuminance(vec3 color) {
    return 0.2126 * color.r + 0.7152 * color.g + 0.0722 * color.b;
}

void main()
{
    vec2 size = textureSize(tSource, 0).xy;
    vec2 uv = texCoordVarying;
    
    // Sample the pixel at the specified column
    vec4 sampledColor = texture(tSource, vec2(column / size.x, uv.y));
    
    // Extract luminance
    float luminance = getLuminance(sampledColor.rgb);
    
    // Calculate the x position of the line
    float lineX = column / size.x - luminance * amplitude / size.x;
    
    // Calculate distance to the line
    float dist = abs(uv.x - lineX);
    
    // Draw the line
    float line = smoothstep(lineWidth / size.x, 0.0, dist);
    
    // Output the colored line
    fragColor = vec4(lineColor * line, line);
}

#endif
