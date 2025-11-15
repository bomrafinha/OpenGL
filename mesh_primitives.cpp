#include "mesh_primitives.h"

#include <glm/glm.hpp>

#include <cmath>

// helper: create and upload VAO/VBO
static Mesh makeMesh(const std::vector<float>& data, int strideFloats)
{
    Mesh m{};
    glGenVertexArrays(1, &m.VAO);
    glGenBuffers(1, &m.VBO);
    glBindVertexArray(m.VAO);
    glBindBuffer(GL_ARRAY_BUFFER, m.VBO);
    glBufferData(GL_ARRAY_BUFFER, data.size() * sizeof(float), data.data(), GL_STATIC_DRAW);
    // pos (3), normal (3), uv (2) => stride = 8 floats
    GLsizei stride = strideFloats * sizeof(float);
    // positions
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, stride, (void*)(0));
    glEnableVertexAttribArray(0);
    if (strideFloats >= 6) {
        glVertexAttribPointer(1, 3, GL_FLOAT, GL_FALSE, stride, (void*)(3 * sizeof(float)));
        glEnableVertexAttribArray(1);
    }
    if (strideFloats >= 8) {
        glVertexAttribPointer(2, 2, GL_FLOAT, GL_FALSE, stride, (void*)(6 * sizeof(float)));
        glEnableVertexAttribArray(2);
    }
    glBindVertexArray(0);
    m.vertexCount = (GLsizei)(data.size() / strideFloats);
    return m;
}

Mesh createCubeMesh()
{
    // 36 vertices, each: pos(3), normal(3), uv(2) -> 8 floats
    static const float vertices[] = {
        // (copied from your main.cpp cube data — positions, normals, uvs)
        // ... (same 36 * 8 floats as in main.cpp) ...
    };
    std::vector<float> data(vertices, vertices + sizeof(vertices)/sizeof(float));
    return makeMesh(data, 8);
}

Mesh createPlaneMesh(float size)
{
    float s = size * 0.5f;
    float vertices[] = {
        // pos          normal        uv
        -s, 0.0f, -s, 0,1,0, 0.0f, 0.0f,
        s, 0.0f, -s, 0,1,0, 1.0f, 0.0f,
        s, 0.0f,  s, 0,1,0, 1.0f, 1.0f,
        s, 0.0f,  s, 0,1,0, 1.0f, 1.0f,
        -s, 0.0f,  s, 0,1,0, 0.0f, 1.0f,
        -s, 0.0f, -s, 0,1,0, 0.0f, 0.0f
    };
    std::vector<float> data(vertices, vertices + 6*8);
    return makeMesh(data, 8);
}

Mesh createCylinderMesh(int segments, float radius, float height)
{
    std::vector<float> data;
    float halfH = height * 0.5f;
    for (int i = 0; i < segments; ++i) {
        float a0 = (float)i / segments * 2.0f * M_PI;
        float a1 = (float)(i+1) / segments * 2.0f * M_PI;
        float x0 = cosf(a0) * radius, z0 = sinf(a0) * radius;
        float x1 = cosf(a1) * radius, z1 = sinf(a1) * radius;
        // side quad -> two triangles, build per-vertex pos/normal/uv
        // tri 1
        data.insert(data.end(), { x0, -halfH, z0, x0, 0.0f, z0, (float)i/segments, 0.0f });
        data.insert(data.end(), { x0,  halfH, z0, x0, 0.0f, z0, (float)i/segments, 1.0f });
        data.insert(data.end(), { x1,  halfH, z1, x1, 0.0f, z1, (float)(i+1)/segments, 1.0f });
        // tri 2
        data.insert(data.end(), { x0, -halfH, z0, x0, 0.0f, z0, (float)i/segments, 0.0f });
        data.insert(data.end(), { x1,  halfH, z1, x1, 0.0f, z1, (float)(i+1)/segments, 1.0f });
        data.insert(data.end(), { x1, -halfH, z1, x1, 0.0f, z1, (float)(i+1)/segments, 0.0f });
    }
    return makeMesh(data, 8);
}

Mesh createTriPrismMesh(float base, float heightTri, float depth)
{
    std::vector<float> data;
    // Build triangular prism centered on origin, depth along Z
    float halfD = depth * 0.5f;
    // triangle at x positions (-b/2, 0, +b/2) at y = 0..heightTri
    glm::vec3 p0(-base*0.5f, 0.0f, -halfD);
    glm::vec3 p1(base*0.5f, 0.0f, -halfD);
    glm::vec3 p2(0.0f, heightTri, -halfD);
    glm::vec3 q0 = p0 + glm::vec3(0,0, depth);
    glm::vec3 q1 = p1 + glm::vec3(0,0, depth);
    glm::vec3 q2 = p2 + glm::vec3(0,0, depth);
    // front triangle (p0,p1,p2) and back triangle (q2,q1,q0)
    auto pushV = [&](glm::vec3 pos, glm::vec3 n, float u, float v){
        data.push_back(pos.x); data.push_back(pos.y); data.push_back(pos.z);
        data.push_back(n.x); data.push_back(n.y); data.push_back(n.z);
        data.push_back(u); data.push_back(v);
    };
    // front
    glm::vec3 nFront(0,0,-1);
    pushV(p0,nFront,0,0); pushV(p1,nFront,1,0); pushV(p2,nFront,0.5f,1);
    // back
    glm::vec3 nBack(0,0,1);
    pushV(q2,nBack,0.5f,1); pushV(q1,nBack,1,0); pushV(q0,nBack,0,0);
    // build 3 rectangular faces between front and back (p0-q0, p1-q1, p2-q2)
    // face 0: p0->p1 with q1->q0
    glm::vec3 n0 = glm::normalize(glm::cross(p1 - p0, q0 - p0));
    pushV(p0,n0,0,0); pushV(p1,n0,1,0); pushV(q1,n0,1,1);
    pushV(p0,n0,0,0); pushV(q1,n0,1,1); pushV(q0,n0,0,1);
    // face 1: p1->p2
    glm::vec3 n1 = glm::normalize(glm::cross(p2 - p1, q1 - p1));
    pushV(p1,n1,0,0); pushV(p2,n1,1,0); pushV(q2,n1,1,1);
    pushV(p1,n1,0,0); pushV(q2,n1,1,1); pushV(q1,n1,0,1);
    // face 2: p2->p0
    glm::vec3 n2 = glm::normalize(glm::cross(p0 - p2, q2 - p2));
    pushV(p2,n2,0,0); pushV(p0,n2,1,0); pushV(q0,n2,1,1);
    pushV(p2,n2,0,0); pushV(q0,n2,1,1); pushV(q2,n2,0,1);
    return makeMesh(data, 8);
}
