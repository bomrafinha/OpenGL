// box_module.glsl
// Um módulo pequeno que expõe sceneSDF_box(vec3 p)
// Box com half-size 0.5 (ou ajuste para o tamanho desejado)

#define HAS_BOX 1

float sdBox(vec3 p, vec3 b); // from common

float sceneSDF_box(vec3 p) {
    // caixa centrada na origem com half-sizes 0.5
    return sdBox(p, vec3(0.5, 0.5, 0.5));
}
