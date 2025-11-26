precision highp float;

uniform sampler2D u_tex_wardrobe;
uniform int u_useTex_wardrobe;

vec2 mapWardrobe(vec3 p) {
    vec3 hext = vec3(0.9, 1.0, 0.25);
    float d = sdBox(p, hext);
    return vec2(d, 7.0);
}

vec3 shadeWardrobe(float matId, vec3 p, vec3 n) {
    if (u_useTex_wardrobe == 1) {
        return triplanarSample(u_tex_wardrobe, p, n, 1.0);
    }
    return vec3(0.86, 0.78, 0.70);
}

vec3 getWardrobeDetailNormal(vec3 p, vec3 n) {
    float bump = 0.01;
    float h = hash21(p.xz * 5.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
