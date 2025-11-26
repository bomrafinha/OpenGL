#pragma once
#include <string>
#include <vector>
#include <glm/glm.hpp>
#include <GL/glew.h>

class ShaderProgram {
public:
     
    ShaderProgram(const std::string& vertexPath,
                  const std::vector<std::string>& fragModulePaths,
                  const std::string& fragMainPath);
    ~ShaderProgram();

     
    void use() const;
    GLuint getID() const { return programID; }

     
    void setFloat(const std::string& name, float v) const;
    void setVec3(const std::string& name, const glm::vec3& v) const;
    void setMat4(const std::string& name, const glm::mat4& m) const;
     
    void setMat4Array(const std::string& name, const std::vector<glm::mat4>& mats) const;
     
    void setInt(const std::string& name, int value) const;

     
    static std::string readFileToString(const std::string& path);

private:
    GLuint programID = 0;

    bool compileShaderFromFiles(const std::string& vertexPath,
                                const std::vector<std::string>& fragModulePaths,
                                const std::string& fragMainPath);
    static void printShaderLog(GLuint shader);
    static void printProgramLog(GLuint program);
};
