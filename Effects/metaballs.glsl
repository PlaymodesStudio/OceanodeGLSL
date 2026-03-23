#version 410
//precision highp float;

uniform sampler2D tSource;

uniform float time;
uniform vec2 mouse;
uniform vec2 resolution;

float ball(vec2 p, float fx, float fy, float ax, float ay) {
    vec2 r = vec2(p.x + sin(time * fx) * ax, p.y + cos(time * fy) * ay);	
    return 0.09 / length(r);
}

out vec4 out_color;

void main(void) {
    vec2 size = textureSize(tSource, 0).xy;
    
    vec2 q = gl_FragCoord.xy / size.xy;
    vec2 p = -1.0 + 2.0 * q;	
    p.x	*= size.x / size.y;

    float col = 0.0;
    col += ball(p, 1.0, 2.0, 0.1, 0.2);
    col += ball(p, 1.5, 2.5, 0.2, 0.3);
    col += ball(p, 2.0, 3.0, 0.3, 0.4);
    col += ball(p, 2.5, 3.5, 0.4, 0.5);
    col += ball(p, 3.0, 4.0, 0.5, 0.6);	
    col += ball(p, 1.5, 0.5, 0.6, 0.7);
    col += ball(p, 0.1, .5, 0.6, 0.7);
	
    col = max(mod(col, 0.4), min(col, 2.0));
	
    out_color = vec4(col * 0.8, col * 0.3, col * 0.3, 1.0);
}
