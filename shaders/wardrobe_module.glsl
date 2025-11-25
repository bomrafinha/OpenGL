// wardrobe_module.glsl
precision highp float;

// uniform sampler2D u_tex_wardrobe;
uniform int u_useTex_wardrobe;
uniform float u_scale_wardrobe;

vec2 mapWardrobe(vec3 p) {
    // half extents ~ 0.6 x 1.0 x 0.5
    vec3 hext = vec3(0.9, 1.0, 0.25);
    float d = sdBox(p, hext);
    // matId único para wardrobe (ex.: 2.0)
    return vec2(d, 7.0);
}

vec3 shadeWardrobe(float matId, vec3 p, vec3 n) {
    // se você ativar texturas, pode descomentar e usar triplanarSample
    // if (u_useTex_wardrobe == 1) {
    //     return triplanarSample(u_tex_wardrobe, p, n, max(0.001, u_scale_wardrobe));
    // }

    // cor de teste / padrão
    return vec3(0.7, 1.0, 0.2);

    // fallback procedural (não alcançável enquanto o return acima existir)
    vec3 base = vec3(0.86, 0.78, 0.70);
    float v = hash21(p.xz * 3.0);
    base *= 0.97 + (v - 0.5) * 0.05;
    return base;
}

vec3 getWardrobeDetailNormal(vec3 p, vec3 n) {
    float bump = 0.01;
    float h = hash21(p.xz * 5.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
