#ifndef SCENE_OBJECT_H
#define SCENE_OBJECT_H

#include <string>
#include <glm/glm.hpp>
#include "mesh_primitives.h" // assume que Mesh está definido aqui

// Estrutura mínima que o resto do código espera
struct SceneObject {
    std::string name;
    Mesh mesh;           // Mesh definido em mesh_primitives.h
    unsigned int texture;
    glm::mat4 model;
    bool outline;
};

#endif // SCENE_OBJECT_H
