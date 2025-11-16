// barrel_module.glsl
// Um barril simples aproximado por dois discos + cilindro (vertical)
// usa sdCylinder da common.glsl

#define HAS_BARREL 1

float sdCylinder(vec3 p, vec2 h); // from common

float sceneSDF_barrel(vec3 p) {
    // Barril centrado na origem; faça a base no y=0 aproximando:
    // radius = 0.35, half-height = 0.6
    return sdCylinder(p - vec3(0.0, 0.6, 0.0), vec2(0.35, 0.6));
}
