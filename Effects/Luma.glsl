//Thres:0:0:1, Smooth:1:0:1
#version 410

uniform sampler2D tSource;

uniform float Thres;
uniform float Smooth;

uniform sampler2D ThresTex;
uniform sampler2D SmoothTex;


out vec4 out_color;

void main()
{
    vec2 size = textureSize(tSource, 0).xy;

    float _Thres = Thres;
	if(textureSize(ThresTex, 0).xy != vec2(1.0f, 1.0f)){
		_Thres = texture(ThresTex, gl_FragCoord.xy/size, 0).r;
	}
    float _Smooth = Smooth;
	if(textureSize(SmoothTex, 0).xy != vec2(1.0f, 1.0f)){
		_Smooth = texture(SmoothTex, gl_FragCoord.xy/size, 0).r;
	}

    vec3 value = texelFetch(tSource, ivec2(gl_FragCoord.st), 0).rgb;

    float luminance = (0.2126 * value.r) + (0.7152 * value.g) + (0.0722 * value.b);
    
    float lMinSmooth = 0 - _Smooth;
    float lMaxSmooth = _Thres + _Smooth;

    value = smoothstep(_Thres, lMaxSmooth, value); // fix alpha
	
    out_color = vec4(value, 1);
}