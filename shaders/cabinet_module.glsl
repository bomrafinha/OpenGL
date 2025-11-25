// cabinet_module.glsl
precision highp float;

// uniform sampler2D u_tex_cabinet;
uniform int u_useTex_cabinet;
uniform float u_scale_cabinet;

vec2 mapCabinet(vec3 p) {
    // half extents ~ 0.60 x 0.25 x 0.18
    vec3 hext = vec3(0.60, 0.25, 0.18);
    float d = sdBox(p, hext);
    return vec2(d, 4.0);
}

vec3 shadeCabinet(float matId, vec3 p, vec3 n) {
    // if (u_useTex_cabinet == 1) {
    //     return triplanarSample(u_tex_cabinet, p, n, max(0.001, u_scale_cabinet));
    // }

    return vec3(0.0, 1.0, 1.0);

    vec3 base = vec3(0.92, 0.90, 0.87);
    float v = hash21(p.xz * 4.0);
    base *= 0.96 + (v - 0.5) * 0.05;
    return base;
}

vec3 getCabinetDetailNormal(vec3 p, vec3 n) {
    float bump = 0.008;
    float h = hash21(p.xz * 8.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
