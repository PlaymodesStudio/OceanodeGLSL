//Brightness:0:-1:1, Contrast:1:0:4, Gamma:1:0.01:5
#version 410

uniform sampler2D tSource;

uniform float Brightness;
uniform sampler2D BrightnessTex;
uniform float Contrast;
uniform sampler2D ContrastTex;
uniform float Gamma;
uniform sampler2D GammaTex;

out vec4 out_color;

void main()
{
    vec2 size = textureSize(tSource, 0).xy;

    float _Brightness = Brightness;
    if(textureSize(BrightnessTex, 0).xy != vec2(1.0f, 1.0f)){
        _Brightness = texture(BrightnessTex, gl_FragCoord.xy / size, 0).r;
        _Brightness = _Brightness * 2.0 - 1.0; // remap [0,1] → [-1,1]
    }

    float _Contrast = Contrast;
    if(textureSize(ContrastTex, 0).xy != vec2(1.0f, 1.0f)){
        _Contrast = texture(ContrastTex, gl_FragCoord.xy / size, 0).r;
        _Contrast = _Contrast * 4.0; // remap [0,1] → [0,4]
    }

    float _Gamma = Gamma;
    if(textureSize(GammaTex, 0).xy != vec2(1.0f, 1.0f)){
        _Gamma = texture(GammaTex, gl_FragCoord.xy / size, 0).r;
        _Gamma = _Gamma * 5.0; // remap [0,1] → [0,5]
    }

    vec4 src = texelFetch(tSource, ivec2(gl_FragCoord.st), 0);

    // Luminance-weighted grayscale (BT.709)
    float gray = dot(src.rgb, vec3(0.2126, 0.7152, 0.0722));

    // Contrast: scale around 0.5 midpoint
    gray = (gray - 0.5) * _Contrast + 0.5;

    // Brightness: additive offset
    gray = gray + _Brightness;

    // Clamp before gamma to avoid NaN from pow() on negatives
    gray = clamp(gray, 0.0, 1.0);

    // Gamma correction
    gray = pow(gray, 1.0 / max(_Gamma, 0.001));

    out_color = vec4(gray, gray, gray, src.a);
}
