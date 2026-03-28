//x:2600:0:max, intensity:5:1:max, exponent:3:1:max

#version 410

uniform sampler2D tSource;
uniform float x;
uniform float intensity;
uniform float exponent;

out vec4 out_color;

float calculateStretch(float distance) {
    return pow(intensity, pow(distance, exponent));
}

void main() {
    vec2 size = textureSize(tSource, 0).xy;
    vec2 uv = gl_FragCoord.xy / size;
    
    float pixelX = uv.x * size.x;
    
    if (pixelX < x) {
        float distanceFromX = x - pixelX;
        float totalStretch = 0.0;
        float originalX = x;
        
        for (float i = 0.0; i < x; i += 1.0) {
            float stretch = calculateStretch(i + 1.0);
            
            if (totalStretch + stretch > distanceFromX) {
                float t = (distanceFromX - totalStretch) / stretch;
                originalX = x - i - t;
                break;
            }
            
            totalStretch += stretch;
            originalX -= 1.0;
        }
        
        uv.x = max(originalX, 0.0) / size.x;
    }
    
    out_color = texture(tSource, uv);
}