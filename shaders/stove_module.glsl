// stove_module.glsl
precision highp float;

// uniform sampler2D u_tex_stove;
uniform int u_useTex_stove;
uniform float u_scale_stove;

vec2 mapStove(vec3 p) {
    // half extents ~ 0.35 x 0.15 x 0.30
    vec3 hext = vec3(0.35, 0.15, 0.30);
    float d = sdBox(p, hext);
    return vec2(d, 0.0);
}

vec3 shadeStove(float matId, vec3 p, vec3 n) {
    // if (u_useTex_stove == 1) {
    //     return triplanarSample(u_tex_stove, p, n, max(0.001, u_scale_stove));
    // }
    vec3 top = vec3(0.12, 0.12, 0.13);
    float v = hash21(p.xz * 6.0);
    top += (v - 0.5) * 0.02;
    return top;
}

vec3 getStoveDetailNormal(vec3 p, vec3 n) {
    float bump = 0.01;
    float h = hash21(p.xz * 8.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
