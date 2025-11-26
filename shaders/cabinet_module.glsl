precision highp float;

uniform sampler2D u_tex_cabinet;
uniform int u_useTex_cabinet;

vec2 mapCabinet(vec3 p) {
    vec3 hext = vec3(0.60, 0.25, 0.18);
    float d = sdBox(p, hext);
    return vec2(d, 4.0);
}

vec3 shadeCabinet(float matId, vec3 p, vec3 n) {
    if (u_useTex_cabinet == 1) {
        return triplanarSample(u_tex_cabinet, p, n, 1.0);
    }
    return vec3(0.92, 0.90, 0.87);
}

vec3 getCabinetDetailNormal(vec3 p, vec3 n) {
    float bump = 0.008;
    float h = hash21(p.xz * 8.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
