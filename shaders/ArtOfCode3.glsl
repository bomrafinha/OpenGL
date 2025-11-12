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

float Circle(vec2 uv, vec2 p, float r, float blur) {

    float d = length(uv-p);
    float c = smoothstep(r, r - blur, d);
    return c;

}

float Band(float t, float start, float end, float blur) {
    float step1 = smoothstep(start-blur, start+blur, t);
    float step2 = smoothstep(end+blur, end-blur, t);
    return step1 * step2;
}

float Rect(vec2 uv, float left, float right, float bottom, float top, float blur) {
    float band1 = Band(uv.x, left, right, blur);
    float band2 = Band(uv.y, bottom, top, blur);
    return band1 * band2;
}

float Smiley(vec2 uv, vec2 p, float size) {

    uv -= p;
    uv /= size;

    float mask = Circle(uv, vec2(0.0), 0.4, 0.05);
    mask-=Circle(uv, vec2(-0.13,0.2), 0.07, 0.01);
    mask-=Circle(uv, vec2(0.13,0.2), 0.07, 0.01);

    float mouth = Circle(uv, vec2(0.0,0.0), 0.3, 0.02);
    mouth -= Circle(uv, vec2(0.0,0.1), 0.3, 0.02);

    mask -= mouth;

    return mask;
}

void main()
{
    vec2 uv = gl_FragCoord.xy / iResolution.xy; // 0 <-> 1

    uv -= 0.5;  // -0.5 <-> 0.5

    uv.x *= iResolution.x / iResolution.y;  // Corrige aspect ratio

    float mask = Smiley(uv, vec2(-0.3, 0.0), 1.0);

    vec3 col = vec3(1.0,1.0,0.0);

    mask += Smiley(uv, vec2(0.5,0.25), 0.25);
    mask += Smiley(uv, vec2(0.5,0.0), 0.25);
    mask += Smiley(uv, vec2(0.5,-0.25), 0.25);

    //mask = Rect(uv, -0.2, 0.2, -0.3, 0.3, 0.01);

    col *= mask;

	fragColor = vec4(col,1.0);
}


