#include <GL/glew.h>
#include <GLFW/glfw3.h>
#include <glm/glm.hpp>
#include <glm/gtc/matrix_transform.hpp>
#include <glm/gtc/type_ptr.hpp>
#include <iostream>
#include <sstream>
#include "opengl_utils.cpp"
#include "ShaderProgram.h"
#include <unordered_map>
#include <memory>
#include <string>
#include "Texture.h"

//float LARGURA = 1366.0f;
//float ALTURA  = 768.0f;
float LARGURA = 1024.0f;
float ALTURA  = 768.0f;

bool lbutton_down = false;
bool firstMouse = true;
float lastX = LARGURA / 2.0f;
float lastY = ALTURA  / 2.0f;

std::string SHADER_MAIN = "shaders/scene_main.glsl";
std::vector<std::string> modules = {
    "shaders/common.glsl",
    "shaders/house_module.glsl",
    "shaders/objects_common.glsl",
    "shaders/fridge_module.glsl",
    "shaders/stove_module.glsl",
    "shaders/sink_module.glsl",
    "shaders/cabinet_module.glsl",
    "shaders/vanity_module.glsl",
    "shaders/bed_module.glsl",
    "shaders/wardrobe_module.glsl",
    "shaders/gas_module.glsl",
    "shaders/stool_module.glsl",
    "shaders/box_module.glsl",
    "shaders/house_texture.glsl"
};

std::string TITULO = "Trabalho 02";

static std::unordered_map<std::string, std::unique_ptr<Texture>> g_textures;

// Uniform locations (global so callbacks can access)
int u_time_loc = -1;
int u_resolution_loc = -1;
int u_mouse_loc = -1;
int u_cameraPos_loc = -1;
int u_cameraDir_loc = -1;

// Shader program id (global for callbacks)
unsigned int shaderProgram = 0;

// Camera (default placed back to see the house)
glm::vec3 cameraPos   = glm::vec3(0.0f, 2.5f, 12.0f);
glm::vec3 cameraFront = glm::vec3(0.0f, 0.0f, -1.0f);
glm::vec3 cameraUp    = glm::vec3(0.0f, 1.0f, 0.0f);
float yaw   = -90.0f;
float pitch = 0.0f;
float cameraSpeed = 4.5f; // base speed
float mouseSensitivity = 0.1f;
float deltaTime = 0.0f;
float lastFrame = 0.0f;

// Orbit-mode state
bool orbitMode = true;                 // false = free-fly, true = orbit around orbitTarget
glm::vec3 orbitTarget = glm::vec3(0.0f, 1.0f, 0.0f); // the point we orbit around
float orbitRadius = glm::length(cameraPos - orbitTarget);
bool oPressedLastFrame = false;         // debounce for 'O' key

static void key_callback(GLFWwindow* window, int key, int scancode, int action, int mods)
{
    if (key == GLFW_KEY_ESCAPE && action == GLFW_PRESS) {
        glfwSetWindowShouldClose(window, GLFW_TRUE);
        std::cout << "Pressionado ESC : Saindo da aplicação!" << std::endl;
    }

    // Toggle orbit mode on key press 'O'
    if (key == GLFW_KEY_O && action == GLFW_PRESS) {
        orbitMode = !orbitMode;
        // recompute radius so orbit continues smoothly
        orbitRadius = glm::length(cameraPos - orbitTarget);
        std::cout << "[Camera] Orbit mode " << (orbitMode ? "ON" : "OFF") << " (radius=" << orbitRadius << ")\n";
    }
}

void updateMouseUniform(double xpos, double ypos)
{
    if (u_mouse_loc < 0 || shaderProgram == 0) return;
    float MOUSE_X = (float) xpos;
    float MOUSE_Y = ALTURA - (float) ypos;
    glUseProgram(shaderProgram);
    if (lbutton_down) {
        glUniform4f(u_mouse_loc, MOUSE_X, MOUSE_Y, MOUSE_X, MOUSE_Y);
    } else {
        glUniform4f(u_mouse_loc, MOUSE_X, MOUSE_Y, 0.0f, 0.0f);
    }
}

