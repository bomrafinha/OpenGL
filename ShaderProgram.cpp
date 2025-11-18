#include "ShaderProgram.h"
#include <fstream>
#include <sstream>
#include <iostream>
#include <algorithm>

// Helper: read file
std::string ShaderProgram::readFileToString(const std::string& path) {
    std::ifstream in(path, std::ios::binary);
    if (!in.is_open()) {
        std::cerr << "ShaderProgram: failed to open file: " << path << std::endl;
        return std::string();
    }
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

// Helper: remove any "#version" lines from a shader source and strip BOM at start.
// Keeps other lines intact.
static std::string removeVersionDirectivesAndBOM(const std::string& src) {
    std::istringstream iss(src);
    std::string line;
    std::string out;
    bool firstLine = true;
    while (std::getline(iss, line)) {
        if (firstLine) {
            firstLine = false;
            // strip UTF-8 BOM if present
            if (line.size() >= 3 &&
                (unsigned char)line[0] == 0xEF &&
                (unsigned char)line[1] == 0xBB &&
                (unsigned char)line[2] == 0xBF) {
                line = line.substr(3);
            }
        }
        // trim leading whitespace for check
        size_t p = line.find_first_not_of(" \t\r");
        std::string trimmed = (p == std::string::npos) ? std::string() : line.substr(p);
        if (!trimmed.empty()) {
            // if the trimmed line starts with "#version", skip it entirely
            if (trimmed.rfind("#version", 0) == 0) {
                continue;
            }
        }
        out += line + "\n";
    }
    return out;
}

ShaderProgram::ShaderProgram(const std::string& vertexPath,
                             const std::vector<std::string>& fragModulePaths,
                             const std::string& fragMainPath)
{
    if (!compileShaderFromFiles(vertexPath, fragModulePaths, fragMainPath)) {
        std::cerr << "ShaderProgram: failed to compile/link program\n";
        programID = 0;
    }
}

ShaderProgram::~ShaderProgram() {
    if (programID != 0) {
        glDeleteProgram(programID);
        programID = 0;
    }
}

void ShaderProgram::use() const {
    if (programID != 0) glUseProgram(programID);
}

void ShaderProgram::setFloat(const std::string& name, float v) const {
    GLint loc = glGetUniformLocation(programID, name.c_str());
    if (loc >= 0) glUniform1f(loc, v);
}
void ShaderProgram::setVec3(const std::string& name, const glm::vec3& v) const {
    GLint loc = glGetUniformLocation(programID, name.c_str());
    if (loc >= 0) glUniform3f(loc, v.x, v.y, v.z);
}
void ShaderProgram::setMat4(const std::string& name, const glm::mat4& m) const {
    GLint loc = glGetUniformLocation(programID, name.c_str());
    if (loc >= 0) glUniformMatrix4fv(loc, 1, GL_FALSE, &m[0][0]);
}
void ShaderProgram::setMat4Array(const std::string& name, const std::vector<glm::mat4>& mats) const {
    GLint loc = glGetUniformLocation(programID, name.c_str());
    if (loc >= 0 && !mats.empty()) {
        glUniformMatrix4fv(loc, (GLsizei)mats.size(), GL_FALSE, &mats[0][0][0]);
    }
}
void ShaderProgram::setInt(const std::string& name, int value) const {
    GLint loc = glGetUniformLocation(programID, name.c_str());
    if (loc >= 0) glUniform1i(loc, value);
}

void ShaderProgram::printShaderLog(GLuint shader) {
    GLint len = 0;
    glGetShaderiv(shader, GL_INFO_LOG_LENGTH, &len);
    if (len > 1) {
        std::string log; log.resize(len);
        glGetShaderInfoLog(shader, len, nullptr, &log[0]);
        std::cerr << "Shader log:\n" << log << std::endl;
    }
}
void ShaderProgram::printProgramLog(GLuint program) {
    GLint len = 0;
    glGetProgramiv(program, GL_INFO_LOG_LENGTH, &len);
    if (len > 1) {
        std::string log; log.resize(len);
        glGetProgramInfoLog(program, len, nullptr, &log[0]);
        std::cerr << "Program log:\n" << log << std::endl;
    }
}

bool ShaderProgram::compileShaderFromFiles(const std::string& vertexPath,
                                           const std::vector<std::string>& fragModulePaths,
                                           const std::string& fragMainPath)
{
    // read vertex
    std::string vertSrc = readFileToString(vertexPath);
    if (vertSrc.empty()) {
        std::cerr << "ShaderProgram: empty vertex shader: " << vertexPath << std::endl;
        return false;
    }

    // make sure vertex shader has #version on first line (we won't remove it here).
    // (If the vertex file had BOM or leading whitespace, driver may error; ensure your vertex.glsl begins with #version)
    // compile vertex shader
    GLuint vs = glCreateShader(GL_VERTEX_SHADER);
    const char* vptr = vertSrc.c_str();
    glShaderSource(vs, 1, &vptr, nullptr);
    glCompileShader(vs);
    GLint compiled = 0; glGetShaderiv(vs, GL_COMPILE_STATUS, &compiled);
    if (!compiled) {
        std::cerr << "Vertex shader compile error (" << vertexPath << "):\n";
        printShaderLog(vs);
        glDeleteShader(vs);
        return false;
    }

    // build fragment sources as multiple strings: version header + modules (stripped) + main (stripped)
    std::vector<std::string> fragSources;
    // MUST be the very first string and must start with #version as first characters (no BOM/whitespace)
    fragSources.push_back(std::string("#version 400 core\n"));

    for (const auto &modPath : fragModulePaths) {
        std::string s = readFileToString(modPath);
        if (s.empty()) {
            std::cerr << "ShaderProgram: warning, empty frag module: " << modPath << std::endl;
            continue;
        }
        // remove any #version lines and BOM from module
        s = removeVersionDirectivesAndBOM(s);
        fragSources.push_back(std::string("// module: ") + modPath + "\n");
        fragSources.push_back(s + "\n");
    }

    std::string mainFrag = readFileToString(fragMainPath);
    if (mainFrag.empty()) {
        std::cerr << "ShaderProgram: empty frag main: " << fragMainPath << std::endl;
        glDeleteShader(vs);
        return false;
    }
    mainFrag = removeVersionDirectivesAndBOM(mainFrag);
    fragSources.push_back(std::string("// main: ") + fragMainPath + "\n");
    fragSources.push_back(mainFrag + "\n");

    // compile fragment shader from multiple strings
    GLuint fs = glCreateShader(GL_FRAGMENT_SHADER);
    std::vector<const char*> fragCStrs;
    fragCStrs.reserve(fragSources.size());
    for (const auto &s : fragSources) fragCStrs.push_back(s.c_str());
    glShaderSource(fs, (GLsizei)fragCStrs.size(), fragCStrs.data(), nullptr);
    glCompileShader(fs);
    glGetShaderiv(fs, GL_COMPILE_STATUS, &compiled);
    if (!compiled) {
        std::cerr << "Fragment shader compile error (modules + " << fragMainPath << "):\n";
        printShaderLog(fs);
        glDeleteShader(fs);
        glDeleteShader(vs);
        return false;
    }

    // link program
    GLuint prog = glCreateProgram();
    glAttachShader(prog, vs);
    glAttachShader(prog, fs);
    glLinkProgram(prog);
    GLint linked = 0; glGetProgramiv(prog, GL_LINK_STATUS, &linked);
    if (!linked) {
        std::cerr << "Shader program link error:\n";
        printProgramLog(prog);
        glDeleteProgram(prog);
        glDeleteShader(vs);
        glDeleteShader(fs);
        return false;
    }

    // cleanup shaders (they are linked)
    glDetachShader(prog, vs);
    glDetachShader(prog, fs);
    glDeleteShader(vs);
    glDeleteShader(fs);

    // store program id
    programID = prog;
    return true;
}
