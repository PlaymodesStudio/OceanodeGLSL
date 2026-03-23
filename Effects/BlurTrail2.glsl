//sigma:10000:0:max, blurSize:800:0:max

#version 410

uniform sampler2D tSource;
uniform float blurSize;
uniform float sigma;

out vec4 out_color;

const float pi = 3.14159265;

void main() {
    vec2 size = textureSize(tSource, 0).xy;
    vec2 texCoord = gl_FragCoord.xy / size;
    float texOffset = 1.0 / size.x;  // Only need horizontal offset
    
    float numBlurPixelsPerSide = floor(blurSize / 2.0);
    float sigmaSq = sigma * sigma;
    
    vec4 avgValue = vec4(0.0);
    float coefficientSum = 0.0;
    
    // Center pixel
    float weight = 1.0 / (sqrt(2.0 * pi) * sigma);
    avgValue += textureLod(tSource, texCoord, 0) * weight;
    coefficientSum += weight;
    
    // Neighboring pixels
    for (float i = 1.0; i <= numBlurPixelsPerSide; i++) {
        weight = exp(-0.5 * (i * i) / sigmaSq) / (sqrt(2.0 * pi) * sigma);
        
        avgValue += textureLod(tSource, texCoord + vec2(i * texOffset, 0.0), 0) * weight;
        avgValue += textureLod(tSource, texCoord - vec2(i * texOffset, 0.0), 0) * weight;
        
        coefficientSum += 2.0 * weight;
    }
    
    out_color = avgValue / coefficientSum;
}