//Mult:1:0:max
#version 410

uniform sampler2D tSource;

uniform float Mult;
uniform sampler2D MultTex;

out vec4 out_color;

void main()
{
    vec2 size = textureSize(tSource, 0).xy;
    vec3 value = mod(texelFetch(tSource, ivec2(gl_FragCoord.st), 0).rgb, 1);

    float _Mult = Mult;
	if(textureSize(MultTex, 0).xy != vec2(1.0f, 1.0f)){
		_Mult = texture(MultTex, gl_FragCoord.xy/size, 0).r * Mult;
	}

    out_color = vec4(value * _Mult, 1);
}
