#include <GL/glew.h>
#include "renderer.h"
#include <glm/gtc/matrix_transform.hpp>
#include <iostream>

Renderer::Renderer(Shader* unlitShader, Shader* outlineShader)
    : unlit(unlitShader), outline(outlineShader)
{
}

// Textured pass: desenha normalmente com texturas ou cor base
void Renderer::drawTextured(const std::vector<SceneObject>& scene, const glm::mat4& view, const glm::mat4& proj)
{
    unlit->use();
    unlit->setMat4("view", view);
    unlit->setMat4("projection", proj);

    // garantir que sampler 'tex0' aponte para GL_TEXTURE0
    unlit->setInt("tex0", 0);

    for (const auto &o : scene) {
        unlit->setMat4("model", o.model);

        if (o.texture != 0) {
            glActiveTexture(GL_TEXTURE0);
            glBindTexture(GL_TEXTURE_2D, o.texture);
            unlit->setBool("useTexture", true);
            unlit->setInt("tex0", 0);
        } else {
            unlit->setBool("useTexture", false);
        }

        glBindVertexArray(o.mesh.VAO);
        glDrawArrays(GL_TRIANGLES, 0, o.mesh.vertexCount);
    }

    // limpeza opcional de estado
    glBindVertexArray(0);
    glBindTexture(GL_TEXTURE_2D, 0);
}

void Renderer::drawOutline(const std::vector<SceneObject>& scene, const glm::mat4& view, const glm::mat4& proj)
{
    glEnable(GL_DEPTH_TEST);

    // Não escrever no depth buffer durante a pass de outline
    glDepthMask(GL_FALSE);

    GLint prevDepthFunc;
    glGetIntegerv(GL_DEPTH_FUNC, &prevDepthFunc);
    glDepthFunc(GL_LEQUAL);

    // usar culling front para desenhar a casca externa
    glEnable(GL_CULL_FACE);
    glCullFace(GL_FRONT);

    outline->use();
    outline->setMat4("view", view);
    outline->setMat4("projection", proj);
    outline->setVec3("color", 0.0f, 0.0f, 0.0f); // cor do contorno

    for (const auto &o : scene) {
        if (!o.outline) continue;
        if (o.mesh.vertexCount == 0) continue; // pula meshes vazios

        // ESCALA PEQUENA: ajuste fino entre 1.01f e 1.03f
        glm::mat4 modelScaled = glm::scale(o.model, glm::vec3(1.02f));
        outline->setMat4("model", modelScaled);

        glBindVertexArray(o.mesh.VAO);
        glDrawArrays(GL_TRIANGLES, 0, o.mesh.vertexCount);
    }

    // restaurar estado OpenGL
    glDepthMask(GL_TRUE);
    glDepthFunc(prevDepthFunc);
    glCullFace(GL_BACK);
    glDisable(GL_CULL_FACE); // opcional: deixe conforme seu padrão
    glBindVertexArray(0);
}
