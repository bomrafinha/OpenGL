#pragma once
#include <GL/glew.h>
#include <vector>

struct Mesh {
    GLuint VAO;
    GLuint VBO;
    GLsizei vertexCount;
};

// create basic primitives
Mesh createCubeMesh();
Mesh createPlaneMesh(float size = 1.0f);
Mesh createCylinderMesh(int segments = 20, float radius = 0.5f, float height = 1.0f);
Mesh createTriPrismMesh(float base = 1.0f, float height = 1.0f, float depth = 1.0f);
