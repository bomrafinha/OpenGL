// fridge_module.glsl
precision highp float;

// Texture uniforms (sampler lines commented for now)
// uniform sampler2D u_tex_fridge;
uniform int u_useTex_fridge;
uniform float u_scale_fridge;

vec2 mapFridge(vec3 p) {
    // half extents: 0.35, 0.9, 0.30 (meters)
    vec3 hext = vec3(0.35, 0.9, 0.30);
    float d = sdBox(p, hext);
    float matId = 1.0;
    return vec2(d, matId);
}

vec3 shadeFridge(float matId, vec3 p, vec3 n) {
    // if (u_useTex_fridge == 1) {
    //     return triplanarSample(u_tex_fridge, p, n, max(0.001, u_scale_fridge));
    // }

    return vec3(1.0, 1.0, 0.0);

    vec3 base = vec3(0.95, 0.96, 0.97);
    float v = hash21(p.xz * 4.0);
    base *= 0.95 + 0.1 * (v - 0.5);
    return base;
}

vec3 getFridgeDetailNormal(vec3 p, vec3 n) {
    float bump = 0.01;
    float h = hash21(p.xz * 10.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    vec3 pert = n + (t * (h - 0.5) + b * (h - 0.5)) * bump;
    return normalize(pert);
}
