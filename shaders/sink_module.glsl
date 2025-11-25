// sink_module.glsl
// Pia / bancada separada (mais alta). Apenas pia — sem cooktop.
// mapSink(vec3 p) -> vec2(dist, matId)
// shadeSink(float matId, vec3 p, vec3 n) -> vec3 albedo
// Sem sampler2D / texturas.

precision highp float;

// Assumimos helpers:
// float sdBox(vec3 p, vec3 b);
// float hash21(vec2 p);

vec2 mapSink(vec3 p) {
    // bancada/pia mais alta: extents (largura, altura, profundidade)
    vec3 benchExt = vec3(0.70, 0.37, 0.35); // meia-altura maior que antes
    // centraliza a caixa em y = benchExt.y para apoiá-la no piso
    float d = sdBox(p - vec3(0.0, benchExt.y, 0.0), benchExt);
    return vec2(d, 3.0);
}

vec3 shadeSink(float matId, vec3 p, vec3 n) {
    // cor base da bancada (clara)


    return vec3(0.0, 0.0, 1.0);

    vec3 base = vec3(0.86, 0.86, 0.85);
    float v = hash21(p.xz * 8.0);
    base *= 0.96 + (v - 0.5) * 0.05;

    // desenhar a cuba no tampo: se face superior
    if (n.y > 0.7) {
        vec2 pos = p.xz;
        // cuba retangular (relativa ao centro da bancada)
        vec2 basinCenter = vec2(-0.15, 0.0); // ligeiro recuo para a parede
        float basinHalfX = 0.28;
        float basinHalfZ = 0.12;
        vec2 d = pos - basinCenter;
        if (abs(d.x) < basinHalfX && abs(d.y) < basinHalfZ) {
            // cor do interior da cuba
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
