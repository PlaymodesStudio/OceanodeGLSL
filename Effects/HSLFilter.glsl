//Hue:0:0:1, Sat:1:0:1, Lig:1:0:1
#version 410

//-----------------------------------------------------

uniform sampler2D tSource;

uniform float Hue;
uniform sampler2D HueTex;
uniform float Sat;
uniform sampler2D SatTex;
uniform float Lig;
uniform sampler2D LigTex;

//-----------------------------------------------------

out vec4 out_color;

//-----------------------------------------------------
vec3 rgb2hsv(vec3 c)
{
    vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
    vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
    vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));

    float d = q.x - min(q.w, q.y);
    float e = 1.0e-10;
    return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}
vec3 hsv2rgb(vec3 c)
{
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}
//-----------------------------------------------------


void main()
{
    vec2 size = textureSize(tSource, 0).xy;

    float _Hue = Hue;
    float _Sat = Sat;
    float _Lig = Lig;
    
	if(textureSize(HueTex, 0).xy != vec2(1.0f, 1.0f)){
		_Hue = texture(HueTex, gl_FragCoord.xy/size, 0).r;
	}
	if(textureSize(SatTex, 0).xy != vec2(1.0f, 1.0f)){
		_Sat = texture(SatTex, gl_FragCoord.xy/size, 0).r;
	}
	if(textureSize(LigTex, 0).xy != vec2(1.0f, 1.0f)){
		_Lig = texture(LigTex, gl_FragCoord.xy/size, 0).r;
	}

    vec3 in_color = texelFetch(tSource, ivec2(gl_FragCoord.xy), 0).rgb;

    vec3 color_hsl_in = rgb2hsv(in_color);
    color_hsl_in.x=mod(color_hsl_in.x + _Hue,1);
    color_hsl_in.y=color_hsl_in.y * _Sat;
    color_hsl_in.z=color_hsl_in.z * _Lig;
    vec3 color_hsl_out = hsv2rgb(color_hsl_in);

    out_color = vec4(color_hsl_out.xyz,1);
}
