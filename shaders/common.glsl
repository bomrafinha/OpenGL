// common.glsl
// Utilitários SDF e primitivas compartilhadas entre módulos.
// NÃO deve conter "#version" nem "main".

// signed distance to axis-aligned box with half-sizes b
float sdBox(vec3 p, vec3 b) {
    vec3 q = abs(p) - b;
    return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0);
}

// signed distance to a vertical cylinder (radius, half-height)
float sdCylinder(vec3 p, vec2 h) {
    vec2 d = abs(vec2(length(p.xz), p.y)) - h;
    return min(max(d.x, d.y), 0.0) + length(max(d, 0.0));
}

// signed distance to plane with normal n and offset h (dot(p,n)+h)
float sdPlane(vec3 p, vec3 n, float h) {
    return dot(p, n) + h;
}

// boolean ops
float opUnion(float a, float b) { return min(a, b); }
float opSubtract(float a, float b) { return max(a, -b); }
float opIntersect(float a, float b) { return max(a, b); }

// smooth union (optional, small k)
float opSmoothUnion(float a, float b, float k) {
    float h = clamp(0.5 + 0.5*(b - a)/k, 0.0, 1.0);
    return mix(b, a, h) - k*h*(1.0 - h);
}
