// house_module.glsl
// versão ajustada para depender de common.glsl (não replica primitivas)
// Define a função sceneSDF_house(vec3 p) para representar a casa

#define HAS_SCENE_HOUSE 1

// declarações (implementadas em common.glsl)
float sdBox(vec3 p, vec3 b);
float sdPlane(vec3 p, vec3 n, float h);
float opSubtract(float a, float b);
float opUnion(float a, float b);

// Função SDF da casa (renomeada)
float sceneSDF_house(vec3 p) {
    // Piso (y = 0)
    float floor = sdPlane(p, vec3(0.0, 1.0, 0.0), 0.0);

    // Paredes externas (10x5x8) com centro em y = 2.5
    vec3 houseSize = vec3(5.0, 2.5, 4.0);
    float walls = sdBox(p - vec3(0.0, 2.5, 0.0), houseSize);

    // Interior vazio
    float interior = sdBox(p - vec3(0.0, 2.5, 0.0), houseSize - vec3(0.2, 0.0, 0.2));
    walls = opSubtract(walls, interior);

    // Remove o teto (corta com uma caixa fina)
    float roof = sdBox(p - vec3(0.0, 5.2, 0.0), vec3(6.0, 0.3, 5.0));
    walls = opSubtract(walls, roof);

    // Parede divisória 1 (entre sala e quarto)
    float wall1 = sdBox(p - vec3(-1.5, 2.5, 0.0), vec3(0.1, 2.5, 4.0));
    float door1 = sdBox(p - vec3(-1.5, 1.0, 1.0), vec3(0.15, 1.0, 0.4));
    wall1 = opSubtract(wall1, door1);

    // Parede divisória 2 (entre quarto e banheiro)
    float wall2 = sdBox(p - vec3(-1.5, 2.5, -2.0), vec3(1.8, 2.5, 0.1));
    float door2 = sdBox(p - vec3(-2.5, 1.0, -2.0), vec3(0.4, 1.0, 0.15));
    wall2 = opSubtract(wall2, door2);

    // Janelas
    float window1 = sdBox(p - vec3(4.8, 3.0, 2.0), vec3(0.15, 0.6, 0.8));
    float window2 = sdBox(p - vec3(-4.8, 3.0, 1.0), vec3(0.15, 0.6, 0.8));
    float window3 = sdBox(p - vec3(-2.5, 3.0, -3.8), vec3(0.6, 0.6, 0.15));
    walls = opSubtract(walls, window1);
    walls = opSubtract(walls, window2);
    walls = opSubtract(walls, window3);

    // Combina piso + paredes + divisórias
    float scene = opUnion(floor, walls);
    scene = opUnion(scene, wall1);
    scene = opUnion(scene, wall2);
    return scene;
}
