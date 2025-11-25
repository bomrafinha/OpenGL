// box_module.glsl
precision highp float;

uniform sampler2D u_tex_box;
uniform int u_useTex_box;
uniform float u_scale_box;

// half-extents: 0.25 x 0.35 x 0.25 (meters)
vec2 mapBox(vec3 p) {
    vec3 hext = vec3(0.25, 0.35, 0.25);
    float d = sdBox(p, hext);
    // matId único para esta caixa
    return vec2(d, 10.0);
}

vec3 shadeBox(float matId, vec3 p, vec3 n) {
    // Se quiser usar textura triplanar:
    if (u_useTex_box == 1) {
        return triplanarSample(u_tex_box, p, n, max(0.001, u_scale_box));
    }

    // cor simples de destaque (padrão)
    return vec3(0.8, 0.4, 0.15);

}

vec3 getBoxDetailNormal(vec3 p, vec3 n) {
    float bump = 0.01;
    float h = hash21(p.xz * 8.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
