// vanity_module.glsl
precision highp float;

// uniform sampler2D u_tex_vanity;
uniform int u_useTex_vanity;
uniform float u_scale_vanity;

vec2 mapVanity(vec3 p) {
    // half extents ~ 0.50 x 0.25 x 0.30
    vec3 hext = vec3(0.25, 0.5, 0.30);
    float d = sdBox(p, hext);
    return vec2(d, 5.0);
}

vec3 shadeVanity(float matId, vec3 p, vec3 n) {
    // if (u_useTex_vanity == 1) {
    //     return triplanarSample(u_tex_vanity, p, n, max(0.001, u_scale_vanity));
    // }

    return vec3(0.7, 0.2, 1.0);

    vec3 base = vec3(0.94, 0.94, 0.93);
    float v = hash21(p.xz * 8.0);
    base *= 0.98 + (v - 0.5) * 0.04;
    return base;
}

vec3 getVanityDetailNormal(vec3 p, vec3 n) {
    float bump = 0.01;
    float h = hash21(p.xz * 10.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
