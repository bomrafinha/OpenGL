#version 400

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3      iResolution;              // viewport resolution (in pixels)
uniform float     iTime;                    // shader playback time (in seconds)
uniform vec4      iMouse;                   // mouse pixel coords. xy: current (if MLB down), zw: click

layout(location = 0) out vec4 fragColor;

//---------------------------------------------------

// Plot a line on Y using a value between 0.0-1.0
float plot(vec2 st, float pct){
    return  smoothstep( pct-0.05, pct, st.y) -
            smoothstep( pct, pct+0.05, st.y);
}

void main() {

    vec2 st = gl_FragCoord.xy/iResolution.xy;

    st = 4.0 * st;
    st -= 1.5;

    //float y = sin((st.x/st.y)*iTime);
    st.x += iTime;
    float y = sin(5.0*st.x);

    vec3 line_color = vec3(0.0,1.0,0.0);

    // Get all values associated with geometric line
    float line_values = plot(st,y);

    vec3 line = line_color * line_values;


    vec3 canvas = line;
	fragColor = vec4( canvas, 1.0 );

}

