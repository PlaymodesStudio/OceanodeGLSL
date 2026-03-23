//p1:0:0:1
#version 410

uniform sampler2D tSource;

uniform float p1;
uniform sampler2D p1Tex;

out vec4 out_color;

void main()
{
    vec2 size = textureSize(tSource, 0).xy;

    float _p1 = p1;
	if(textureSize(p1Tex, 0).xy != vec2(1.0f, 1.0f)){
		_p1 = texture(p1Tex, gl_FragCoord.xy/size, 0).r;
	}

    vec3 value = texelFetch(tSource, ivec2(gl_FragCoord.st), 0).rgb;
	
    out_color = vec4(value * _p1, 1);
}
