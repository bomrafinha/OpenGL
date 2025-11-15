#pragma once

#include <vector>
#include <glm/glm.hpp>
#include "scene_builder.h" // define SceneObject
#include "shader_m.h"

class Renderer {
public:
    // declaração do construtor (sem definição inline)
    Renderer(Shader* unlitShader, Shader* outlineShader);

    // shaders usados pelo renderer (não owned aqui)
    Shader* unlit;
    Shader* outline;

    // passes de render
    void drawOutline(const std::vector<SceneObject>& scene, const glm::mat4& view, const glm::mat4& proj);
    void drawTextured(const std::vector<SceneObject>& scene, const glm::mat4& view, const glm::mat4& proj);
};
