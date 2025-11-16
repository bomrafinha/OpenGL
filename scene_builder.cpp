// Substitua a implementação existente de buildSampleHouse por ESTE bloco.
// Usa cubeMesh, planeMesh e cylMesh fornecidos pelo main.
#include "scene_builder.h"
#include <glm/gtc/matrix_transform.hpp>

void buildSampleHouse(std::vector<SceneObject>& scene,
                      const Mesh& cubeMesh,
                      const Mesh& planeMesh,
                      const Mesh& cylMesh,
                      unsigned int texWall,
                      unsigned int texWood,
                      unsigned int texTile,
                      unsigned int texFabric)
{
    scene.clear();

    // Piso (plane)
    SceneObject floor;
    floor.name = "floor";
    floor.mesh = planeMesh;
    floor.texture = texTile;
    floor.outline = false;
    floor.model = glm::mat4(1.0f);
    floor.model = glm::translate(floor.model, glm::vec3(0.0f, 0.0f, 0.0f));
    floor.model = glm::scale(floor.model, glm::vec3(10.0f, 1.0f, 10.0f));
    scene.push_back(floor);

    // Paredes (cubos finos)
    auto addWall = [&](const std::string &name, glm::vec3 pos, glm::vec3 scale){
        SceneObject o;
        o.name = name;
        o.mesh = cubeMesh;
        o.texture = texWall;
        o.outline = true;
        o.model = glm::translate(glm::mat4(1.0f), pos);
        o.model = glm::scale(o.model, scale);
        scene.push_back(o);
    };
    addWall("wall_back",  glm::vec3(0.0f, 1.5f, -5.0f), glm::vec3(10.0f, 3.0f, 0.2f));
    addWall("wall_front", glm::vec3(0.0f, 1.5f,  5.0f), glm::vec3(10.0f, 3.0f, 0.2f));
    addWall("wall_left",  glm::vec3(-5.0f,1.5f,  0.0f), glm::vec3(0.2f, 3.0f, 10.0f));
    addWall("wall_right", glm::vec3( 5.0f,1.5f,  0.0f), glm::vec3(0.2f, 3.0f, 10.0f));

    // Mesa: tampo + perna
    SceneObject tableTop;
    tableTop.name = "table_top";
    tableTop.mesh = cubeMesh;
    tableTop.texture = texWood;
    tableTop.outline = true;
    tableTop.model = glm::translate(glm::mat4(1.0f), glm::vec3(0.0f, 0.75f, 0.0f));
    tableTop.model = glm::scale(tableTop.model, glm::vec3(2.0f, 0.1f, 1.0f));
    scene.push_back(tableTop);

    SceneObject tableLeg;
    tableLeg.name = "table_leg";
    tableLeg.mesh = cylMesh;
    tableLeg.texture = texWood;
    tableLeg.outline = true;

        // table top já criado
    // agora cria 4 pernas ao redor do tampo
    std::vector<glm::vec3> legOffsets = {
        glm::vec3(-0.9f, -0.35f, -0.45f),
        glm::vec3( 0.9f, -0.35f, -0.45f),
        glm::vec3(-0.9f, -0.35f,  0.45f),
        glm::vec3( 0.9f, -0.35f,  0.45f)
    };
    for (int i = 0; i < 4; ++i) {
        SceneObject leg = tableLeg;            // copia as propriedades básicas
        leg.name = "table_leg_" + std::to_string(i);
        glm::mat4 m = glm::translate(glm::mat4(1.0f), glm::vec3(0.0f, 0.35f, 0.0f));
        m = glm::translate(m, legOffsets[i]);
        m = glm::scale(m, glm::vec3(0.1f, 0.7f, 0.1f));
        leg.model = m;
        scene.push_back(leg);
    }

    // Cama (base + mattress)
    SceneObject bedBase;
    bedBase.name = "bed_base";
    bedBase.mesh = cubeMesh;
    bedBase.texture = texWood;
    bedBase.outline = true;
    bedBase.model = glm::translate(glm::mat4(1.0f), glm::vec3(-3.0f, 0.4f, -2.5f));
    bedBase.model = glm::scale(bedBase.model, glm::vec3(2.0f, 0.8f, 1.2f));
    scene.push_back(bedBase);

    SceneObject bedMattress;
    bedMattress.name = "bed_mattress";
    bedMattress.mesh = cubeMesh;
    bedMattress.texture = texFabric;
    bedMattress.outline = true;
    bedMattress.model = glm::translate(glm::mat4(1.0f), glm::vec3(-3.0f, 1.0f, -2.5f));
    bedMattress.model = glm::scale(bedMattress.model, glm::vec3(2.0f, 0.2f, 1.2f));
    scene.push_back(bedMattress);

    // Criar uma mesinha de cabeceira (nightstand)
    SceneObject night;
    night.name = "nightstand";
    night.mesh = cubeMesh;
    night.texture = texWood;
    night.outline = true;
    night.model = glm::translate(glm::mat4(1.0f), glm::vec3(-4.2f, 0.5f, -2.2f));
    night.model = glm::scale(night.model, glm::vec3(0.4f, 0.6f, 0.4f));
    scene.push_back(night);

    // Sofá simples (seat + back + arm)
    SceneObject sofaSeat;
    sofaSeat.name = "sofa_seat";
    sofaSeat.mesh = cubeMesh;
    sofaSeat.texture = texFabric;
    sofaSeat.outline = true;
    sofaSeat.model = glm::translate(glm::mat4(1.0f), glm::vec3(2.5f, 0.35f, 1.0f));
    sofaSeat.model = glm::scale(sofaSeat.model, glm::vec3(1.4f, 0.7f, 0.8f));
    scene.push_back(sofaSeat);

    SceneObject sofaBack;
    sofaBack.name = "sofa_back";
    sofaBack.mesh = cubeMesh;
    sofaBack.texture = texFabric;
    sofaBack.outline = true;
    sofaBack.model = glm::translate(glm::mat4(1.0f), glm::vec3(2.5f, 0.8f, 0.4f));
    sofaBack.model = glm::scale(sofaBack.model, glm::vec3(1.4f, 0.4f, 0.2f));
    scene.push_back(sofaBack);

    // geladeira
    SceneObject fridge;
    fridge.name = "fridge";
    fridge.mesh = cubeMesh;
    fridge.texture = texWall;
    fridge.outline = true;
    fridge.model = glm::translate(glm::mat4(1.0f), glm::vec3(3.5f, 1.0f, -1.5f));
    fridge.model = glm::scale(fridge.model, glm::vec3(0.8f, 2.0f, 0.8f));
    scene.push_back(fridge);

    SceneObject stove;
    stove.name = "stove";
    stove.mesh = cubeMesh;
    stove.texture = texTile;
    stove.outline = true;
    stove.model = glm::translate(glm::mat4(1.0f), glm::vec3(3.5f, 0.5f, -3.5f));
    stove.model = glm::scale(stove.model, glm::vec3(0.8f, 1.0f, 0.6f));
    scene.push_back(stove);

    // plantas e outros pequenos objetos
    SceneObject plant;
    plant.name = "plant_pot";
    plant.mesh = cylMesh;
    plant.texture = texFabric;
    plant.outline = true;
    plant.model = glm::translate(glm::mat4(1.0f), glm::vec3(1.5f, 0.3f, 3.0f));
    plant.model = glm::scale(plant.model, glm::vec3(0.3f, 0.6f, 0.3f));
    scene.push_back(plant);

    // cadeira (4 pernas + assento simples) — exemplo simples usando cubeMesh
    SceneObject chairSeat;
    chairSeat.name = "chair_seat";
    chairSeat.mesh = cubeMesh;
    chairSeat.texture = texWood;
    chairSeat.outline = true;
    chairSeat.model = glm::translate(glm::mat4(1.0f), glm::vec3(1.7f, 0.4f, -0.5f));
    chairSeat.model = glm::scale(chairSeat.model, glm::vec3(0.4f, 0.1f, 0.4f));
    scene.push_back(chairSeat);
}
