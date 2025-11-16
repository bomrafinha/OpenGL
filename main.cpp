#include <GL/glew.h>
#include <GLFW/glfw3.h>
#include <glm/glm.hpp>
#include <glm/gtc/matrix_transform.hpp>
#include <glm/gtc/type_ptr.hpp>
#include <iostream>
#include <sstream>
#include "opengl_utils.cpp"

float LARGURA = 1366.0;
float ALTURA = 768.0;

bool lbutton_down = false;
bool firstMouse = true;
float lastX = LARGURA / 2.0f;
float lastY = ALTURA / 2.0f;

std::string SHADER = "shaders/Casa.glsl";
//std::string SHADER = "shaders/RayMarching.glsl";
std::string TITULO = SHADER;

unsigned int u_time;
unsigned int u_resolution;
unsigned int u_mouse;
unsigned int u_cameraPos;
unsigned int u_cameraDir;

// Camera
glm::vec3 cameraPos = glm::vec3(0.0f, 0.0f, 3.0f);
glm::vec3 cameraFront = glm::vec3(0.0f, 0.0f, -1.0f);
glm::vec3 cameraUp = glm::vec3(0.0f, 1.0f, 0.0f);
float yaw = -90.0f;
float pitch = 0.0f;
float cameraSpeed = 2.5f;
float mouseSensitivity = 0.1f;
float deltaTime = 0.0f;
float lastFrame = 0.0f;

static void key_callback(GLFWwindow* window, int key, int scancode, int action, int mods)
{
    if (key == GLFW_KEY_ESCAPE && action == GLFW_PRESS) {
        glfwSetWindowShouldClose(window, GLFW_TRUE);
        std::cout << "Pressionado ESC : Saindo da aplicação!" << std::endl;
    }
}

void processInput(GLFWwindow *window)
{
    float speed = cameraSpeed * deltaTime;

    if (glfwGetKey(window, GLFW_KEY_W) == GLFW_PRESS)
        cameraPos += speed * cameraFront;
    if (glfwGetKey(window, GLFW_KEY_S) == GLFW_PRESS)
        cameraPos -= speed * cameraFront;
    if (glfwGetKey(window, GLFW_KEY_A) == GLFW_PRESS)
        cameraPos -= glm::normalize(glm::cross(cameraFront, cameraUp)) * speed;
    if (glfwGetKey(window, GLFW_KEY_D) == GLFW_PRESS)
        cameraPos += glm::normalize(glm::cross(cameraFront, cameraUp)) * speed;
}

void showMousePosition(GLFWwindow * window, double x, double y)
{
    std::stringstream ss;
    ss << TITULO << " X: " << x << " Y: " << y;
    glfwSetWindowTitle(window, ss.str().c_str());
}

static void cursor_position_callback(GLFWwindow* window, double xpos, double ypos)
{
    showMousePosition(window,xpos,ypos);

    if (glfwGetMouseButton(window, GLFW_MOUSE_BUTTON_RIGHT) == GLFW_PRESS)
    {
        if (firstMouse)
        {
            lastX = xpos;
            lastY = ypos;
            firstMouse = false;
        }

        float xoffset = xpos - lastX;
        float yoffset = lastY - ypos;
        lastX = xpos;
        lastY = ypos;

        xoffset *= mouseSensitivity;
        yoffset *= mouseSensitivity;

        yaw += xoffset;
        pitch += yoffset;

        if (pitch > 89.0f) pitch = 89.0f;
        if (pitch < -89.0f) pitch = -89.0f;

        glm::vec3 direction;
        direction.x = cos(glm::radians(yaw)) * cos(glm::radians(pitch));
        direction.y = sin(glm::radians(pitch));
        direction.z = sin(glm::radians(yaw)) * cos(glm::radians(pitch));
        cameraFront = glm::normalize(direction);
    }

    float MOUSE_X = (float) xpos;
    float MOUSE_Y = ALTURA - (float) ypos;
    if(lbutton_down) {
        glUniform4f(u_mouse, MOUSE_X, MOUSE_Y, MOUSE_X, MOUSE_Y);
    }
}

