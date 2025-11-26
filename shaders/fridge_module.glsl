precision highp float;

uniform sampler2D u_tex_fridge;
uniform int u_useTex_fridge;

vec2 mapFridge(vec3 p) {
    vec3 hext = vec3(0.35, 0.9, 0.30);
    float d = sdBox(p, hext);
    return vec2(d, 1.0);
}

vec3 shadeFridge(float matId, vec3 p, vec3 n) {
    if (u_useTex_fridge == 1) {
        return triplanarSample(u_tex_fridge, p, n, 1.0);
    }
    return vec3(0.95, 0.96, 0.97);
}

vec3 getFridgeDetailNormal(vec3 p, vec3 n) {
    float bump = 0.01;
    float h = hash21(p.xz * 10.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
