#include <GL/glew.h>
#include <GLFW/glfw3.h>
#include <iostream>
#include <sstream>
#include "src/opengl_utils.cpp"
#include "vendor/stb_image.h"

// Dimensões da janela
float LARGURA = 1366.0;
float ALTURA = 768.0;

// Flag para controlar se o botão esquerdo do mouse está pressionado
bool lbutton_down = false;

// Caminho do shader e título da janela
std::string SHADER = "shaders/BuckleUp.glsl";
std::string TITULO = SHADER;

// Localizações dos uniforms do shader (variáveis passadas para o shader)
unsigned int u_time;       // Tempo decorrido desde o início
unsigned int u_resolution; // Resolução da janela
unsigned int u_mouse;      // Posição do mouse
unsigned int u_channel0;   // Textura do canal 0

// Carrega uma textura de arquivo e a vincula a um slot específico
static unsigned int loadTexture(const std::string& path, unsigned int slot)
{
    unsigned char* m_LocalBuffer = nullptr;
    int m_Width = 0, m_Height = 0, m_BPP = 0;

    // Inverte a imagem verticalmente ao carregar (convenção OpenGL)
    stbi_set_flip_vertically_on_load(1);
    // Carrega a imagem com 4 canais (RGBA)
    m_LocalBuffer = stbi_load(path.c_str(), &m_Width, &m_Height, &m_BPP, 4);
    if (!m_LocalBuffer) {
        std::cerr << "Failed to load image: " << path << std::endl;
        return 0;
    }

    unsigned int texture;
    glGenTextures(1, &texture);                    // Gera um ID de textura
    glActiveTexture(GL_TEXTURE0 + slot);           // Ativa o slot da textura
    glBindTexture(GL_TEXTURE_2D, texture);         // Vincula a textura
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);         // Define o alinhamento de pixels
    // Envia os dados da imagem para a GPU
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, m_Width, m_Height, 0, GL_RGBA, GL_UNSIGNED_BYTE, m_LocalBuffer);
    // Define os filtros de textura (interpolação linear)
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    // Define o comportamento de wrapping (repetição)
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_REPEAT);
    stbi_image_free(m_LocalBuffer);                // Libera a memória da imagem
    glBindTexture(GL_TEXTURE_2D, 0);               // Desvíncula a textura

    return texture;
}

// Callback para eventos de teclado
static void key_callback(GLFWwindow* window, int key, int scancode, int action, int mods)
{
    // Fecha a janela ao pressionar ESC
    if (key == GLFW_KEY_ESCAPE && action == GLFW_PRESS) {
        glfwSetWindowShouldClose(window, GLFW_TRUE);
        std::cout << "Pressionado ESC : Saindo da aplicação!" << std::endl;
    }
}

// Exibe a posição do mouse no título da janela
void showMousePosition(GLFWwindow* window, double x, double y)
{
    std::stringstream ss;
    ss << TITULO << " X: " << x << " Y: " << y;
    glfwSetWindowTitle(window, ss.str().c_str());
}

// Callback para movimento do cursor do mouse
static void cursor_position_callback(GLFWwindow* window, double xpos, double ypos)
{
    showMousePosition(window, xpos, ypos);
    float MOUSE_X = (float)xpos;
    float MOUSE_Y = ALTURA - (float)ypos; // Inverte Y (OpenGL usa origem inferior esquerda)
    // Se o botão esquerdo estiver pressionado, atualiza a posição do mouse no shader
    if (lbutton_down) {
        glUniform4f(u_mouse, MOUSE_X, MOUSE_Y, MOUSE_X, MOUSE_Y);
    }
}

// Callback para cliques do mouse
void mouse_button_callback(GLFWwindow* window, int button, int action, int mods)
{
    // Botão esquerdo: atualiza flag de controle
    if (button == GLFW_MOUSE_BUTTON_LEFT) {
        if (action == GLFW_PRESS) {
            lbutton_down = true;
        } else if (action == GLFW_RELEASE) {
            lbutton_down = false;
        }
    }
    // Botão direito: reseta a posição do mouse no shader
    if (button == GLFW_MOUSE_BUTTON_RIGHT) {
        glUniform4f(u_mouse, 0.0, 0.0, 0.0, 0.0);
    }
}

// Callback para redimensionamento da janela
void window_size_callback(GLFWwindow* window, int width, int height)
{
    LARGURA = width;
    ALTURA = height;
    // Atualiza a resolução no shader
    glUniform3f(u_resolution, LARGURA, ALTURA, 0);
}

// Callback para redimensionamento do framebuffer
void framebuffer_size_callback(GLFWwindow* window, int width, int height)
{
    // Atualiza o viewport do OpenGL
    glViewport(0, 0, width, height);
}

