// stove_module.glsl
// Fogão de 4 bocas (corpo + 4 queimadores rasos)
// mapStove(vec3 p) -> vec2(dist, matId)
// shadeStove(float matId, vec3 p, vec3 n) -> vec3 albedo
// Sem sampler2D / texturas.

precision highp float;

// Assumimos que helpers comuns existem em objects_common.glsl:
// float sdBox(vec3 p, vec3 b);
// float sdCylinder(vec3 p, float r, float hh);
// float hash21(vec2 p);

vec2 mapStove(vec3 p) {
    // Corpo do fogão: half extents (largura, altura, profundidade)
    vec3 bodyExt = vec3(0.35, 0.45, 0.40);
    // posiciona o corpo apoiado no piso: centro em y = bodyExt.y
    float dBody = sdBox(p - vec3(0.0, bodyExt.y, 0.0), bodyExt);

    // Burners: 4 cilindros rasos montados sobre o tampo do corpo
    float burnerRadius = 0.10;
    float burnerExtH = 0.035;
    // centros relativos ao centro do corpo (X,Z)
    vec3 b0 = vec3(-0.22, bodyExt.y + 0.03, -0.16);
    vec3 b1 = vec3( 0.22, bodyExt.y + 0.03, -0.16);
    vec3 b2 = vec3(-0.22, bodyExt.y + 0.03,  0.16);
    vec3 b3 = vec3( 0.22, bodyExt.y + 0.03,  0.16);

    float dB0 = sdCylinder(p - b0, burnerRadius, burnerExtH);
    float dB1 = sdCylinder(p - b1, burnerRadius, burnerExtH);
    float dB2 = sdCylinder(p - b2, burnerRadius, burnerExtH);
    float dB3 = sdCylinder(p - b3, burnerRadius, burnerExtH);

    // União entre corpo e queimadores (min = union)
    float dBurners = min(min(dB0, dB1), min(dB2, dB3));
    float d = min(dBody, dBurners);

    return vec2(d, 2.0);
}

vec3 shadeStove(float matId, vec3 p, vec3 n) {


    return vec3(1.0, 0.7, 0.2);

    // cor base (inox/metal)
    vec3 base = vec3(0.78, 0.79, 0.80);
    float v = hash21(p.xz * 4.0);
    base *= 0.96 + (v - 0.5) * 0.05;

    // se o hit for no tampo, desenhar os queimadores (círculos escuros)
    if (n.y > 0.7) {
        vec2 pos = p.xz;
        vec2 c0 = vec2(-0.22, -0.16);
        vec2 c1 = vec2( 0.22, -0.16);
        vec2 c2 = vec2(-0.22,  0.16);
        vec2 c3 = vec2( 0.22,  0.16);
        float rVis = 0.12; // raio visual do queimador (um pouco maior que o cilindro físico)

        float d0 = length(pos - c0);
        float d1 = length(pos - c1);
        float d2 = length(pos - c2);
        float d3 = length(pos - c3);
        float md = min(min(d0, d1), min(d2, d3));

        if (md < rVis) {
            // anel + centro
            float center = smoothstep(0.0, 0.035, md);
            float ring = smoothstep(0.06, rVis, md) - smoothstep(0.0, 0.035, md);
            vec3 colCenter = vec3(0.06, 0.06, 0.06);
            vec3 colRing   = vec3(0.18, 0.18, 0.18);
            vec3 burnerCol = mix(colCenter, colRing, ring * 0.8);
            return mix(base, burnerCol, 0.95);
        }
    }

    return base;
}

vec3 getStoveDetailNormal(vec3 p, vec3 n) {
    float bump = 0.008;
    float hh = hash21(p.xz * 12.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    return normalize(n + (t * (hh - 0.5) + b * (hh - 0.5)) * bump);
}
