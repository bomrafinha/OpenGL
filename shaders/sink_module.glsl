// sink_module.glsl
precision highp float;

// uniform sampler2D u_tex_sink;
uniform int u_useTex_sink;
uniform float u_scale_sink;

vec2 mapSink(vec3 p) {
    // half extents ~ 0.60 x 0.15 x 0.30
    vec3 hext = vec3(0.60, 0.15, 0.30);
    float d = sdBox(p, hext);
    return vec2(d, 0.0);
}

vec3 shadeSink(float matId, vec3 p, vec3 n) {
    // if (u_useTex_sink == 1) {
    //     return triplanarSample(u_tex_sink, p, n, max(0.001, u_scale_sink));
    // }
    vec3 base = vec3(0.85, 0.85, 0.83);
    float v = hash21(p.xz * 10.0);
    base *= 0.95 + (v - 0.5) * 0.06;
    return base;
}

vec3 getSinkDetailNormal(vec3 p, vec3 n) {
    float bump = 0.01;
    float h = hash21(p.xz * 12.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
