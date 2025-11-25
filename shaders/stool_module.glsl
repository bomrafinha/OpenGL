// stool_module.glsl
precision highp float;

// habilitado para usar textura triplanar (não cria classes novas)
uniform sampler2D u_tex_stool;
uniform int u_useTex_stool;
uniform float u_scale_stool;

vec2 mapStool(vec3 p) {
    // Cylinder: height ~0.45m (hh=0.225), radius ~0.25
    float hh = 0.225;
    float radius = 0.25;
    float d = sdCylinder(p, radius, hh);
    return vec2(d, 9.0);
}

vec3 shadeStool(float matId, vec3 p, vec3 n) {
    // se o host ativar texturas, usa triplanar; caso contrário, fallback procedural
    if (u_useTex_stool == 1) {
        return triplanarSample(u_tex_stool, p, n, max(0.001, u_scale_stool));
    }

    return vec3(1.0, 0.0, 1.0);
}

vec3 getStoolDetailNormal(vec3 p, vec3 n) {
    float bump = 0.03;
    float h = hash21(p.xz * 25.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
