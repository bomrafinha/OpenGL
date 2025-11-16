// house_module.glsl
// Versão com correções: reposicionei a parede do banheiro para alinhar com as divisórias da planta.
// Mantive as FLAGS de correção para não mudar nada além do necessário.
// NÃO contém #version nem main.
// Export: sceneSDF_house(vec3 p)

#define HAS_SCENE_HOUSE 1

// primitivas (common.glsl)
float sdBox(vec3 p, vec3 b);
float sdPlane(vec3 p, vec3 n, float h);
float opSubtract(float a, float b);
float opUnion(float a, float b);

// ----- FLAGS DE CORREÇÃO (mude para false para reverter) -----
const bool FIX_REMOVE_DOOR_H2   = true;   // remover a porta marcada (não subtrair o buraco)
const bool FIX_ADJUST_DOOR_V1   = true;   // ajustar posição da porta marcada (pequeno deslocamento em Z)
const bool FIX_ADD_BATH_WALL    = true;   // adicionar/ajustar a parede do banheiro corretamente

// parâmetros de ajuste fino
const float ADJUST_DOORV1_Z = -0.15;      // desloca a porta V1 (em metros) no eixo Z (negativo = para trás)

// --- parâmetros base (tirados da planta) ---
const float PLAN_W = 6.89;       // largura total (m)
const float PLAN_D = 6.89;       // profundidade total (m)
const float WALL_T  = 0.14;      // espessura de parede na planta
const float FLOOR_Y = 0.0;
const float CEIL_H  = 3.0;       // pé-direito
const float HALF_H  = CEIL_H * 0.5;
const vec3 OUTER_HALF = vec3(PLAN_W * 0.5, HALF_H, PLAN_D * 0.5);

// posições calculadas (bordas internas)
const float LEFT_IN_X = -OUTER_HALF.x + WALL_T;
const float RIGHT_IN_X = OUTER_HALF.x - WALL_T;
const float TOP_IN_Z = OUTER_HALF.z - WALL_T;
const float BOTTOM_IN_Z = -OUTER_HALF.z + WALL_T;

// posições das divisórias internas (centro da parede)
const float H1_Z = OUTER_HALF.z - WALL_T - 3.16 - (WALL_T * 0.5); // (Z = +0.075)
const float H2_Z = -OUTER_HALF.z + WALL_T + 3.00 + (WALL_T * 0.5); // (Z = -0.235)
const float V1_X = -OUTER_HALF.x + WALL_T + 2.56 + (WALL_T * 0.5); // (X = -0.675)
const float V2_X = V1_X + (WALL_T * 0.5) + 1.21 + (WALL_T * 0.5);     // (X = +0.675)
const float V3_X = -OUTER_HALF.x + WALL_T + 3.16 + (WALL_T * 0.5); // (X = -0.115)

// portas/janelas medidas
const float DOOR_H = 2.10;              // altura da porta
const float DOOR_HALF_Y = DOOR_H * 0.5;
const float DOOR_BASE_Y = FLOOR_Y;
const float DOOR_CENTER_PL_Y = (DOOR_BASE_Y + DOOR_HALF_Y) - (FLOOR_Y + HALF_H);
// convertido para pl coords

const float WIN_SILL = 1.0;             // rodapé da janela (m)
const float WIN_H = 1.21;
const float WIN_HALF_Y = WIN_H * 0.5;
const float WIN_CENTER_PL_Y = (WIN_SILL + WIN_HALF_Y) - (FLOOR_Y + HALF_H);

// helpers
float thinWallLocal(vec3 pl, vec3 center, vec3 halfExt) {
    return sdBox(pl - center, halfExt);
}
float boxHoleLocal(vec3 pl, vec3 center, vec3 halfSize) {
    return sdBox(pl - center, halfSize);
}

