#version 400

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3      iResolution;           // viewport resolution (in pixels)
uniform float     iTime;                 // shader playback time (in seconds)
uniform vec4      iMouse;
uniform sampler2D iChannel0;

layout(location = 0) out vec4 fragColor;

void main()
{

    vec2 fragCoord = gl_FragCoord.xy;	

    vec3 col;
    float t = iTime*.3;
    vec2 uv = (fragCoord-iResolution.xy)/iResolution.y+vec2(t+2.0);
        int c = 0;
        for(int i=0;i<9;i++)
        {
            c = i%3;
            float factor = 1.5;
            vec2 uv1 = uv;
            uv /= factor;
            uv += uv1;
            uv += (sin(uv.x-uv.y)+sin(uv.y-t)+sin(t-uv.x))/factor;
            uv *= factor;
            col[c] += sin(uv.x+uv.y);
        }
    fragColor = vec4(col*100.0,1.0);
}
