// gas_module.glsl
precision highp float;

// uniform sampler2D u_tex_gas;
uniform int u_useTex_gas;
uniform float u_scale_gas;

vec2 mapGasCylinder(vec3 p) {
    // Cylinder along Y: height 0.8m, radius 0.18m
    float hh = 0.35;
    float radius = 0.18;
    float d = sdCylinder(p, radius, hh);
    return vec2(d, 8.0);
}

vec3 shadeGasCylinder(float matId, vec3 p, vec3 n) {
    // if (u_useTex_gas == 1) {
    //     return triplanarSample(u_tex_gas, p, n, max(0.001, u_scale_gas));
    // }


    return vec3(1.0, 0.0, 0.0);

    vec3 base = vec3(0.85, 0.18, 0.18);
    float v = hash21(p.xz * 8.0);
    base *= 0.95 + (v - 0.5) * 0.04;
    return base;
}

vec3 getGasDetailNormal(vec3 p, vec3 n) {
    float bump = 0.015;
    float h = hash21(p.xz * 12.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (h - 0.5) + b * (h - 0.5)) * bump);
}
