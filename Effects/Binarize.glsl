//Threshold:0.5:0:1, Mask:0:0:1, MaskInv:0:0:1
#version 410

uniform sampler2D tSource;

uniform float Threshold;
uniform sampler2D ThresholdTex;
uniform float Mask;
uniform sampler2D MaskTex;
uniform float MaskInv;
uniform sampler2D MaskInvTex;

out vec4 out_color;

void main()
{
    vec2 size = textureSize(tSource, 0).xy;

    float _Threshold = Threshold;
    if(textureSize(ThresholdTex, 0).xy != vec2(1.0f, 1.0f)){
        _Threshold = texture(ThresholdTex, gl_FragCoord.xy / size, 0).r;
    }

    float _Mask = Mask;
    if(textureSize(MaskTex, 0).xy != vec2(1.0f, 1.0f)){
        _Mask = texture(MaskTex, gl_FragCoord.xy / size, 0).r;
    }

    float _MaskInv = MaskInv;
    if(textureSize(MaskInvTex, 0).xy != vec2(1.0f, 1.0f)){
        _MaskInv = texture(MaskInvTex, gl_FragCoord.xy / size, 0).r;
    }

    vec4 src = texelFetch(tSource, ivec2(gl_FragCoord.st), 0);

    // Luminance-weighted grayscale (BT.709)
    float luma = dot(src.rgb, vec3(0.2126, 0.7152, 0.0722));

    // Binary value: 1.0 if above threshold, 0.0 otherwise
    float binary = step(_Threshold, luma);

    vec3 result;
    if(_Mask > 0.5){
        // Use binary as mask: show original where binary is white
        result = src.rgb * binary;
    } else if(_MaskInv > 0.5){
        // Use inverted binary as mask: show original where binary is black
        result = src.rgb * (1.0 - binary);
    } else {
        // Pure binarize
        result = vec3(binary);
    }

    out_color = vec4(result, src.a);
}
