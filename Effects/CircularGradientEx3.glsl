//CenterX:0.5:min:max, CenterY:0.5:min:max, SizeX_Color:1:0:max, SizeY_Color:1:0:max, SizeX_Angle:1:0:max, SizeY_Angle:1:0:max, AOffs:0:0:1, ADef:0:0:1, Radius:1:0:max, Border:0:0:max
#version 410

uniform sampler2D tSource;

uniform float CenterX;
uniform float CenterY;

uniform float SizeX_Color;
uniform float SizeY_Color;

uniform float SizeX_Angle;
uniform float SizeY_Angle;

uniform float AOffs;
uniform float Radius;
uniform float Border;
uniform float ADef;

out vec4 out_color;

float shortAngleDistance(float a0,float a1)
{
    float max=3.14159265*2;
    float da = mod(a1-a0,max);
    return (mod(2*da,max) - da);
}

float angleLerp(float a0,float a1,float t)
{
    return a0 + shortAngleDistance(a0,a1)*t;
}

float wrap(float value, float from, float to)
{
    if(from>to)
    {
        float aux=from;
        from=to;
        to=aux;
    }
    float cycle = to-from;
    if(abs(cycle)<0.0001)
    {
        return to;
    }
    return value - cycle * floor((value-from)/cycle);

}
//-------------------------------------------------------------
void main()
//-------------------------------------------------------------
{
    vec2 size = textureSize(tSource, 0).xy;
    float minDim = min(size.x, size.y) * 0.5;
    vec2 size2 = vec2(minDim, minDim);
    
    vec2 posLum = (vec2(CenterX, CenterY) * (size / size2)) / vec2(SizeX_Color, SizeY_Color);
    vec2 coordLum = vec2(gl_FragCoord.st) / (size2 * vec2(SizeX_Color, SizeY_Color));
    vec2 posAngle = (vec2(CenterX, CenterY) * (size / size2)) / vec2(SizeX_Angle, SizeY_Angle);
    vec2 coordAngle = vec2(gl_FragCoord.st) / (size2 * vec2(SizeX_Angle, SizeY_Angle));

    float distLum = clamp(1-distance(posLum, coordLum), 0, 1);
    float distAngle = clamp(1-distance(posAngle, coordAngle), 0, 1);

    vec2 posFA = vec2(CenterX/size.x, CenterY/size.y);
    vec2 coordFA = vec2(gl_FragCoord.st/size);
    vec2 delta = coordFA - posFA;
    
    float valueAngle = atan(delta.y,delta.x);

//    if (delta.x > 0.0 && delta.y >= 0.0) {
//        valueAngle = atan( delta.y / delta.x );
//    } else if (delta.x == 0.0 && delta.y > 0.0) {
//        valueAngle = 3.14159265/2;
//    }else if(delta.x < 0.0 ) {
//        valueAngle = atan( delta.y / delta.x ) + 3.14159265;
//    }else if(delta.x == 0.0 && delta.y < 0.0) {
//        valueAngle = (3*3.14159265)/2;
//    }else{
//        valueAngle = atan( delta.y / delta.x ) + (2*3.14159265);
//    }

    //from radians to 0..1
    valueAngle = valueAngle / (2.0 * 3.14159265);

    //add angle offset
    valueAngle = mod(valueAngle + AOffs,1);

    
//    if((1.0-distAngle)>Radius)
//    {
//        float f = smoothstep(Radius,Radius+Border,1-distAngle);
//        float sA = sin(valueAngle*2*3.14159265);
//        float sB = sin((ADef)*2*3.14159265);
//        float cA = cos(valueAngle*2*3.14159265);
//        float cB = cos((ADef)*2*3.14159265);
//        
//        float sAB = mix(sA,sB,f);
//        float cAB = mix(cA,cB,f);
//
//        valueAngle = wrap(atan(sAB,cAB)/(2*3.14159265),0,1);
//        
//        //valueAngle = angleLerp(valueAngle,ADef,f);
//        // valueAngle = clamp(((1.0-f)*valueAngle) + (f*ADef),0,1);
//    }
    

    out_color = vec4(distLum, valueAngle, 0, 1);
}