void processInput(GLFWwindow *window)
{
    float speed = cameraSpeed * deltaTime;
    if (glfwGetKey(window, GLFW_KEY_LEFT_SHIFT) == GLFW_PRESS) speed *= 4.0f;

    // Movement behavior depends on orbitMode
    if (!orbitMode) {
        // free-fly movement (relative to cameraFront / cameraRight)
        if (glfwGetKey(window, GLFW_KEY_W) == GLFW_PRESS)
            cameraPos += speed * cameraFront;
        if (glfwGetKey(window, GLFW_KEY_S) == GLFW_PRESS)
            cameraPos -= speed * cameraFront;
        if (glfwGetKey(window, GLFW_KEY_A) == GLFW_PRESS)
            cameraPos -= glm::normalize(glm::cross(cameraFront, cameraUp)) * speed;
        if (glfwGetKey(window, GLFW_KEY_D) == GLFW_PRESS)
            cameraPos += glm::normalize(glm::cross(cameraFront, cameraUp)) * speed;

        // vertical movement
        if (glfwGetKey(window, GLFW_KEY_Q) == GLFW_PRESS)
            cameraPos += cameraUp * speed;
        if (glfwGetKey(window, GLFW_KEY_E) == GLFW_PRESS)
            cameraPos -= cameraUp * speed;
    } else {
        // orbit mode: WASD pans the orbitTarget in camera-local XZ plane (so you move the center)
        glm::vec3 right = glm::normalize(glm::cross(cameraFront, cameraUp));
        glm::vec3 forwardXZ = glm::normalize(glm::vec3(cameraFront.x, 0.0f, cameraFront.z));
        if (glfwGetKey(window, GLFW_KEY_W) == GLFW_PRESS)
            orbitTarget += forwardXZ * speed;
        if (glfwGetKey(window, GLFW_KEY_S) == GLFW_PRESS)
            orbitTarget -= forwardXZ * speed;
        if (glfwGetKey(window, GLFW_KEY_A) == GLFW_PRESS)
            orbitTarget -= right * speed;
        if (glfwGetKey(window, GLFW_KEY_D) == GLFW_PRESS)
            orbitTarget += right * speed;
        // raise/lower target
        if (glfwGetKey(window, GLFW_KEY_Q) == GLFW_PRESS)
            orbitTarget += cameraUp * speed;
        if (glfwGetKey(window, GLFW_KEY_E) == GLFW_PRESS)
            orbitTarget -= cameraUp * speed;
    }

    // fallback keyboard rotation (arrows) — updates yaw/pitch and cameraFront
    float rotSpeed = 60.0f * deltaTime; // degrees / sec
    if (glfwGetKey(window, GLFW_KEY_LEFT) == GLFW_PRESS)  yaw -= rotSpeed;
    if (glfwGetKey(window, GLFW_KEY_RIGHT) == GLFW_PRESS) yaw += rotSpeed;
    if (glfwGetKey(window, GLFW_KEY_UP) == GLFW_PRESS)    pitch += rotSpeed;
    if (glfwGetKey(window, GLFW_KEY_DOWN) == GLFW_PRESS)  pitch -= rotSpeed;

    // clamp pitch and update direction
    if (pitch > 89.0f) pitch = 89.0f;
    if (pitch < -89.0f) pitch = -89.0f;
    glm::vec3 direction;
    direction.x = cos(glm::radians(yaw)) * cos(glm::radians(pitch));
    direction.y = sin(glm::radians(pitch));
    direction.z = sin(glm::radians(yaw)) * cos(glm::radians(pitch));
    cameraFront = glm::normalize(direction);

    // If orbit mode, update cameraPos to keep orbitRadius around orbitTarget
    if (orbitMode) {
        cameraPos = orbitTarget - cameraFront * orbitRadius;
    }
}

static void cursor_position_callback(GLFWwindow* window, double xpos, double ypos)
{
    // small UX: show pos in title
    std::stringstream ss;
    ss << TITULO << " X: " << xpos << " Y: " << ypos;
    glfwSetWindowTitle(window, ss.str().c_str());

    bool rotating = (glfwGetMouseButton(window, GLFW_MOUSE_BUTTON_RIGHT) == GLFW_PRESS);

    if (rotating)
    {
        if (firstMouse)
        {
            lastX = (float)xpos;
            lastY = (float)ypos;
            firstMouse = false;
        }

        float xoffset = (float)xpos - lastX;
        float yoffset = lastY - (float)ypos;
        lastX = (float)xpos;
        lastY = (float)ypos;

        xoffset *= mouseSensitivity;
        yoffset *= mouseSensitivity;

        yaw   += xoffset;
        pitch += yoffset;

        if (pitch > 89.0f)  pitch = 89.0f;
        if (pitch < -89.0f) pitch = -89.0f;

        glm::vec3 direction;
        direction.x = cos(glm::radians(yaw)) * cos(glm::radians(pitch));
        direction.y = sin(glm::radians(pitch));
        direction.z = sin(glm::radians(yaw)) * cos(glm::radians(pitch));
        cameraFront = glm::normalize(direction);

        if (orbitMode) {
            // move camera around the target keeping the radius
            cameraPos = orbitTarget - cameraFront * orbitRadius;
        }
    } else {
        firstMouse = true;
    }

    // update mouse uniform for shaders that use it
    updateMouseUniform(xpos, ypos);
}

