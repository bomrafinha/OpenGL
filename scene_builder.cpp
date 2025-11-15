#include "scene_builder.h"
#include <glm/gtc/matrix_transform.hpp>

void addBox(std::vector<SceneObject>& out, const Mesh& cube, GLuint tex, glm::vec3 pos, glm::vec3 scale, const std::string& name) {
    SceneObject o; o.mesh = cube; o.texture = tex;
    o.model = glm::translate(glm::mat4(1.0f), pos);
    o.model = glm::scale(o.model, scale);
    o.name = name;
    out.push_back(o);
}

// Exemplo de implementação de buildSampleHouse
// Ajuste posições/escala conforme preferir.
void buildSampleHouse(std::vector<SceneObject>& scene,
                      const Mesh& cubeMesh,
                      const Mesh& planeMesh,
                      const Mesh& cylMesh,
                      unsigned int texWall,
                      unsigned int texWood,
                      unsigned int texTile)
{
    scene.clear();

    // Piso
    SceneObject floor;
    floor.name = "floor";
    floor.mesh = planeMesh;
    floor.texture = texTile;
    floor.outline = false;
    floor.model = glm::translate(glm::mat4(1.0f), glm::vec3(0.0f, 0.0f, 0.0f));
    floor.model = glm::scale(floor.model, glm::vec3(10.0f, 1.0f, 10.0f));
    scene.push_back(floor);

    // Paredes (back, front, left, right) — caixas finas (usamos cubeMesh)
    auto makeWall = [&](const std::string &name, glm::vec3 pos, glm::vec3 scale){
        SceneObject o;
        o.name = name;
        o.mesh = cubeMesh;
        o.texture = texWall;
        o.outline = true; // provavelmente quer contorno nas paredes? ajuste conforme desejar
        o.model = glm::translate(glm::mat4(1.0f), pos);
        o.model = glm::scale(o.model, scale);
        scene.push_back(o);
    };
    makeWall("wall_back",  glm::vec3(0.0f, 1.5f, -5.0f), glm::vec3(10.0f, 3.0f, 0.2f));
    makeWall("wall_front", glm::vec3(0.0f, 1.5f,  5.0f), glm::vec3(10.0f, 3.0f, 0.2f));
    makeWall("wall_left",  glm::vec3(-5.0f,1.5f,  0.0f), glm::vec3(0.2f, 3.0f, 10.0f));
    makeWall("wall_right", glm::vec3( 5.0f,1.5f,  0.0f), glm::vec3(0.2f, 3.0f, 10.0f));

    // Exemplo: tampo de mesa (plate) e perna (cylinder)
    SceneObject tableTop;
    tableTop.name = "table_top";
    tableTop.mesh = cubeMesh;
    tableTop.texture = texWood;
    tableTop.outline = true;
    tableTop.model = glm::translate(glm::mat4(1.0f), glm::vec3(0.0f, 0.6f, 0.0f));
    tableTop.model = glm::scale(tableTop.model, glm::vec3(1.0f, 0.1f, 1.0f));
    scene.push_back(tableTop);

    SceneObject tableLeg;
    tableLeg.name = "table_leg";
    tableLeg.mesh = cylMesh;
    tableLeg.texture = texWood;
    tableLeg.outline = true;
    tableLeg.model = glm::translate(glm::mat4(1.0f), glm::vec3(0.0f, 0.3f, 0.0f));
    tableLeg.model = glm::scale(tableLeg.model, glm::vec3(0.1f, 0.6f, 0.1f));
    scene.push_back(tableLeg);

    // Adicione outros móveis (bed, nightstand, sofa, etc.) usando cubeMesh ou cylMesh
    // Exemplo rápido de um objeto extra:
    SceneObject night;
    night.name = "nightstand";
    night.mesh = cubeMesh;
    night.texture = texWood;
    night.outline = true;
    night.model = glm::translate(glm::mat4(1.0f), glm::vec3(-2.5f, 0.5f, -3.0f));
    night.model = glm::scale(night.model, glm::vec3(0.4f, 0.6f, 0.4f));
    scene.push_back(night);

    // OBS: se quiser que muitos objetos não apareçam, defina outline=false ou ajuste mesh.
    // Certifique-se de que os meshes (cubeMesh, planeMesh, cylMesh) têm VAO/VBO e vertexCount válidos.
}
