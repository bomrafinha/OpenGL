#version 400

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3      iResolution;           // viewport resolution (in pixels)
uniform float     iTime;                 // shader playback time (in seconds)
uniform vec4 iMouse;
uniform sampler2D iChannel0;
uniform sampler2D iChannel1;
uniform int iFrame;

layout(location = 0) out vec4 fragColor;

// --------------------------------------------------

void main() {

  vec4 fragCoord = gl_FragCoord;
  vec4 color = vec4(0.0,0.0,1.0,1.0);

  vec2 pos = fragCoord.xy / iResolution.xy;

  vec3 circle = vec3(0.5,0.5,0.3);
  float d = 0.6 - length(pos - circle.xy) - circle.z;
  //d = step(0.0,d);
  d = smoothstep(0.0,0.01,d);

  //fragColor = vec4(d, d, d, 1.0);
  fragColor = color * d;
}
