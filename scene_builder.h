#pragma once
#include "mesh_primitives.h"
#include <glm/glm.hpp>
#include <vector>
struct SceneObject {
    Mesh mesh;          // reference mesh (VAO etc)
    GLuint texture;     // texture id (0 = none)
    glm::mat4 model;
    std::string name;
};
void buildSampleHouse(std::vector<SceneObject>& out, const Mesh& cube, const Mesh& plane, const Mesh& cyl, GLuint texWall, GLuint texWood, GLuint texTile);