void mouse_button_callback(GLFWwindow* window, int button, int action, int mods)
{
    if (button == GLFW_MOUSE_BUTTON_LEFT) {
        if(action == GLFW_PRESS) {
            lbutton_down = true;
            firstMouse = true;
        } else if (action == GLFW_RELEASE) {
            lbutton_down = false;
            firstMouse = true;
        }
    }
    if (button == GLFW_MOUSE_BUTTON_RIGHT) {
        if (action == GLFW_PRESS) {
            firstMouse = true;
        } else if (action == GLFW_RELEASE) {
            firstMouse = true;
        }
    }
}

static void scroll_callback(GLFWwindow* window, double xoffset, double yoffset)
{
    float zoomSpeed = 2.5f;
    if (!orbitMode) {
        // free-fly zoom: move camera along front
        cameraPos += cameraFront * (float)yoffset * zoomSpeed;
    } else {
        // orbit: change radius
        orbitRadius -= (float)yoffset * (zoomSpeed);
        if (orbitRadius < 0.5f) orbitRadius = 0.5f;
        // keep camera at new radius
        cameraPos = orbitTarget - cameraFront * orbitRadius;
    }
}

void window_size_callback(GLFWwindow* window, int width, int height)
{
    LARGURA = (float)width;
    ALTURA  = (float)height;
    if (u_resolution_loc >= 0 && shaderProgram != 0) {
        glUseProgram(shaderProgram);
        glUniform3f(u_resolution_loc, LARGURA, ALTURA, 0.0f);
    }
}

void framebuffer_size_callback(GLFWwindow* window, int width, int height)
{
    glViewport(0, 0, width, height);
}

static void error_callback(int error, const char* description)
{
    fprintf(stderr, "GLFW error %d: %s\n", error, description ? description : "(null)");
}

void loadAllTextures(unsigned int program, int startUnit = 2) {
    int unit = startUnit;

    auto addTex = [&](const std::string &key, const std::string &path, const std::string &uniformName, bool flip = false) {
        std::cout << "[loadAllTextures] Loading '" << path << "' as '" << key << "'" << std::endl;
        g_textures[key] = std::make_unique<Texture>(path, flip);

        // bind imediato na unidade atual (como no seu exemplo funcional)
        g_textures[key]->bind(unit);

        int loc = glGetUniformLocation(program, uniformName.c_str());
        std::cout << "  -> bound to unit GL_TEXTURE" << unit << "  uniform '" << uniformName << "' loc=" << loc << std::endl;
        if (loc >= 0) {
            glUniform1i(loc, unit);
        } else {
            std::cout << "  !! uniform not found: " << uniformName << std::endl;
        }

        GLenum err = glGetError();
        if (err != GL_NO_ERROR) {
            std::cout << "  !! GL error after bind/uniform: 0x" << std::hex << err << std::dec << std::endl;
        }

        unit++;
    };

    addTex("stool", "resources/textures/stool.jpeg", "u_tex_stool", false);
    addTex("box",   "resources/textures/box.png",   "u_tex_box",   false);

    int loc = glGetUniformLocation(program, "u_useTex_stool");
    if (loc >= 0) glUniform1i(loc, 1);
    loc = glGetUniformLocation(program, "u_scale_stool");
    if (loc >= 0) glUniform1f(loc, 1.0f);

    loc = glGetUniformLocation(program, "u_useTex_box");
    if (loc >= 0) glUniform1i(loc, 1);
    loc = glGetUniformLocation(program, "u_scale_box");
    if (loc >= 0) glUniform1f(loc, 3.0f);

}

