#version 410

#ifdef GL_ES
    precision mediump float;
#endif

uniform float     iTime;                 // shader playback time (in seconds)
uniform vec4 iMouse;
uniform sampler2D iChannel0;
uniform int iFrame;
uniform vec3      iResolution;           // viewport resolution (in pixels)
layout(location = 0) out vec4 color;

vec3 streetColor = vec3(0.15, 0.19, 0.30);
vec3 black = vec3(0.0,0.0,0.0);
vec3 red = vec3(0.875,0.451,0.478);
vec3 beige = vec3(0.78,0.608,0.522);
vec3 yellow = vec3(1.0,1.0,0.0);
vec3 green = vec3(0.259,0.643,0.655);
vec3 blueSky = vec3(0.008,0.078,0.188);
vec3 blue = vec3(0.016,0.29,0.549);
vec3 redUcs = vec3(0.863,0.149,0.11);
#define S(v) smoothstep( 2.5/R.y,0., v )              // AA


#define movimentLineStreet(P1,P2,a1,a2) (                                        \
        l  = length(P2-P1),                                     \
        Ta =  l / ( floor(l/T) -PHASES*(fract(a1-a2+.5)-.5) ),  \
        l  = cos( 6.283*( length(U-P1)/Ta +PHASES*a1 ) ),       \
        clamp( .5 + .5*l/fwidth(l) , 0., 1. )                   \
    )

//Dashed line
#define hash(p)  fract(sin( (.1+p) *  78.233 ) * 43758.5453 - PHASES*iTime )
#define PHASES 1. //Define o movimento da linha central da rua
#define roundStars(x, f) (floor((x)/(f) + 0.5) * (f))

float wheels(vec2 uv, vec2 pos, float r)
{
    float dist = distance(pos, uv);
    float value = step(r, dist);

    return value;
}

float dStar(in vec2 p, in float r, in float rf, vec2 offset)
{
  p -= offset; // This will subtract offset.x from p.x and subtract offset.y from p.y
  const vec2 k1 = vec2(0.809016994375, -0.587785252292);
  const vec2 k2 = vec2(-k1.x,k1.y);
  p.x = abs(p.x);
  p -= 2.0*max(dot(k1,p),0.0)*k1;
  p -= 2.0*max(dot(k2,p),0.0)*k2;
  p.x = abs(p.x);
  p.y -= r;
  vec2 ba = rf*vec2(-k1.y,k1.x) - vec2(0,1);
  float h = clamp( dot(p,ba)/dot(ba,ba), 0.0, r );
  return length(p-ba*h) * sign(p.y*ba.x-p.x*ba.y);
}

float drawRectangle(float x0, float y0, float x1, float y1){
    vec2 uv = gl_FragCoord.xy / iResolution.xy;
    uv.x *= iResolution.x/iResolution.y;

    float height = step(y0,uv.y) - step(y1,uv.y);
    float width = step(x0,uv.x) - step(x1,uv.x);
    return height * width;
}

float drawRectangle(float width, float height){
    return height * width;
}

