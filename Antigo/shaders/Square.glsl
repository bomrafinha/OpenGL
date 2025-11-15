#version 400

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3      iResolution;              // viewport resolution (in pixels)
uniform float     iTime;                    // shader playback time (in seconds)
uniform vec4      iMouse;                   // mouse pixel coords. xy: current (if MLB down), zw: click

layout(location = 0) out vec4 fragColor;

//---------------------------------------------------

void main() {

    vec2 st = gl_FragCoord.xy/iResolution.xy;

    vec3 red = vec3(1.0, 0.0, 0.0);

    vec3 canvas = vec3(0.0);

    float dimension = 0.3;
    vec2 left_bottom = step(vec2(dimension),st);
    vec2 right_top = step(vec2(dimension),1.0 - st);

    canvas = red * left_bottom.x * left_bottom.y * right_top.x * right_top.y;

	fragColor = vec4( canvas, 1.0 );

}

