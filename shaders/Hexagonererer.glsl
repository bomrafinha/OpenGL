#version 400

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3      iResolution;           // viewport resolution (in pixels)
uniform float     iTime;                 // shader playback time (in seconds)
uniform vec2 iMouse;

uniform sampler2D iChannel0;
uniform sampler2D iChannel1;
uniform sampler2D iChannel2;


layout(location = 0) out vec4 fragColor;

#define fdist 1.

float terrible_sdf(vec2 p)
{
    p *= 3.;
    p.x *= .5 * 2.; //0.57735
    p += 0.5;
	p.y += floor(p.x) * 0.5;
    vec2 c = floor(p);
	p = abs(fract(p) - 0.5);
	return abs(max(p.x * 1.5 + p.y, p.y * 2.0) - 1.0);
}

float terrible_hex(vec3 ro, vec3 rd, float height, float scale)
{
    float d = (height-ro.z) / rd.z;
    vec2 planeuv = ro.xy + d * rd.xy;

    return step(terrible_sdf(planeuv * scale), 0.1);
}

void main()
//void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    // Normalized pixel coordinates (from 0 to 1)
    vec3 ro = vec3(sin(iTime), cos(iTime), 2.+sin(iTime/3.) + sin(iTime * 10.) * smoothstep(0.6, 0.9, abs(sin(iTime/4.))));
    //vec3 ro = vec3(0., 0.01, 100.);
    vec3 target = vec3(0.);

    vec2 uv = (gl_FragCoord.xy-iResolution.xy*0.5)/iResolution.x;
    vec3 nw = normalize(target-ro);
    vec3 up = vec3(0.,0.,1.);
    vec3 nu = cross(nw, up);
    vec3 nv = cross(nu, nw);
   	vec3 rd = normalize(nw*fdist + uv.x*nu + uv.y*nv);


    float hex = terrible_hex(ro, rd, 0., 1.);
    float hex2 = terrible_hex(ro, rd, -1. + 0.5 * sin(iTime*1.75), 2. + smoothstep(0.4, 0.6, sin(iTime*0.8)));


    // Output to screen
    fragColor = vec4(mix(vec3(hex), vec3(0.8, 0.8, 1.) * hex2, 1.-hex),1.0);
}
