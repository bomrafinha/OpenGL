#version 400

out vec4 fragColor;

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3      iResolution;           // viewport resolution (in pixels)
uniform float     iTime;                 // shader playback time (in seconds)
uniform vec4 iMouse;
uniform sampler2D iChannel0;
uniform sampler2D iChannel1;
uniform sampler2D iChannel2;
uniform sampler2D iChannel3;
uniform int iFrame;

layout(location = 0) out vec4 color;

void main()
{
    vec2 uv = gl_FragCoord.xy / iResolution.xy; // 0 <-> 1

    uv -= 0.5;  // -0.5 <-> 0.5

    uv.x *= iResolution.x / iResolution.y;  // Corrige aspect ratio

    float d = length(uv);
    float c = d;
    float r = 0.3;

    if(d < 0.3) {
        c = 1.0;
    } else {
        c = 0.0;
    }

    c = smoothstep(r, r - 0.01, d);

	fragColor = vec4(vec3(c) ,1.0);
}