vec3 drawCar(float beginWidthSquareCar, float beginHeightSquareCar, float sentido){
    vec2 uv = gl_FragCoord.xy / iResolution.xy;
    uv.x *= iResolution.x/iResolution.y;

    //Tamanho do carro
    float endWidthSquareCar = beginWidthSquareCar + 0.4;
    float endHeightSquareCar = beginHeightSquareCar + 0.075;
    float sizeSquareCar = (endWidthSquareCar - beginWidthSquareCar) * 0.95;

    //Função que movimenta o carro
    float movimentTimer = (sin(iTime * 0.3)) * sentido;

    float heightSquareCar = step(beginHeightSquareCar,uv.y) - step(endHeightSquareCar,uv.y);
    float widthSquareCar = step(movimentTimer + beginWidthSquareCar,uv.x) -step(movimentTimer + endWidthSquareCar,uv.x);

    //Espaçamento entre as rodas
    float paddingWheels = sizeSquareCar * .9;

    //Desenhando carro sobre a pista
    vec3 car = mix(black, green, heightSquareCar * widthSquareCar);

    //Rodas
    float sizeWheels = 0.025;

    float pneu1 = wheels(uv, vec2(movimentTimer + beginWidthSquareCar + paddingWheels,beginHeightSquareCar), sizeWheels);
    float pneu2 = wheels(uv, vec2(movimentTimer + endWidthSquareCar - paddingWheels,beginHeightSquareCar), sizeWheels);

    //Desenhando os pneus
    vec3 renderCar = mix(blueSky, car, pneu1);
    renderCar = mix(blueSky, renderCar, pneu2);

    //Desenhando as rodas
    vec3 colorWheels = beige;
    float wheel1 = wheels(uv, vec2(movimentTimer + beginWidthSquareCar + paddingWheels,beginHeightSquareCar), sizeWheels * 0.6);
    float wheel2 = wheels(uv, vec2(movimentTimer + endWidthSquareCar - paddingWheels,beginHeightSquareCar), sizeWheels * 0.6);

    renderCar = mix(colorWheels, renderCar, wheel1);
    renderCar = mix(colorWheels, renderCar, wheel2);

    //Desenhando o "chapéu" do carro
    float beginWidthTopCar = beginWidthSquareCar +  0.1;
    float endWidthTopCar = endWidthSquareCar -  0.1;

    float beginHeightTopCar = endHeightSquareCar;
    float endHeightTopCar = endHeightSquareCar + 0.03;

    float heightSquareCar2 = step(beginHeightTopCar,uv.y) - step(endHeightTopCar,uv.y);
    float widthSquareCar2 = step(movimentTimer + beginWidthTopCar,uv.x) -step(movimentTimer + endWidthTopCar,uv.x);
    renderCar = mix(renderCar, vec3(0.004,0.51,0.482), heightSquareCar2 * widthSquareCar2);

    //desenhando o farol
    float beginWidthLight = endWidthSquareCar - 0.02;
    float endWidthLight = endWidthSquareCar;

    //invertendo o local em que o farol está localizado se necessário
    if(sentido == -1.){
       beginWidthLight = beginWidthSquareCar;
       endWidthLight = beginWidthSquareCar + 0.02;
    }

    float beginHeightLight = endHeightSquareCar - 0.04;
    float endHeightLight = beginHeightLight + 0.02;

    float heightLight = step(beginHeightLight,uv.y) - step(endHeightLight,uv.y);
    float widthLight = step(movimentTimer + beginWidthLight,uv.x) -step(movimentTimer + endWidthLight,uv.x);
    renderCar = mix(renderCar, yellow, heightLight * widthLight);

    //desenhando a fechadura
    float beginHeightHandgripCar = endHeightSquareCar - 0.04;
    float endHeightHandgripCar = beginHeightHandgripCar + 0.003;
    float beginWidthHandgripCar = beginWidthSquareCar + (sizeSquareCar * 0.63);
    float endWidthHandgripCar = beginWidthHandgripCar + 0.02;

    float heightHandgrip = step(beginHeightHandgripCar,uv.y) - step(endHeightHandgripCar,uv.y);
    float widthHandgrip = step(movimentTimer + beginWidthHandgripCar,uv.x) -step(movimentTimer + endWidthHandgripCar,uv.x);
    renderCar = mix(renderCar, blueSky, heightHandgrip * widthHandgrip);

    //Desenhando fechadura traseira
    float beginHeightHandgripCar2 = endHeightSquareCar - 0.04;
    float endHeightHandgripCar2 = beginHeightHandgripCar + 0.003;
    float beginWidthHandgripCar2 = beginWidthSquareCar + (sizeSquareCar * 0.3);
    float endWidthHandgripCar2 = beginWidthHandgripCar2 + 0.02;

    float heightSquareCar5 = step(beginHeightHandgripCar2,uv.y) - step(endHeightHandgripCar2,uv.y);
    float widthSquareCar5 = step(movimentTimer + beginWidthHandgripCar2,uv.x) -step(movimentTimer + endWidthHandgripCar2,uv.x);
    renderCar = mix(renderCar, blueSky, heightSquareCar5 * widthSquareCar5);


    //Desenhar logo ucs
    float widthSquareCar3 = step(movimentTimer + endWidthHandgripCar2 + 0.02,uv.x) -step(movimentTimer + endWidthHandgripCar - .02,uv.x);
    float heightSquareCar4 = step(endHeightSquareCar - 0.07,uv.y) - step(endHeightSquareCar,uv.y);
    float heightSquareCar3 = step(beginHeightSquareCar + .02,uv.y) - step(endHeightSquareCar - .001,uv.y);
    renderCar = mix(renderCar, redUcs, drawRectangle(widthSquareCar3 , heightSquareCar4));
    renderCar = mix(renderCar, blue, drawRectangle(widthSquareCar3 , heightSquareCar3));

    float drawStar = dStar(vec2(uv.x, uv.y), 0.025, 0.35, vec2(movimentTimer + beginWidthSquareCar + 0.2,  beginHeightSquareCar + 0.045));
    vec3 col = vec3(step(0., -drawStar));
    renderCar = mix(renderCar, col, col);


    return renderCar;
}

