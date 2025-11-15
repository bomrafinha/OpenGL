#include <GL/glew.h>
#include <GLFW/glfw3.h>
#include <iostream>
#include <sstream>
#include "src/opengl_utils.cpp"
#include "vendor/stb_image.h"

// Dimensões da janela
float LARGURA = 1366.0f;
float ALTURA = 768.0f;

// Flag para controlar se o botão esquerdo do mouse está pressionado
bool lbutton_down = false;

// Caminho do shader e título da janela
std::string SHADER = "shaders/BuckleUp.glsl";
std::string TITULO = SHADER;

// Localizações dos uniforms do shader (usar GLint)
GLint u_time = -1;       // Tempo decorrido desde o início
GLint u_resolution = -1; // Resolução da janela
GLint u_mouse = -1;      // Posição do mouse
GLint u_channel0 = -1;   // Textura do canal 0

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

    unsigned int texture = 0;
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

    stbi_image_free(m_LocalBuffer);
    // NÃO desbind aqui: deixe a textura ligada no texture unit para que o shader possa usá-la
    // glBindTexture(GL_TEXTURE_2D, 0);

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
    if (lbutton_down && u_mouse != -1) {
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
        if (u_mouse != -1) glUniform4f(u_mouse, 0.0, 0.0, 0.0, 0.0);
    }
}

// Callback para redimensionamento da janela
void window_size_callback(GLFWwindow* window, int width, int height)
{
    LARGURA = (float)width;
    ALTURA = (float)height;
    // Atualiza a resolução no shader
    if (u_resolution != -1) glUniform3f(u_resolution, LARGURA, ALTURA, 0.0f);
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

    // Configura a versão do OpenGL (você pode ajustar para 3.3 se necessário)
    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 4);
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 0);
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);

    // Cria a janela
    window = glfwCreateWindow((int)LARGURA, (int)ALTURA, TITULO.c_str(), NULL, NULL);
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

    // Inicializa o GLEW (glewExperimental recomendado)
    glewExperimental = GL_TRUE;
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
    glBufferData(GL_ARRAY_BUFFER, sizeof(positions), positions, GL_STATIC_DRAW);

    // Define o layout dos vértices (2 floats por vértice = posição X,Y)
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2 * sizeof(float), 0);
    glEnableVertexAttribArray(0);

    // Cria um IBO (Index Buffer Object) e envia os índices para a GPU
    unsigned int ibo;
    glGenBuffers(1, &ibo);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ibo);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, sizeof(indices), indices, GL_STATIC_DRAW);

    // Carrega e compila os shaders
    std::string vertexShader = parseShader("shaders/vertex.glsl");
    std::string fragmentShader = parseShader(SHADER);
    unsigned int shader = createShaders(vertexShader, fragmentShader);

    // Ativa o programa shader
    glCall(glUseProgram(shader));

    // Obtém as localizações dos uniforms no shader (verificar se -1)
    u_time = glGetUniformLocation(shader, "iTime");
    u_resolution = glGetUniformLocation(shader, "iResolution");
    u_mouse = glGetUniformLocation(shader, "iMouse");
    u_channel0 = glGetUniformLocation(shader, "iChannel0");

    if (u_channel0 == -1) std::cerr << "Warning: iChannel0 não encontrado no shader\n";
    if (u_time == -1) std::cerr << "Warning: iTime não encontrado no shader\n";
    if (u_resolution == -1) std::cerr << "Warning: iResolution não encontrado no shader\n";
    if (u_mouse == -1) std::cerr << "Warning: iMouse não encontrado no shader\n";

    // Carrega a textura no slot 3
    unsigned int tex0 = loadTexture("res/images/gremio.png", 3);
    if (tex0 == 0) std::cerr << "Erro ao carregar textura res/images/gremio.png\n";

    // Configure sampler para o slot (só faz sentido se u_channel0 != -1)
    if (u_channel0 != -1) glUniform1i(u_channel0, 3);
    if (u_mouse != -1) glUniform4f(u_mouse, 0.0f, 0.0f, 0.0f, 0.0f);

    // Vincula os objetos necessários para o render
    glCall(glBindVertexArray(vao));
    glCall(glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ibo));
    // Habilita blending para transparência
    glCall(glEnable(GL_BLEND));
    glCall(glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA));

    // Loop principal de renderização
    while (!glfwWindowShouldClose(window)) {
        // Antes do draw, assegure que a textura está ligada no texture unit correto
        if (tex0 != 0) {
            glActiveTexture(GL_TEXTURE0 + 3);
            glBindTexture(GL_TEXTURE_2D, tex0);
        }

        // Atualizações de uniforms
        if (u_resolution != -1) glUniform3f(u_resolution, LARGURA, ALTURA, 0.0f);
        if (u_time != -1) glUniform1f(u_time, (float)glfwGetTime());

        glCall(glClear(GL_COLOR_BUFFER_BIT));                     // Limpa o buffer de cores
        glCall(glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_INT, nullptr)); // Desenha o quadrado

        glfwSwapBuffers(window);                                  // Troca os buffers (double buffering)
        glfwPollEvents();                                         // Processa eventos
    }

    // Limpeza: libera recursos
    glCall(glDeleteBuffers(1, &buffer));
    glCall(glDeleteBuffers(1, &ibo));
    glCall(glDeleteVertexArrays(1, &vao));
    glCall(glDeleteProgram(shader));
    if (tex0 != 0) glDeleteTextures(1, &tex0);
    glfwTerminate();
    return 0;
}
