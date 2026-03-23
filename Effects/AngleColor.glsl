//CenterX:0.5:min:max, CenterY:0.5:min:max, defaultAngle:0:0:1, angleOffset:0:0:1, radius:0.5:0:1, decay:0.2:0:1;
#version 410

uniform sampler2D tSource;

uniform float CenterX;
uniform float CenterY;
uniform float angleOffset; // Used to offset the final angle
uniform float radius; // Normalized distance for the constant angle region
uniform float decay; // Normalized distance over which to blend to defaultAngle
uniform float defaultAngle; // Target angle beyond radius + decay

out vec4 out_color;

void main() {
    // Normalized coordinates of the current fragment
    vec2 texSize = textureSize(tSource, 0).xy;
    vec2 uv = gl_FragCoord.xy / texSize;

    // Convert UV to the same coordinate system as CenterX, CenterY
    vec2 coord = uv * texSize;

    // Compute the vector from the center to the current fragment
    vec2 vector = coord - vec2(CenterX, CenterY);

    // Calculate the distance from the center to the current fragment
    float distance = length(vector) / length(texSize);

    // Calculate the angle in radians
    float angle = atan(vector.y, vector.x);

    // Normalize the angle to [0, 1]
    float normalizedAngle = (angle + 3.14159265) / (2.0 * 3.14159265) + angleOffset;
    normalizedAngle = mod(normalizedAngle, 1.0); // Ensure the angle wraps correctly

    // Determine if the fragment is within the radius distance
    if (distance <= radius) {
        out_color = vec4(normalizedAngle, 0.0, 0.0, 1.0);
    } else if (distance > radius && distance <= (radius + decay)) {
        // Calculate blend factor based on distance within the decay region
        float blendFactor = (distance - radius) / decay;
        // Interpolate between the calculated angle and the defaultAngle
        float blendedAngle = mix(normalizedAngle, defaultAngle, blendFactor);
        out_color = vec4(blendedAngle, 0.0, 0.0, 1.0);
    } else {
        // Beyond the radius + decay distance, use the defaultAngle
        out_color = vec4(defaultAngle, 0.0, 0.0, 1.0);
    }
}

