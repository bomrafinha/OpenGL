#version 400

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3      iResolution;              // viewport resolution (in pixels)
uniform float     iTime;                    // shader playback time (in seconds)
uniform vec4      iMouse;                   // mouse pixel coords. xy: current (if MLB down), zw: click

layout(location = 0) out vec4 fragColor;

void main()
//void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    // Normalized pixel coordinates (from 0 to 1)
    vec2 p = fragCoord/iResolution.xy;
    vec2 p = gl_FragCoord.xy/iResolution.xy;

    //vec2 q = p - vec2(0.3,0.7*(abs(sin(iTime))));
    vec2 q = p - vec2(0.3,0.7);


    // Time varying pixel color
    vec3 col = mix(vec3(1.0,0.0,0.3),vec3(1.0,0.8,0.3),sqrt(p.y));

    float r = 0.2 + 0.1 * cos(atan(q.y,q.x)*10.0+20.0 * q.x);

    col *= smoothstep(r,r+0.01,length(q));

    r = 0.015;
    r += 0.002 * cos(120.0*q.y);
    r += exp(-30.0*p.y);

    col *= 1.0 - (1.0 - smoothstep(r, r+0.0002, abs(q.x - 0.25 * sin(2.0*q.y)))) * (1.0-smoothstep(0.0,0.1,q.y));

    // Output to screen
    fragColor = vec4(col,1.0);
}
