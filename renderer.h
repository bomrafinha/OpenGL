#pragma once
#include "scene_builder.h"
#include "shader_m.h"
class Renderer {
public:
    Shader* unlit;
    Shader* outline;
    Renderer(Shader* unlitShader, Shader* outlineShader) : unlit(unlitShader), outline(outlineShader) {}
    void drawOutline(const std::vector<SceneObject>& scene, const glm::mat4& view, const glm::mat4& proj);
    void drawTextured(const std::vector<SceneObject>& scene, const glm::mat4& view, const glm::mat4& proj);
};
