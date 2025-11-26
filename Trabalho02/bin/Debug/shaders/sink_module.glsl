precision highp float;

uniform sampler2D u_tex_sink;
uniform int u_useTex_sink;

vec2 mapSink(vec3 p) {
    vec3 benchExt = vec3(0.70, 0.37, 0.35);
    float d = sdBox(p - vec3(0.0, benchExt.y, 0.0), benchExt);
    return vec2(d, 3.0);
}

vec3 shadeSink(float matId, vec3 p, vec3 n) {
    if (u_useTex_sink == 1) {
        return triplanarSample(u_tex_sink, p, n, 1.0);
    }

    vec3 base = vec3(0.86, 0.86, 0.85);
    if (n.y > 0.7) {
        vec2 pos = p.xz;
        vec2 basinCenter = vec2(-0.15, 0.0);
        float basinHalfX = 0.28;
        float basinHalfZ = 0.12;
        vec2 d = pos - basinCenter;
        if (abs(d.x) < basinHalfX && abs(d.y) < basinHalfZ) {
            vec3 basinCol = vec3(0.78, 0.80, 0.86);
            return mix(base, basinCol, 0.95);
        }
    }
    return base;
}

vec3 getSinkDetailNormal(vec3 p, vec3 n) {
    float bump = 0.01;
    float hh = hash21(p.xz * 14.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (hh - 0.5) + b * (hh - 0.5)) * bump);
}