float drawStreet(){
    vec2 uv = gl_FragCoord.xy / iResolution.xy;
    uv.x *= iResolution.x/iResolution.y;
    float beginWidthStreet = 0.0;
    float endWidthStreet = 2.;
    float beginHeightStreet = 0.;
    float endHeightStreet = 0.4;
    float heightStreet = step(beginHeightStreet,uv.y) - step(endHeightStreet,uv.y);
    float widthStreet = step(beginWidthStreet,uv.x) - step(endWidthStreet,uv.x);
    return heightStreet * widthStreet;
}

float drawBorderStreet(){
    vec2 uv = gl_FragCoord.xy / iResolution.xy;
    uv.x *= iResolution.x/iResolution.y;
    float beginWidthStreet = 0.0;
    float endWidthStreet = 2.;
    float beginHeightSquareCar = .4;
    float endHeightStreet = 0.405;
    float heightStreet = step(beginHeightSquareCar,uv.y) - step(endHeightStreet,uv.y);
    float widthStreet = step(beginWidthStreet,uv.x) - step(endWidthStreet,uv.x);
    return heightStreet * widthStreet;
}


float fundo(){
   vec2 uv = gl_FragCoord.xy / iResolution.xy;
   uv.x *= iResolution.x/iResolution.y;
   return uv.x * uv.y;
}


float line(vec2 p, vec2 a,vec2 b) {
    p -= a, b -= a;
    float h = clamp(dot(p, b) / dot(b, b), 0., 1.);   // proj coord on line
    return length(p - b * h);                         // dist to segment
}


float dashedLine(vec2 R, vec2 U) {

   vec2 P0 = vec2(R.x, .2), P1 = vec2(.0, .2);

   float Ta, l, T = 20./R.y, a0 = hash(0.), a1 = hash(1.), d01 = line(U,P0,P1);

   float dashedLineStreet = S(d01) * movimentLineStreet(P0,P1,a0,a1);
    return dashedLineStreet;
}

float random(float p)
{
    return fract(52.043*sin(p*205.429));
}

vec3 stars(vec2 uv)
{
    vec2 r = roundStars(uv, 0.1);
    float rand = r.x* 10. + r.y;

    uv -= r;
    uv.x += 0.05 * random(rand);
    uv.y += 0.05 * random(rand);

    float blink = random(rand+0.5) < 0.1 ? 0.8 + 0.2 * sin(35.0*iTime+random(rand+1.5)) : 0.0;

    return vec3(max(0.0, 0.8 + blink - iResolution.y * length(uv)));
}


void main()
{
    vec2 uv = gl_FragCoord.xy / iResolution.xy;
    uv.x *= iResolution.x/iResolution.y;

    //Set stars
    vec3 col = stars(uv) + mix(vec3(0.0, 0.1, 0.4), vec3(0.0, 0.0, 0.1), uv.y);
    vec3 exibition = mix(blueSky, col, col);

    float r = drawStreet();
    exibition = mix(exibition, streetColor, r);

    //set dashed line at street
    vec2  R = iResolution.xy, U = vec2(gl_FragCoord.x, gl_FragCoord.y) / R.y;
    float dashedLineStreet = dashedLine(R, U);
    exibition = mix(exibition, yellow, dashedLineStreet);

    float line1Cars =  0.055;
    float line2Cars =  0.255;
    float c = drawBorderStreet();

    vec3 car1 = drawCar(0.25, line1Cars,  1.);
    vec3 car2 = drawCar(1.105, line1Cars, 1.);
    vec3 car3 = drawCar(2., line1Cars, 1.);
    vec3 car4 = drawCar(0.25, line2Cars,  -1.);

    exibition = mix(exibition, yellow, c);
    exibition = mix(exibition, car1, car1);
    exibition = mix(exibition, car2, car2);
    exibition = mix(exibition, car3, car3);
    exibition = mix(exibition, car4, car4);


    color = vec4(exibition, 1.0);

}
