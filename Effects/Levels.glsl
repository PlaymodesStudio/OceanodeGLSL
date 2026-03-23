//Min:0:0:1, Gamma:1:0:5, Max:1:0:1, Low:0:0:1, High:1:0:1
#version 410

uniform sampler2D tSource;

uniform float Min;
uniform float Max;
uniform float Low;
uniform float High;
uniform float Gamma;

uniform sampler2D MinTex;
uniform sampler2D MaxTex;
uniform sampler2D LowTex;
uniform sampler2D HighTex;
uniform sampler2D GammaTex;


out vec4 out_color;

// https://gist.github.com/aferriss/9be46b6350a08148da02559278daa244
vec3 gammaCorrect(vec3 color, float gamma){
    return pow(color, vec3(1.0/gamma));
}

vec3 levelRange(vec3 color, float Min, float Max){
    return min(max(color - vec3(Min), vec3(0.0)) / (vec3(Max) - vec3(Min)), vec3(1.0));
}

vec3 finalLevels(vec3 color, float Min, float gamma, float Max){
    return gammaCorrect(levelRange(color, Min, Max), gamma);
}

//use like: vec3 col = finalLevels(someTex.rgb, 34.0/255.0, 1.5, 235.0/255.0);

void main()
{
    vec2 size = textureSize(tSource, 0).xy;
    float _Min = Min;
	if(textureSize(MinTex, 0).xy != vec2(1.0f, 1.0f)){
		_Min = texture(MinTex, gl_FragCoord.xy/size, 0).r;
	}
    float _Max = Max;
	if(textureSize(MaxTex, 0).xy != vec2(1.0f, 1.0f)){
		_Max = texture(MaxTex, gl_FragCoord.xy/size, 0).r;
	}
    float _Low = Low;
	if(textureSize(LowTex, 0).xy != vec2(1.0f, 1.0f)){
		_Low = texture(LowTex, gl_FragCoord.xy/size, 0).r;
	}
    float _High = High;
	if(textureSize(HighTex, 0).xy != vec2(1.0f, 1.0f)){
		_High = texture(HighTex, gl_FragCoord.xy/size, 0).r;
	}

    float _Gamma = Gamma;
	if(textureSize(GammaTex, 0).xy != vec2(1.0f, 1.0f)){
		_Gamma = texture(GammaTex, gl_FragCoord.xy/size, 0).r;
        _Gamma = _Gamma * 5.0f;
	}

    vec3 value = texelFetch(tSource, ivec2(gl_FragCoord.st), 0).rgb;

	value = finalLevels(value, _Min, _Gamma, _Max);
	
	value = mix(vec3(_Low), vec3(_High), value);
	
    out_color = vec4(value, 1);
}
