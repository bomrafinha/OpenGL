#pragma once
#include "mesh_primitives.h"
#include <glm/glm.hpp>
#include <vector>
#include <string>

struct SceneObject {
    Mesh mesh;
    GLuint texture;
    glm::mat4 model;
    std::string name;
    bool outline = true; // novo: por padrão desenha outline, permitimos desligar por objeto
};

// ADICIONADO texFabric no final da lista de parâmetros
void buildSampleHouse(std::vector<SceneObject>& out, const Mesh& cube, const Mesh& plane, const Mesh& cyl, GLuint texWall, GLuint texWood, GLuint texTile, GLuint texFabric);
