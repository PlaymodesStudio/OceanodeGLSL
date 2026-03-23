//SizeX:1:0:max, SizeY:1:0:max, PosX:0.5:min:max, PosY:0.5:min:max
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

out vec4 out_color;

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
    float value = clamp(1-distance(posF, coordF), 0, 1);

    out_color = vec4(value, value, value, 1);
}
