//r:1:0:2, g:1:0:2, b:1:0:2
#version 410

uniform sampler2D tSource;

uniform float r;
uniform float g;
uniform float b;

uniform sampler2D rTex;
uniform sampler2D gTex;
uniform sampler2D bTex;

out vec4 out_color;

void main()
{
    vec2 size = textureSize(tSource, 0).xy;

    float _r = r;
	if(textureSize(rTex, 0).xy != vec2(1.0f, 1.0f)){
		_r = texture(rTex, gl_FragCoord.xy/size, 0).r * r;
	}
    float _g = g;
	if(textureSize(gTex, 0).xy != vec2(1.0f, 1.0f)){
		_g = texture(gTex, gl_FragCoord.xy/size, 0).r * g;
	}
    float _b = b;
	if(textureSize(bTex, 0).xy != vec2(1.0f, 1.0f)){
		_b = texture(bTex, gl_FragCoord.xy/size, 0).r * b;
	}

    vec3 value = texelFetch(tSource, ivec2(gl_FragCoord.st), 0).rgb;
	
    out_color = vec4(value.r * _r, value.g * _g, value.b * _b, 1);
}