void mouse_button_callback(GLFWwindow* window, int button, int action, int mods)
{
    if (button == GLFW_MOUSE_BUTTON_LEFT) {
        if(action == GLFW_PRESS) {
            lbutton_down = true;
        } else if (action == GLFW_RELEASE) {
            lbutton_down = false;
        }
    }
    if (button == GLFW_MOUSE_BUTTON_RIGHT) {
        if (action == GLFW_RELEASE) {
            firstMouse = true;
        }
    }
}

void window_size_callback(GLFWwindow* window, int width, int height)
{
    LARGURA = width;
    ALTURA = height;
    glUniform3f(u_resolution, LARGURA, ALTURA, 0);
}

void framebuffer_size_callback(GLFWwindow* window, int width, int height)
{
    glViewport(0, 0, width, height);
}

int main(void)
{
    GLFWwindow* window;

    if (!glfwInit())
        return -1;

    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4);
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 0);
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);

    window = glfwCreateWindow(LARGURA, ALTURA, TITULO.c_str(), NULL, NULL);
    if (!window)
    {
        glfwTerminate();
        return -1;
    }

    glfwSetKeyCallback(window, key_callback);
    glfwSetCursorPosCallback(window, cursor_position_callback);
    glfwSetMouseButtonCallback(window, mouse_button_callback);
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
    glCall( glGenVertexArrays(1, &vao) );
    glCall( glBindVertexArray(vao) );

    unsigned int buffer;
    glGenBuffers(1, &buffer);
    glBindBuffer(GL_ARRAY_BUFFER, buffer);
    glBufferData(GL_ARRAY_BUFFER, 4 * 2 * sizeof(float), positions, GL_STATIC_DRAW);

    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2 * sizeof(float), 0);
    glEnableVertexAttribArray(0);

    unsigned int ibo;
    glGenBuffers(1, &ibo);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ibo);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, 6 * sizeof(unsigned int), indices, GL_STATIC_DRAW);

    std::string vertexShader = parseShader("shaders/vertex.glsl");
    std::string fragmentShader = parseShader(SHADER.c_str());

    unsigned int shader = createShaders(vertexShader, fragmentShader);

    glCall( glUseProgram(0) );
    glCall( glBindBuffer(GL_ARRAY_BUFFER, 0) );
    glCall( glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0) );
    glCall( glBindVertexArray(0) );

    glCall(glUseProgram(shader));

    glUniform4f(u_mouse, 0.0f, 0.0f, 0.0f, 0.0f);

    u_time = glGetUniformLocation(shader, "iTime");
    u_resolution = glGetUniformLocation(shader, "iResolution");
    u_mouse = glGetUniformLocation(shader, "iMouse");
    u_cameraPos = glGetUniformLocation(shader, "iCameraPos");
    u_cameraDir = glGetUniformLocation(shader, "iCameraDir");

    glCall( glBindVertexArray(vao) );
    glCall( glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ibo) );

    glCall( glEnable(GL_BLEND) );
    glCall( glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA) );

    while (!glfwWindowShouldClose(window))
    {
        float currentFrame = glfwGetTime();
        deltaTime = currentFrame - lastFrame;
        lastFrame = currentFrame;

        processInput(window);

        glCall(glClear(GL_COLOR_BUFFER_BIT));
        glCall(glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_INT, nullptr));

        glUniform3f(u_resolution, LARGURA, ALTURA, 0);
        glUniform1f(u_time, currentFrame);
        glUniform3f(u_cameraPos, cameraPos.x, cameraPos.y, cameraPos.z);
        glUniform3f(u_cameraDir, cameraFront.x, cameraFront.y, cameraFront.z);

        glfwSwapBuffers(window);
        glfwPollEvents();
    }

    glCall( glDeleteBuffers(1, &buffer) );
    glCall( glDeleteVertexArrays(1, &vao) );
    glCall( glDeleteProgram(shader) );
    glfwTerminate();
    return 0;
}
