// objects_common.glsl
// pequenos helpers compartilhados usados pelos object modules (hash, triplanar, sdCylinder)
// coloque este arquivo ANTES dos object modules no vetor modules do host.

#ifndef OBJECTS_COMMON_GLSL
#define OBJECTS_COMMON_GLSL

precision highp float;

// --- hash21: dado vec2 -> float pseudo-random [0,1) ---
float hash21(vec2 p) {
    // função estável e comum para ruído simples
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453123);
}

// --- triplanar sampler (usa sampler2D passado pelo caller) ---
vec3 triplanarSample(sampler2D tex, vec3 p, vec3 n, float scale) {
    vec3 px = texture(tex, p.yz * scale).rgb;
    vec3 py = texture(tex, p.xz * scale).rgb;
    vec3 pz = texture(tex, p.xy * scale).rgb;
    vec3 w = abs(n);
    w /= (w.x + w.y + w.z + 1e-6);
    return px * w.x + py * w.y + pz * w.z;
}

// --- sdCylinder: capped cylinder along Y
// p: point in cylinder-local coords (center at origin), r: radius, hh: half-height
float sdCylinder(vec3 p, float r, float hh) {
    // signed distance to an (axis-aligned) capped cylinder
    vec2 d = vec2(length(p.xz) - r, abs(p.y) - hh);
    // if either component positive -> outside, combine; else inside -> max
    return min(max(d.x, d.y), 0.0) + length(max(d, 0.0));
}

#endif // OBJECTS_COMMON_GLSL
