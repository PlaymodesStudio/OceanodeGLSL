//band:0.22:0.01:0.7, bandSlope:0.18:-1.0:1.0, bendAngle:1.5707963:0.0:3.14159

#version 410

uniform sampler2D tSource;
uniform float band;
uniform float bandSlope;
uniform float bendAngle;

in vec2 vTexCoord;
out vec4 out_color;

const float PI = 3.14159265358979323846;

void main()
{
    // UV in [0,1]
    vec2 uv = vTexCoord;

    // Texture aspect ratio
    vec2 texSize = vec2(textureSize(tSource, 0));
    float asp = texSize.x / max(texSize.y, 1.0);

    // ----- Diagonal frame -----
    // We work in an aspect-corrected space centered at 0
    vec2 p = vec2(asp * (uv.x - 0.5), uv.y - 0.5);

    // Axis e (diagonal direction) & normal n (perpendicular)
    // Bend along a line that goes through the center with direction 'bendAngle'.
    // NOTE: 'bendAngle' is the total rotation inside the band, not the line angle.
    // We'll use a 45° line (pi/4) as the geometric axis; it's consistent with
    // typical diagonal-bend usage. If you want this exposed, we can add a uniform.
    float lineAngle = PI * 0.25;
    vec2 e = normalize(vec2(cos(lineAngle) * asp, sin(lineAngle)));
    vec2 n = vec2(-e.y, e.x);

    // Signed coordinates wrt the diagonal frame
    float u = dot(p, e);
    float s = dot(p, n);

    // Normalize u across the screen bounds so band can widen from left to right
    // Corners in aspect space
    vec2 c1 = vec2(-0.5*asp, -0.5);
    vec2 c2 = vec2( 0.5*asp, -0.5);
    vec2 c3 = vec2(-0.5*asp,  0.5);
    vec2 c4 = vec2( 0.5*asp,  0.5);
    float u1 = dot(c1, e), u2 = dot(c2, e), u3 = dot(c3, e), u4 = dot(c4, e);
    float uMin = min(min(u1,u2), min(u3,u4));
    float uMax = max(max(u1,u2), max(u3,u4));
    float uN   = clamp((u - uMin) / max(uMax - uMin, 1e-6), 0.0, 1.0);

    // Effective half-band (can widen along diagonal)
    float B = max(0.001, band + bandSlope * (uN - 0.5));

    // Flip normal so the "left" side stays straight and the "right" side bends
    float sf = -s;

    // Avoid 0 angle for math stability
    float A = max(bendAngle, 1e-6);
    float k = (2.0 * B) / A;

    // --- Normal integral Ic = ∫ cos(theta(s)) ds from -B to sf
    // where theta(s) ramps linearly from 0..A across [-B,B]
    float Ic;
    if (sf <= -B) {
        Ic = sf + B; // left straight region (offset so Ic(-B)=0)
    } else if (sf >= B) {
        Ic = k * sin(A) + (sf - B) * cos(A); // full ramp + constant tail
    } else {
        float theta = A * (sf + B) / (2.0 * B); // inside ramp
        Ic = k * sin(theta);
    }

    // --- Tangential integral Is (centered seam so diagonal doesn't drift)
    // Raw Is from -B -> sf
    float Is_raw;
    if (sf <= -B) {
        Is_raw = 0.0;
    } else if (sf >= B) {
        Is_raw = k * (1.0 - cos(A)) + (sf - B) * sin(A);
    } else {
        float theta = A * (sf + B) / (2.0 * B);
        Is_raw = k * (1.0 - cos(theta));
    }

    // Is at seam sf = 0 (for centering)
    float Is_at0 = k * (1.0 - cos(0.5 * A));
    float Is = (sf > 0.0) ? (Is_raw - Is_at0) : 0.0;

    // Rebuild (undo the flip on normal) and map back to UV
    float v_proc = -B + Ic;
    float sOut   = -v_proc;   // undo flip
    float uOut   =  u + Is;   // centered bend shift along e

    vec2 p2  = e * uOut + n * sOut;
    vec2 uv2 = p2 / vec2(asp, 1.0) + 0.5;

    // ----- Pixel-stretch source: leftmost column -----
    vec2 sampleUV = vec2(0.0, clamp(uv2.y, 0.0, 1.0));

    out_color = texture(tSource, clamp(sampleUV, 0.0, 1.0));
}
