//sigma:10000:0:max, blurSize:800:0:max

#version 410

uniform sampler2D tSource;
uniform float blurSize;
uniform float sigma;

out vec4 out_color;

const float pi = 3.14159265;



vec3 incrementalGaussian;

void main() {
    vec2 size= textureSize(tSource,0).xy;
    vec2 texOffset = vec2(1.0/size.x, 1.0/size.y);
    float numBlurPixelsPerSide = float(blurSize / 2); 
    vec2 blurMultiplyVec = vec2(1.0, 0.0);

    incrementalGaussian.x = 1.0 / (sqrt(2.0 * pi) * sigma);
    incrementalGaussian.y = exp(-0.5 / (sigma * sigma));
    incrementalGaussian.z = incrementalGaussian.y * incrementalGaussian.y;

    vec4 avgValue = vec4(0.0, 0.0, 0.0, 0.0);
    float coefficientSum = 0.0;

    vec2 uv = gl_FragCoord.xy * texOffset;

    avgValue += texture(tSource, uv) * incrementalGaussian.x;
    coefficientSum += incrementalGaussian.x;
    incrementalGaussian.xy *= incrementalGaussian.yz;

    for (float i = 1.0; i <= numBlurPixelsPerSide; i++) { 
        float weight = incrementalGaussian.x * (numBlurPixelsPerSide - i) / numBlurPixelsPerSide;
        avgValue += texture(tSource, uv - i * texOffset * blurMultiplyVec) * weight;
        coefficientSum += weight;
        incrementalGaussian.xy *= incrementalGaussian.yz;
    }

    out_color = avgValue / (coefficientSum);
}
