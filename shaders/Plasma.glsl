// Orchard (Alternative Projection)
// by Dave Hoskins. March 2020
// License Creative Commons Attribution-NonCommercial-ShareAlike 3.0 Unported License.

// This breaks the effect a little...
//#define MOVE_CAMERA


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

const float pi = 3.1415926435;


const vec2 vp = vec2(320.0, 200.0);

//void mainImage( out vec4 fragColor, in vec2 fragCoord )
void main_()
{
    float t = iTime * 10.0 + iMouse.x;
    vec2 uv = gl_FragCoord.xy / iResolution.xy;
    vec2 p0 = (uv - 0.5) * vp;
    vec2 hvp = vp * 0.5;
    vec2 p1d = vec2(cos( t / 98.0),  sin( t / 178.0)) * hvp - p0;
    vec2 p2d = vec2(sin(-t / 124.0), cos(-t / 104.0)) * hvp - p0;
    vec2 p3d = vec2(cos(-t / 165.0), cos( t / 45.0))  * hvp - p0;
    float sum = 0.5 + 0.5 * (
		cos(length(p1d) / 30.0) +
		cos(length(p2d) / 20.0) +
		sin(length(p3d) / 25.0) * sin(p3d.x / 20.0) * sin(p3d.y / 15.0));
    fragColor = texture(iChannel0, vec2(fract(sum), 0));
}

//void mainImage( out vec4 fragColor, in vec2 fragCoord )
void main()
{
    float i = gl_FragCoord.x / iResolution.x;
    vec3 t = (iTime + iMouse.y) / vec3(63.0, 78.0, 45.0);
    vec3 cs = cos(i * pi * 2.0 + vec3(0.0, 1.0, -0.5) * pi + t);
    fragColor = vec4(0.5 + 0.5 * cs, 1.0);
}