int main(void)
{
    GLFWwindow* window;

    // Inicializa o GLFW
    if (!glfwInit())
        return -1;

    // Configura a versão do OpenGL (4.0 Core Profile)
    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4);
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 0);
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);

    // Cria a janela
    window = glfwCreateWindow(LARGURA, ALTURA, TITULO.c_str(), NULL, NULL);
    if (!window) {
        glfwTerminate();
        return -1;
    }

    // Registra os callbacks de eventos
    glfwSetKeyCallback(window, key_callback);
    glfwSetCursorPosCallback(window, cursor_position_callback);
    glfwSetMouseButtonCallback(window, mouse_button_callback);
    glfwSetInputMode(window, GLFW_STICKY_MOUSE_BUTTONS, GLFW_TRUE);
    glfwSetWindowSizeCallback(window, window_size_callback);
    glfwSetFramebufferSizeCallback(window, framebuffer_size_callback);
    glfwMakeContextCurrent(window);

    // Inicializa o GLEW
    if (glewInit() != GLEW_OK) {
        std::cout << "Ocorreu um erro iniciando GLEW!" << std::endl;
    } else {
        std::cout << "GLEW OK!" << std::endl;
        std::cout << glGetString(GL_VERSION) << std::endl;
    }

    // Define os vértices de um quadrado que cobre a tela (-1 a 1 em NDC)
    float positions[] = {
        -1.0f, -1.0f, // Inferior esquerdo
         1.0f, -1.0f, // Inferior direito
         1.0f,  1.0f, // Superior direito
        -1.0f,  1.0f  // Superior esquerdo
    };

    // Define os índices para desenhar dois triângulos formando um quadrado
    unsigned int indices[] = {
        0, 1, 2, // Primeiro triângulo
        2, 3, 0  // Segundo triângulo
    };

    // Cria e vincula um VAO (Vertex Array Object)
    unsigned int vao;
    glCall(glGenVertexArrays(1, &vao));
    glCall(glBindVertexArray(vao));

    // Cria um VBO (Vertex Buffer Object) e envia os vértices para a GPU
    unsigned int buffer;
    glGenBuffers(1, &buffer);
    glBindBuffer(GL_ARRAY_BUFFER, buffer);
    glBufferData(GL_ARRAY_BUFFER, 4 * 2 * sizeof(float), positions, GL_STATIC_DRAW);

    // Define o layout dos vértices (2 floats por vértice = posição X,Y)
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2 * sizeof(float), 0);
    glEnableVertexAttribArray(0);

    // Cria um IBO (Index Buffer Object) e envia os índices para a GPU
    unsigned int ibo;
    glGenBuffers(1, &ibo);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ibo);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, 6 * sizeof(unsigned int), indices, GL_STATIC_DRAW);

    // Carrega e compila os shaders
    std::string vertexShader = parseShader("shaders/vertex.glsl");
    std::string fragmentShader = parseShader(SHADER.c_str());
    unsigned int shader = createShaders(vertexShader, fragmentShader);

    // Desvíncula temporariamente os objetos OpenGL
    glCall(glUseProgram(0));
    glCall(glBindBuffer(GL_ARRAY_BUFFER, 0));
    glCall(glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0));
    glCall(glBindVertexArray(0));

    // Carrega a textura no slot 3
    unsigned int tex0 = loadTexture("res/images/gremio.png", 3);

    // Ativa o programa shader
    glCall(glUseProgram(shader));

    // Obtém as localizações dos uniforms no shader
    u_time = glGetUniformLocation(shader, "iTime");
    u_resolution = glGetUniformLocation(shader, "iResolution");
    u_mouse = glGetUniformLocation(shader, "iMouse");
    u_channel0 = glGetUniformLocation(shader, "iChannel0");

    // Define valores iniciais dos uniforms
    glUniform1i(u_channel0, 3);                      // Vincula a textura do slot 3
    glUniform4f(u_mouse, 0.0f, 0.0f, 0.0f, 0.0f);   // Mouse inicial na origem

    // Vincula os objetos necessários para o render
    glCall(glBindVertexArray(vao));
    glCall(glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ibo));
    // Habilita blending para transparência
    glCall(glEnable(GL_BLEND));
    glCall(glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA));

    // Loop principal de renderização
    while (!glfwWindowShouldClose(window)) {
        glCall(glClear(GL_COLOR_BUFFER_BIT));                     // Limpa o buffer de cores
        glCall(glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_INT, nullptr)); // Desenha o quadrado
        glUniform3f(u_resolution, LARGURA, ALTURA, 0);            // Atualiza resolução
        glUniform1f(u_time, (float)glfwGetTime());                // Atualiza tempo
        glfwSwapBuffers(window);                                  // Troca os buffers (double buffering)
        glfwPollEvents();                                         // Processa eventos
    }

    // Limpeza: libera recursos
    glCall(glDeleteBuffers(1, &buffer));
    glCall(glDeleteVertexArrays(1, &vao));
    glCall(glDeleteProgram(shader));
    glfwTerminate();
    return 0;
}
