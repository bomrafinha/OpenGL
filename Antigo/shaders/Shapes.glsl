#version 400

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3        iResolution;           // viewport resolution (in pixels)
uniform float       iTime;                 // shader playback time (in seconds)
uniform vec4        iMouse;
uniform sampler2D   iChannel0;
uniform sampler2D   iChannel1;
uniform int         iFrame;

layout(location = 0) out vec4 fragColor;

// --------------------------------------------------

// Circle - exact   (https://www.shadertoy.com/view/3ltSW2)

float sdCircle( vec2 p, float r )
{
    return length(p) - r;
}

void main() {

    vec4 fragCoord = gl_FragCoord;

	vec2 p = (2.0*fragCoord.xy-iResolution.xy)/iResolution.y;
    vec2 m = (2.0*iMouse.xy-iResolution.xy)/iResolution.y;


    float d = sdCircle(p,abs(sin(iTime)));
	//float d = sdCircle(p,0.5);

	// coloring
    vec3 col = (d>0.0) ? vec3(1.0,0.0,0.0) : vec3(0.0,0.0,1.0);
    col *= 1.0 - exp(-6.0*abs(d));
	//col *= 0.8 + 0.2*cos(150.0*d);
	col = mix( col, vec3(1.0), 1.0-smoothstep(0.0,0.01,abs(d)) );

    if( iMouse.z>0.001 )
    {
    d = sdCircle(m,0.5);
    col = mix(col, vec3(1.0,1.0,0.0), 1.0-smoothstep(0.0, 0.005, abs(length(p-m)-abs(d))-0.0025));
    col = mix(col, vec3(1.0,1.0,0.0), 1.0-smoothstep(0.0, 0.005, length(p-m)-0.015));
    }

	fragColor = vec4(col,1.0);

}
