#version 400 core

out vec4 FragColor;

uniform float iTime;
uniform vec3 iResolution;
uniform vec4 iMouse;
uniform vec3 iCameraPos;
uniform vec3 iCameraDir;

const int MAX_MARCHING_STEPS = 255;
const float MIN_DIST = 0.0;
const float MAX_DIST = 10000.0;
const float EPSILON = 0.0001;

float sdBox(vec3 p, vec3 b) {
    vec3 q = abs(p) - b;
    return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0);
}

float sdPlane(vec3 p, vec3 n, float h) {
    return dot(p, n) + h;
}

float opSubtraction(float d1, float d2) {
    return max(-d1, d2);
}

float opUnion(float d1, float d2) {
    return min(d1, d2);
}

float sceneSDF(vec3 p) {
    // Piso (10x10)
    float floor = sdPlane(p, vec3(0, 1, 0), 0.0);
    
    // Paredes externas (10x5x8)
    vec3 houseSize = vec3(5.0, 2.5, 4.0);
    float walls = sdBox(p - vec3(0, 2.5, 0), houseSize);
    
    // Interior vazio (um pouco menor que as paredes)
    float interior = sdBox(p - vec3(0, 2.5, 0), houseSize - vec3(0.2, 0.0, 0.2));
    walls = opSubtraction(interior, walls);
    
    // Remove o teto
    float roof = sdBox(p - vec3(0, 5.2, 0), vec3(6.0, 0.3, 5.0));
    walls = opSubtraction(roof, walls);
    
    // Parede divisória 1 (entre sala e quarto) - eixo Z
    float wall1 = sdBox(p - vec3(-1.5, 2.5, 0), vec3(0.1, 2.5, 4.0));
    // Porta na parede 1
    float door1 = sdBox(p - vec3(-1.5, 1.0, 1.0), vec3(0.15, 1.0, 0.4));
    wall1 = opSubtraction(door1, wall1);
    
    // Parede divisória 2 (entre quarto e banheiro) - eixo X
    float wall2 = sdBox(p - vec3(-1.5, 2.5, -2.0), vec3(1.8, 2.5, 0.1));
    // Porta na parede 2
    float door2 = sdBox(p - vec3(-2.5, 1.0, -2.0), vec3(0.4, 1.0, 0.15));
    wall2 = opSubtraction(door2, wall2);
    
    // Janela sala (parede X positivo)
    float window1 = sdBox(p - vec3(4.8, 3.0, 2.0), vec3(0.15, 0.6, 0.8));
    
    // Janela quarto (parede X negativo)
    float window2 = sdBox(p - vec3(-4.8, 3.0, 1.0), vec3(0.15, 0.6, 0.8));
    
    // Janela banheiro (parede Z negativo)
    float window3 = sdBox(p - vec3(-2.5, 3.0, -3.8), vec3(0.6, 0.6, 0.15));
    
    // Remove janelas das paredes
    walls = opSubtraction(window1, walls);
    walls = opSubtraction(window2, walls);
    walls = opSubtraction(window3, walls);
    
    // Combina tudo
    float scene = opUnion(floor, walls);
    scene = opUnion(scene, wall1);
    scene = opUnion(scene, wall2);
    
    return scene;
}

float rayMarch(vec3 ro, vec3 rd) {
    float depth = MIN_DIST;
    for (int i = 0; i < MAX_MARCHING_STEPS; i++) {
        vec3 p = ro + depth * rd;
        float dist = sceneSDF(p);
        if (dist < EPSILON) return depth;
        depth += dist;
        if (depth >= MAX_DIST) return MAX_DIST;
    }
    return MAX_DIST;
}

vec3 calcNormal(vec3 p) {
    return normalize(vec3(
        sceneSDF(vec3(p.x + EPSILON, p.y, p.z)) - sceneSDF(vec3(p.x - EPSILON, p.y, p.z)),
        sceneSDF(vec3(p.x, p.y + EPSILON, p.z)) - sceneSDF(vec3(p.x, p.y - EPSILON, p.z)),
        sceneSDF(vec3(p.x, p.y, p.z + EPSILON)) - sceneSDF(vec3(p.x, p.y, p.z - EPSILON))
    ));
}

void main() {
    vec2 uv = (gl_FragCoord.xy - 0.5 * iResolution.xy) / iResolution.y;
    
    vec3 ro = iCameraPos;
    vec3 forward = normalize(iCameraDir);
    vec3 right = normalize(cross(forward, vec3(0, 1, 0)));
    vec3 up = cross(right, forward);
    vec3 rd = normalize(forward + uv.x * right + uv.y * up);
    
    float dist = rayMarch(ro, rd);
    
    vec3 color = vec3(0.5, 0.7, 1.0); // Céu
    
    if (dist < MAX_DIST) {
        vec3 p = ro + dist * rd;
        vec3 normal = calcNormal(p);
        
        vec3 lightPos = vec3(0, 10, 5);
        vec3 lightDir = normalize(lightPos - p);
        float diff = max(dot(normal, lightDir), 0.0);
        
        // Cores diferentes para cada superfície
        vec3 baseColor = vec3(0.8, 0.8, 0.7); // Paredes bege
        if (abs(p.y) < 0.1) baseColor = vec3(0.4, 0.3, 0.2); // Piso marrom
        
        color = baseColor * (0.3 + 0.7 * diff);
        
        // Fog
        float fogAmount = 1.0 - exp(-dist * 0.05);
        color = mix(color, vec3(0.5, 0.7, 1.0), fogAmount);
    }
    
    FragColor = vec4(color, 1.0);
}
