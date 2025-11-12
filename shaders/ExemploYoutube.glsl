#version 400

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3      iResolution;              // viewport resolution (in pixels)
uniform float     iTime;                    // shader playback time (in seconds)
uniform vec4      iMouse;                   // mouse pixel coords. xy: current (if MLB down), zw: click

layout(location = 0) out vec4 fragColor;

void main()
{

	vec2 p = gl_FragCoord.xy / iResolution.xy;

	//p -= vec2(0.25,0.25);

	vec2 q = p-vec2(0.33,0.7);

    // cor laranja
	//vec3 col = vec3(1.0, 0.4, 0.1);
    // gradiente de laranja para amarelo
    vec3 col = mix(vec3(1.0,0.4,0.1), vec3(1.0,0.8,0.3), sqrt(p.y));

	// gradiente horizontal
	//col *= p.x;

	// gradiente vertical
	//col *= p.y;

	//gradiente diagonal
	//col*= p.x + p.y;

	float folhas = 10.0;

	float r = 0.2 + 0.1 * cos(atan(q.y,q.x)*folhas + 20.0*q.x + 1.0);
	//r *= 2 * sin(iTime);
	//gradiente em distancia do centro
	//col *= length(q);

	//smoothstep
	//float r = 0.2;
	col *= smoothstep(r, r+0.01, length(q));

    r = 0.015;
    // tronco encima e embaixo
    //col *= smoothstep(r, r+0.01, abs(q.x));
    // tronco só embaixo
    //col *= 1.0 - (1.0-smoothstep(r, r+0.01, abs(q.x)))*(1.0-smoothstep(0.0,0.1,q.y));
    // tronco torto pra esquerda
    //col *= 1.0 - (1.0-smoothstep(r, r+0.01, abs(q.x+0.2*sin(2.0*q.y))))*(1.0-smoothstep(0.0,0.1,q.y));
    // gomos do tronco
    r += 0.003*cos(120.0*q.y);
    // solo
    r += exp(-70*p.y);
    // tronco torto pra direita
    col *= 1.0 - (1.0-smoothstep(r, r+0.01, abs(q.x-0.2*sin(2.0*q.y))))*(1.0-smoothstep(0.0,0.1,q.y));


	fragColor = vec4(col, 1.0);
}

