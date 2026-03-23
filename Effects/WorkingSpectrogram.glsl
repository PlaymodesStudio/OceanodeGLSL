
#version 410

uniform sampler2D tSource;
uniform sampler2D inputTex;
uniform float outputWidth;

out vec4 out_color;

void main() {
	vec2 size = textureSize(tSource, 0).xy;
	vec2 inputSize = textureSize(inputTex, 0).xy;
	vec2 uv = gl_FragCoord.xy / size;
	
	// If we're at the rightmost column
	if (gl_FragCoord.x >= size.x - 1.0) {
		// Sample from rightmost column of input
		vec2 inputUV = vec2((inputSize.x - 0.5) / inputSize.x, uv.y);
		out_color = texture(inputTex, inputUV);
	} else {
		// Shift left: sample from one pixel to the right in previous frame
		vec2 shiftUV = vec2((gl_FragCoord.x + 1.0) / size.x, uv.y);
		out_color = texture(tSource, shiftUV);
	}
}
		