// main
float sceneSDF_house(vec3 p) {
    // pl = house-local coords where pl.y = 0 at mid height, floor at pl.y = -HALF_H
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);

    // floor (world coords)
    float floorDist = sdPlane(p, vec3(0.0,1.0,0.0), -FLOOR_Y);

    // --- outer walls (4 thin boxes) ---
    // A "Frente" (Sala) está em Z negativo. "Fundos" (Dormitório) em Z positivo.
    vec3 frontCenter = vec3(0.0, 0.0, -OUTER_HALF.z + WALL_T * 0.5);
    vec3 backCenter  = vec3(0.0, 0.0, OUTER_HALF.z - WALL_T * 0.5);
    vec3 wallHalfH   = vec3(OUTER_HALF.x, OUTER_HALF.y, WALL_T * 0.5);
    float wallFront  = thinWallLocal(pl, frontCenter, wallHalfH);
    float wallBack   = thinWallLocal(pl, backCenter, wallHalfH);

    vec3 rightCenter = vec3(OUTER_HALF.x - WALL_T * 0.5, 0.0, 0.0);
    vec3 wallHalfV   = vec3(WALL_T * 0.5, OUTER_HALF.y, OUTER_HALF.z);
    float wallRight  = thinWallLocal(pl, rightCenter, wallHalfV);
    vec3 leftCenter  = vec3(-OUTER_HALF.x + WALL_T * 0.5, 0.0, 0.0);
    float wallLeft   = thinWallLocal(pl, leftCenter, wallHalfV);

    float outerWalls = opUnion(opUnion(wallFront, wallBack), opUnion(wallLeft, wallRight));

    // --- aberturas externas (janelas/portas) ---
    // Porta Sala (Frontal, Z neg) (0.80m) - Perto da parede V3
    float doorX = V3_X + (WALL_T * 0.5) + 0.40;
    float frontDoor = boxHoleLocal(pl, vec3(doorX, DOOR_CENTER_PL_Y, frontCenter.z), vec3(0.40, DOOR_HALF_Y, WALL_T * 0.6));

    // Janela Sala (Frontal, Z neg)
    float winSalaX = RIGHT_IN_X - 0.45 - 0.755;
    float frontWin = boxHoleLocal(pl, vec3(winSalaX, WIN_CENTER_PL_Y, frontCenter.z), vec3(0.755, WIN_HALF_Y, WALL_T * 0.6));

    // Janela Dormitório Esq-Inf (Lateral Esq, X neg)
    float winDorm1Z = (BOTTOM_IN_Z + H1_Z) * 0.5;
    float leftWin = boxHoleLocal(pl, vec3(leftCenter.x, WIN_CENTER_PL_Y, winDorm1Z), vec3(WALL_T * 0.6, WIN_HALF_Y, 0.755));

    // Janela Cozinha (Lateral Dir, X pos)
    float winCozZ = (H2_Z + TOP_IN_Z) * 0.5;
    float rightWin = boxHoleLocal(pl, vec3(rightCenter.x, WIN_CENTER_PL_Y, winCozZ), vec3(WALL_T * 0.6, WIN_HALF_Y, 0.40));

    // Janela Dormitório Esq-Sup (Fundos, Z pos)
    float winDorm2X = (LEFT_IN_X + V1_X) * 0.5;
    float backWin1 = boxHoleLocal(pl, vec3(winDorm2X, WIN_CENTER_PL_Y, backCenter.z), vec3(0.605, WIN_HALF_Y, WALL_T * 0.6));

    // Janela Banho (Fundos, Z pos)
    float bathWinY = (1.60 + 0.305) - HALF_H;
    float winBanhoX = (V1_X + V2_X) * 0.5;
    float backWin2 = boxHoleLocal(pl, vec3(winBanhoX, bathWinY, backCenter.z), vec3(0.305, 0.305, WALL_T * 0.6));

    outerWalls = opSubtract(outerWalls, frontDoor);
    outerWalls = opSubtract(outerWalls, frontWin);
    outerWalls = opSubtract(outerWalls, leftWin);
    outerWalls = opSubtract(outerWalls, rightWin);
    outerWalls = opSubtract(outerWalls, backWin1);
    outerWalls = opSubtract(outerWalls, backWin2);

    // --- divisórias internas ---

    // H1 (Z=H1_Z): Dormitório(sup) / Dormitório(inf)
    float h1_centerX = (LEFT_IN_X + V3_X) * 0.5;
    float h1_halfW = (V3_X - LEFT_IN_X) * 0.5;
    float wallH1 = thinWallLocal(pl, vec3(h1_centerX, 0.0, H1_Z), vec3(h1_halfW, OUTER_HALF.y, WALL_T * 0.5));

    // H2 (Z=H2_Z): Cozinha / Sala
    float h2_centerX = (V2_X + RIGHT_IN_X) * 0.5;
    float h2_halfW = (RIGHT_IN_X - V2_X) * 0.5;
    float wallH2 = thinWallLocal(pl, vec3(h2_centerX, 0.0, H2_Z), vec3(h2_halfW, OUTER_HALF.y, WALL_T * 0.5));

    // V1 (X=V1_X): Dormitório(sup) / Banho
    float v1_centerZ = (H1_Z + TOP_IN_Z) * 0.5;
    float v1_halfD = (TOP_IN_Z - H1_Z) * 0.5;
    float wallV1 = thinWallLocal(pl, vec3(V1_X, 0.0, v1_centerZ), vec3(WALL_T * 0.5, OUTER_HALF.y, v1_halfD));

    // V2 (X=V2_X): Banho / Cozinha
    float v2_centerZ = (H2_Z + TOP_IN_Z) * 0.5;
    float v2_halfD = (TOP_IN_Z - H2_Z) * 0.5;
    float wallV2 = thinWallLocal(pl, vec3(V2_X, 0.0, v2_centerZ), vec3(WALL_T * 0.5, OUTER_HALF.y, v2_halfD));

    // V3 (X=V3_X): Dormitório(inf) / Sala+Circulação
    float v3_centerZ = (BOTTOM_IN_Z + H1_Z) * 0.5;
    float v3_halfD = (H1_Z - BOTTOM_IN_Z) * 0.5;
    float wallV3 = thinWallLocal(pl, vec3(V3_X, 0.0, v3_centerZ), vec3(WALL_T * 0.5, OUTER_HALF.y, v3_halfD));

    // --- portas internas (0.70m) ---
    float doorH1_X = V3_X - (WALL_T * 0.5) - 0.35;
    float doorH1 = boxHoleLocal(pl, vec3(doorH1_X, DOOR_CENTER_PL_Y, H1_Z), vec3(0.35, DOOR_HALF_Y, WALL_T * 0.6));

    float doorH2_X = V2_X + (WALL_T * 0.5) + 0.35;
    float doorH2 = boxHoleLocal(pl, vec3(doorH2_X, DOOR_CENTER_PL_Y, H2_Z), vec3(0.35, DOOR_HALF_Y, WALL_T * 0.6));

    float doorV1_Z = H1_Z + (WALL_T * 0.5) + 0.35;
    // ajuste na posição Z da porta V1 se flag ativa
    float doorV1_centerZ = doorV1_Z + (FIX_ADJUST_DOOR_V1 ? ADJUST_DOORV1_Z : 0.0);
    float doorV1 = boxHoleLocal(pl, vec3(V1_X, DOOR_CENTER_PL_Y, doorV1_centerZ), vec3(WALL_T * 0.6, DOOR_HALF_Y, 0.35));

    float doorV2_Z = H2_Z + (WALL_T * 0.5) + 0.35;
    float doorV2 = boxHoleLocal(pl, vec3(V2_X, DOOR_CENTER_PL_Y, doorV2_Z), vec3(WALL_T * 0.6, DOOR_HALF_Y, 0.35));

    // aplicar subtrações de portas: exceto a porta H2 se FIX_REMOVE_DOOR_H2=true
    wallH1 = opSubtract(wallH1, doorH1);
    if (!FIX_REMOVE_DOOR_H2) {
        wallH2 = opSubtract(wallH2, doorH2);
    }
    wallV1 = opSubtract(wallV1, doorV1);
    wallV2 = opSubtract(wallV2, doorV2);

    // --- adicionar/ajustar parede extra do banheiro de forma alinhada às divisórias ---
    float extraBathWall = 1e6;
    if (FIX_ADD_BATH_WALL) {
        // Definimos a região do banheiro usando V1_X..V2_X (X) e H1_Z..TOP_IN_Z (Z)
        float bathMinX = V1_X - WALL_T * 0.5;
        float bathMaxX = V2_X + WALL_T * 0.5;
        float bathMinZ = H1_Z;
        float bathMaxZ = TOP_IN_Z;

        // Cria um segmento vertical (parede) alinhado com V1_X cobrindo a profundidade do banheiro
        vec3 bathWall1Center = vec3(V1_X, 0.0, (bathMinZ + bathMaxZ) * 0.5);
        vec3 bathWall1Half   = vec3(WALL_T * 0.5, OUTER_HALF.y, (bathMaxZ - bathMinZ) * 0.5);

        // Cria um pequeno segmento horizontal na frente do banheiro (fechamento parcial),
        // alinhado ao topo do banheiro (em bathMaxZ)
        vec3 bathWall2Center = vec3((bathMinX + bathMaxX) * 0.5, 0.0, bathMaxZ - WALL_T * 0.5);
        vec3 bathWall2Half   = vec3((bathMaxX - bathMinX) * 0.5, OUTER_HALF.y, WALL_T * 0.5);

        float bw1 = thinWallLocal(pl, bathWall1Center, bathWall1Half);
        float bw2 = thinWallLocal(pl, bathWall2Center, bathWall2Half);

        extraBathWall = opUnion(bw1, bw2);
    }

    // combina interiores e extras
    float interior = opUnion(opUnion(wallH1, wallH2), opUnion(opUnion(wallV1, wallV2), wallV3));
    interior = opUnion(interior, extraBathWall);

    // combina final walls
    float walls = opUnion(outerWalls, interior);

    // final scene: union floor + walls
    float scene = opUnion(floorDist, walls);
    return scene;
}
