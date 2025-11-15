#include "scene_builder.h"
#include <glm/gtc/matrix_transform.hpp>

void addBox(std::vector<SceneObject>& out, const Mesh& cube, GLuint tex, glm::vec3 pos, glm::vec3 scale, const std::string& name) {
    SceneObject o; o.mesh = cube; o.texture = tex;
    o.model = glm::translate(glm::mat4(1.0f), pos);
    o.model = glm::scale(o.model, scale);
    o.name = name;
    out.push_back(o);
}

void buildSampleHouse(std::vector<SceneObject>& out, const Mesh& cube, const Mesh& plane, const Mesh& cyl, GLuint texWall, GLuint texWood, GLuint texTile)
{
    // floor (wood)
    SceneObject floor; floor.mesh = plane; floor.texture = texWood;
    floor.model = glm::scale(glm::mat4(1.0f), glm::vec3(10.0f,1.0f,10.0f));
    out.push_back(floor);
    // walls (4)
    addBox(out, cube, texWall, glm::vec3(0.0f,1.5f,-5.0f), glm::vec3(10.0f,3.0f,0.2f), "wall_back");
    addBox(out, cube, texWall, glm::vec3(0.0f,1.5f, 5.0f), glm::vec3(10.0f,3.0f,0.2f), "wall_front");
    addBox(out, cube, texWall, glm::vec3(-5.0f,1.5f,0.0f), glm::vec3(0.2f,3.0f,10.0f), "wall_left");
    addBox(out, cube, texWall, glm::vec3(5.0f,1.5f,0.0f), glm::vec3(0.2f,3.0f,10.0f), "wall_right");
    // bedroom: bed (two boxes)
    addBox(out, cube, texWood, glm::vec3(-3.0f,0.4f,-3.0f), glm::vec3(2.0f,0.8f,1.2f), "bed_base");
    addBox(out, cube, texWood, glm::vec3(-3.0f,0.95f,-3.0f), glm::vec3(2.0f,0.2f,1.2f), "bed_mattress");
    // nightstand
    addBox(out, cube, texWood, glm::vec3(-4.5f,0.5f,-3.0f), glm::vec3(0.4f,0.6f,0.4f), "nightstand");
    // living: sofa composed of 3 boxes
    addBox(out, cube, texWall, glm::vec3(2.5f,0.6f,1.5f), glm::vec3(2.0f,0.6f,0.8f), "sofa_seat");
    addBox(out, cube, texWall, glm::vec3(2.5f,1.05f,1.1f), glm::vec3(2.0f,0.4f,0.2f), "sofa_back");
    addBox(out, cube, texWall, glm::vec3(1.0f,0.6f,1.5f), glm::vec3(0.3f,0.6f,0.8f), "sofa_arm_left");
    // table + chairs
    addBox(out, cube, texWood, glm::vec3(0.0f,0.6f,-1.0f), glm::vec3(1.0f,0.1f,1.0f), "table_top");
    addBox(out, cyl, texWood, glm::vec3(0.0f,0.3f,-1.0f), glm::vec3(0.1f,0.6f,0.1f), "table_leg"); // reuse cyl scaled
    // kitchen: fridge (tall box), stove (box)
    addBox(out, cube, texTile, glm::vec3(4.0f,1.0f,-2.0f), glm::vec3(0.8f,2.0f,0.8f), "fridge");
    addBox(out, cube, texTile, glm::vec3(4.0f,0.5f,-4.0f), glm::vec3(1.0f,1.0f,0.6f), "stove");
    // bathroom: box as sink and small toilet (approx)
    addBox(out, cube, texTile, glm::vec3(-4.0f,0.5f,3.5f), glm::vec3(0.8f,0.6f,0.6f), "sink");
    addBox(out, cube, texTile, glm::vec3(-3.0f,0.4f,3.5f), glm::vec3(0.4f,0.6f,0.6f), "toilet");
    // plants / decoration (cylinder + small box)
    addBox(out, cube, texWood, glm::vec3(3.5f,0.3f,3.5f), glm::vec3(0.2f,0.6f,0.2f), "plant_pot");
}
