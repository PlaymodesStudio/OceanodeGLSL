//SizeX:1:0:max, SizeY:1:0:max, PosX:0.5:min:max, PosY:0.5:min:max, AOffs:0:0:1, ADef:0:0:1, Radius:1:0:max, Border:0:0:max
#version 410

uniform sampler2D tSource;

uniform float SizeX;
uniform sampler2D SizeXTex;

uniform float SizeY;
uniform sampler2D SizeYTex;

uniform float PosX;
uniform sampler2D PosXTex;

uniform float PosY;
uniform sampler2D PosYTex;

uniform float AOffs;
uniform float Radius;
uniform float Border;
uniform float ADef;

out vec4 out_color;

//atan2(y,x) =    atan(y/x)   if x>0
//                atan(y/x) + π   if x<0 and y>0
//                atan(y/x) - π   if x<0 and y<0

// float atan2(float x, float y)
// {
//     float res=0;
    
//     if(x>0)
//     {
//         res = atan(y/x);
//     }
//     else if(x<0 && y>0)
//     {
//         res = atan(y/x) + 3.14159265;
//     }
//     else if(x<0 && y<0)
//     {
//         res = atan(y/x) - 3.14159265;
//     }
//     return res;
// }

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
void main()
{
    //Agafem les dimensions de la textura
    vec2 size = textureSize(tSource, 0).xy;
    
    //Agafem la dimensio minima perque faci un cercle proporcionat
    float minDim = min(size.x, size.y) * 0.5;
    
    //Fem un vector de mida amb la mateixa dimensio en x i y.
    vec2 size2 = vec2(minDim, minDim);
    
    //Primer escalem la nostra posicio normalitzada per distorsionarla amb el nostre "aspect ratio"
    //I despres ho dividim per sizex sizey (que es la mida del cercle) per a que les coordenades corresponguin al canvas escalat.
    vec2 posF = (vec2(PosX, PosY) * (size / size2)) / vec2(SizeX, SizeY);
    
    //Escalem la coordenada actual per size2 que ens corregeix l'aspect ratio i SizeX SizeY que ens determina l'escala de la pilota (realment es com si escalessim el canvas i pertant la pilota queda mes petita)
    vec2 coordF = vec2(gl_FragCoord.st) / (size2 * vec2(SizeX, SizeY));
    
    //Calculem la distancia i clampejem entre 0-1, invertim perque volem que la distancia mes petita sigui blanc.
    float valueLum = clamp(1-distance(posF, coordF), 0, 1);

//    float valueAngle = clamp(atan(coordF.y - posF.y, coordF.x - posF.x),0,1);
    

    vec2 posFA = vec2(PosX/size.x, PosY/size.y);
    vec2 coordFA = vec2(gl_FragCoord.st/size);

    vec2 delta = coordFA - posFA;

 
//    valueAngle = valueAngle + (2 * 3.14159265);
//float valueAngle=0;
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
    //border?
    valueAngle = mod(valueAngle + AOffs,1);

    if((1.0-valueLum)>Radius)
    {
        float f = smoothstep(Radius,Radius+Border,1-valueLum);
        float sA = sin(valueAngle*2*3.14159265);
        float sB = sin((ADef)*2*3.14159265);
        float cA = cos(valueAngle*2*3.14159265);
        float cB = cos((ADef)*2*3.14159265);
        
        float sAB = mix(sA,sB,f);
        float cAB = mix(cA,cB,f);

        valueAngle = wrap(atan(sAB,cAB)/(2*3.14159265),0,1);
        
        //valueAngle = angleLerp(valueAngle,ADef,f); 
        // valueAngle = clamp(((1.0-f)*valueAngle) + (f*ADef),0,1);
    }
    

    out_color = vec4(valueLum, valueAngle, 0, 1);
}