int main(void)
{
    GLFWwindow* window;

    if (!glfwInit())
        return -1;

    //glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4);
    //glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 0);
   // glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);

    window = glfwCreateWindow((int)LARGURA, (int)ALTURA, TITULO.c_str(), NULL, NULL);
    if (!window)
    {
        const char* desc = nullptr;
        int err = glfwGetError(&desc);
        fprintf(stderr, "glfwCreateWindow returned NULL. glfwGetError() = %d, description = '%s'\n",
                err, desc ? desc : "(null)");
        glfwTerminate();
        return EXIT_FAILURE;
    }

    glfwSetKeyCallback(window, key_callback);
    glfwSetCursorPosCallback(window, cursor_position_callback);
    glfwSetMouseButtonCallback(window, mouse_button_callback);
    glfwSetScrollCallback(window, scroll_callback);
    glfwSetInputMode(window, GLFW_STICKY_MOUSE_BUTTONS, GLFW_TRUE);
    glfwSetWindowSizeCallback(window, window_size_callback);
    glfwSetFramebufferSizeCallback(window, framebuffer_size_callback);

    glfwMakeContextCurrent(window);
    glfwSwapInterval(1);

    if(glewInit()!=GLEW_OK) {
        std::cout << "Ocorreu um erro iniciando GLEW!" << std::endl;
    } else {
        std::cout << "GLEW OK!" << std::endl;
        std::cout << glGetString(GL_VERSION) << std::endl;
    }

    float positions[] = {
        -1.0f, -1.0f,
         1.0f, -1.0f,
         1.0f,  1.0f,
        -1.0f,  1.0f
    };

    unsigned int indices[] = {
      0, 1, 2,
      2, 3, 0
    };

    unsigned int vao;
    glGenVertexArrays(1, &vao);
    glBindVertexArray(vao);

    unsigned int buffer;
    glGenBuffers(1, &buffer);
    glBindBuffer(GL_ARRAY_BUFFER, buffer);
    glBufferData(GL_ARRAY_BUFFER, 4 * 2 * sizeof(float), positions, GL_STATIC_DRAW);

    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2 * sizeof(float), (void*)0);
    glEnableVertexAttribArray(0);

    unsigned int ibo;
    glGenBuffers(1, &ibo);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ibo);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, 6 * sizeof(unsigned int), indices, GL_STATIC_DRAW);

    ShaderProgram* prog = new ShaderProgram("shaders/vertex.glsl", modules, SHADER_MAIN);
    if (prog->getID() == 0) {
        std::cerr << "Failed to create shader program" << std::endl;
        return -1;
    }
    shaderProgram = prog->getID();
    glUseProgram(shaderProgram);

    loadAllTextures(shaderProgram, 2);

    // get uniform locations (if missing, locations will be -1; harmless)
    u_time_loc = glGetUniformLocation(shaderProgram, "iTime");
    u_resolution_loc = glGetUniformLocation(shaderProgram, "iResolution");
    u_mouse_loc = glGetUniformLocation(shaderProgram, "iMouse");
    u_cameraPos_loc = glGetUniformLocation(shaderProgram, "iCameraPos");
    u_cameraDir_loc = glGetUniformLocation(shaderProgram, "iCameraDir");

    // set sensible initial uniform values (if the shader doesn't declare them, calls are ignored)
    if (u_mouse_loc >= 0)    glUniform4f(u_mouse_loc, 0.0f, 0.0f, 0.0f, 0.0f);
    if (u_resolution_loc >= 0) glUniform3f(u_resolution_loc, LARGURA, ALTURA, 0.0f);
    if (u_time_loc >= 0)     glUniform1f(u_time_loc, 0.0f);
    if (u_cameraPos_loc >= 0) glUniform3f(u_cameraPos_loc, cameraPos.x, cameraPos.y, cameraPos.z);
    if (u_cameraDir_loc >= 0) glUniform3f(u_cameraDir_loc, cameraFront.x, cameraFront.y, cameraFront.z);

    // enable blending (as before)
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);

    // bind VAO/IBO for drawing
    glBindVertexArray(vao);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ibo);

    // main loop
    while (!glfwWindowShouldClose(window))
    {
        float currentFrame = (float)glfwGetTime();
        deltaTime = currentFrame - lastFrame;
        lastFrame = currentFrame;

        processInput(window);

        // update uniforms BEFORE drawing
        glUseProgram(shaderProgram);
        if (u_resolution_loc >= 0) glUniform3f(u_resolution_loc, LARGURA, ALTURA, 0.0f);
        if (u_time_loc >= 0)       glUniform1f(u_time_loc, currentFrame);
        if (u_cameraPos_loc >= 0)  glUniform3f(u_cameraPos_loc, cameraPos.x, cameraPos.y, cameraPos.z);
        if (u_cameraDir_loc >= 0)  glUniform3f(u_cameraDir_loc, cameraFront.x, cameraFront.y, cameraFront.z);
        // mouse uniform updated from cursor callback as well; ensure at least default is set
        if (u_mouse_loc >= 0 && !lbutton_down) {
            glUniform4f(u_mouse_loc, 0.0f, 0.0f, 0.0f, 0.0f);
        }

        glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

        // draw fullscreen quad
        glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_INT, nullptr);

        glfwSwapBuffers(window);
        glfwPollEvents();
    }

    // cleanup
    glDeleteBuffers(1, &buffer);
    glDeleteVertexArrays(1, &vao);
    glDeleteProgram(shaderProgram);
    glfwTerminate();
    return 0;
}
