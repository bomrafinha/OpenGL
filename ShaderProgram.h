#pragma once
#include <string>
#include <vector>
#include <glm/glm.hpp>
#include <GL/glew.h>

class ShaderProgram {
public:
    // construtor: vertexPath, lista de fragment module paths, fragment main path
    ShaderProgram(const std::string& vertexPath,
                  const std::vector<std::string>& fragModulePaths,
                  const std::string& fragMainPath);
    ~ShaderProgram();

    // usar o program
    void use() const;
    GLuint getID() const { return programID; }

    // utilitários para uniforms (mínimos que precisas agora)
    void setFloat(const std::string& name, float v) const;
    void setVec3(const std::string& name, const glm::vec3& v) const;
    void setMat4(const std::string& name, const glm::mat4& m) const;
    // set array of mat4 (útil para passar transforms de instâncias)
    void setMat4Array(const std::string& name, const std::vector<glm::mat4>& mats) const;
    // set sampler unit
    void setInt(const std::string& name, int value) const;

    // helper: compile status/logs (pode ser lido pelo construtor que já imprime)
    static std::string readFileToString(const std::string& path);

private:
    GLuint programID = 0;

    bool compileShaderFromFiles(const std::string& vertexPath,
                                const std::vector<std::string>& fragModulePaths,
                                const std::string& fragMainPath);
    static void printShaderLog(GLuint shader);
    static void printProgramLog(GLuint program);
};
