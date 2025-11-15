#include "renderer.h"
#include <glm/gtc/matrix_transform.hpp>

void Renderer::drawOutline(const std::vector<SceneObject>& scene, const glm::mat4& view, const glm::mat4& proj)
{
    glEnable(GL_CULL_FACE);
    glCullFace(GL_FRONT); // cull front faces to draw backfaces as outline
    outline->use();
    outline->setMat4("view", view);
    outline->setMat4("projection", proj);
    for (auto &o : scene) {
        glm::mat4 modelScaled = glm::scale(o.model, glm::vec3(1.03f));
        outline->setMat4("model", modelScaled);
        outline->setVec3("color", 0.0f, 0.0f, 0.0f);
        glBindVertexArray(o.mesh.VAO);
        glDrawArrays(GL_TRIANGLES, 0, o.mesh.vertexCount);
    }
    glCullFace(GL_BACK);
}

void Renderer::drawTextured(const std::vector<SceneObject>& scene, const glm::mat4& view, const glm::mat4& proj)
{
    unlit->use();
    unlit->setMat4("view", view);
    unlit->setMat4("projection", proj);
    for (auto &o : scene) {
        unlit->setMat4("model", o.model);
        if (o.texture) {
            glActiveTexture(GL_TEXTURE0);
            glBindTexture(GL_TEXTURE_2D, o.texture);
            unlit->setInt("tex0", 0);
            unlit->setBool("useTexture", true);
        } else {
            unlit->setBool("useTexture", false);
        }
        glBindVertexArray(o.mesh.VAO);
        glDrawArrays(GL_TRIANGLES, 0, o.mesh.vertexCount);
    }
}
