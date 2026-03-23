//Inv:0:0:1
#version 410

uniform sampler2D tSource;

uniform float Inv;
uniform sampler2D InvTex;


out vec4 out_color;

void main()
{
    vec2 size = textureSize(tSource, 0).xy;
    vec3 value = texelFetch(tSource, ivec2(gl_FragCoord.st), 0).rgb;

    float _Inv = Inv;
	if(textureSize(InvTex, 0).xy != vec2(1.0f, 1.0f)){
		_Inv = texture(InvTex, gl_FragCoord.xy/size, 0).r;
	}
    
    vec3 modValue = (value * (1-_Inv)) + ((1-value) * _Inv);

    out_color = vec4(modValue, 1);
}
