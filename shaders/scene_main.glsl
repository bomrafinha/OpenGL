// scene_main.glsl (instancia objetos: fridge, stove, sink, cabinet, vanity, bed, wardrobe, gas, stool)
// Mantém a lógica de raymarch/sceneSDF e delega shading aos módulos sem alterar geometria.

// Enables modules in scene_main
#define HAS_FRIDGE 1
#define HAS_STOVE 1
#define HAS_SINK 1
#define HAS_CABINET 1
#define HAS_VANITY 1
#define HAS_BED 1
#define HAS_WARDROBE 1
#define HAS_GAS 1
#define HAS_STOOL 1
#define HAS_BOX 1
out vec4 FragColor;

uniform float iTime;
uniform vec3 iResolution;
uniform vec4 iMouse;
uniform vec3 iCameraPos;
uniform vec3 iCameraDir;

const int MAX_MARCHING_STEPS = 300;
const float MIN_DIST = 0.01;
const float MAX_DIST = 200.0;
const float EPSILON = 0.0005;

// módulos (declarações mínimas)
#ifdef HAS_SCENE_HOUSE
float sceneSDF_house(vec3 p);
vec2 mapHouse(vec3 p);               // returns (dWalls, matId)
vec3 shadeHouse(float matId, vec3 p, vec3 n);
vec3 getHouseDetailNormal(vec3 p, vec3 n);
bool houseIsFloor(vec3 p);           // helper: detects interior floor
#endif

#ifdef HAS_FRIDGE
vec2 mapFridge(vec3 p);
vec3 shadeFridge(float matId, vec3 p, vec3 n);
vec3 getFridgeDetailNormal(vec3 p, vec3 n);
#endif
#ifdef HAS_STOVE
vec2 mapStove(vec3 p);
vec3 shadeStove(float matId, vec3 p, vec3 n);
vec3 getStoveDetailNormal(vec3 p, vec3 n);
#endif
#ifdef HAS_SINK
vec2 mapSink(vec3 p);
vec3 shadeSink(float matId, vec3 p, vec3 n);
vec3 getSinkDetailNormal(vec3 p, vec3 n);
#endif
#ifdef HAS_CABINET
vec2 mapCabinet(vec3 p);
vec3 shadeCabinet(float matId, vec3 p, vec3 n);
vec3 getCabinetDetailNormal(vec3 p, vec3 n);
#endif
#ifdef HAS_VANITY
vec2 mapVanity(vec3 p);
vec3 shadeVanity(float matId, vec3 p, vec3 n);
vec3 getVanityDetailNormal(vec3 p, vec3 n);
#endif
#ifdef HAS_BED
vec2 mapBed(vec3 p);
vec3 shadeBed(float matId, vec3 p, vec3 n);
vec3 getBedDetailNormal(vec3 p, vec3 n);
#endif
#ifdef HAS_WARDROBE
vec2 mapWardrobe(vec3 p);
vec3 shadeWardrobe(float matId, vec3 p, vec3 n);
vec3 getWardrobeDetailNormal(vec3 p, vec3 n);
#endif
#ifdef HAS_GAS
vec2 mapGasCylinder(vec3 p);
vec3 shadeGasCylinder(float matId, vec3 p, vec3 n);
vec3 getGasDetailNormal(vec3 p, vec3 n);
#endif
#ifdef HAS_STOOL
vec2 mapStool(vec3 p);
vec3 shadeStool(float matId, vec3 p, vec3 n);
vec3 getStoolDetailNormal(vec3 p, vec3 n);
#endif
#ifdef HAS_BOX
vec2 mapBox(vec3 p);
vec3 shadeBox(float matId, vec3 p, vec3 n);
vec3 getBoxDetailNormal(vec3 p, vec3 n);
#endif

// sceneSDF (legacy combine) used for raymarch stepping (keeps instance offsets)
// We combine house + each object's distance (mapX(...).x).
// This preserves the original stepping behavior.
float sceneSDF(vec3 p) {
    float d = 1e9;

    #ifdef HAS_SCENE_HOUSE
    d = min(d, sceneSDF_house(p));
    #endif

    // Instance positions for objects (centers).
    // Use house constants so positions follow the plan.
    // Y coordinate = object half-height (so object sits on floor Y=0)

    #ifdef HAS_FRIDGE
    // geladeira junto à parede (âncora correta)
    vec3 fridgePos = vec3(RIGHT_IN_X - 0.6, 0.9, H2_Z - 0.5);
    d = min(d, mapFridge(p - fridgePos).x);
    #endif

    #ifdef HAS_STOVE
    // fogão: instância rotacionada 45° e deslocada para a parede perpendicular (posição ajustada)
    vec3 stovePos = vec3(RIGHT_IN_X - 0.50, 0.15, H2_Z - 1.75); // posição base — ajuste se precisar
    // rotaciona o ponto de amostragem para alinhar o stove a +45° (aplica rotação inversa ao ponto)
    float stoveAngle = radians(90.0);
    float cs = cos(stoveAngle);
    float sn = sin(stoveAngle);
    vec3 rel = p - stovePos;
    // rotação Y de -angle para transformar ponto mundo -> espaço local do objeto
    vec3 relRot = vec3(cs * rel.x - sn * rel.z, rel.y, sn * rel.x + cs * rel.z);
    d = min(d, mapStove(relRot).x);
    #endif


    #ifdef HAS_SINK
    // pia: alinhada abaixo do armário aéreo (X = -1.7)
    vec3 sinkPos   = vec3(RIGHT_IN_X - 1.7, 0.15, H2_Z - 0.5);
    d = min(d, mapSink(p - sinkPos).x);
    #endif

    #ifdef HAS_CABINET
    // armário aéreo: posição correta (âncora)
    vec3 cabinetPos = vec3(RIGHT_IN_X - 1.7, 1.7, H2_Z - 0.2);
    d = min(d, mapCabinet(p - cabinetPos).x);
    #endif

    #ifdef HAS_VANITY
    // vanity: posicionado no interior do banheiro (centralizado na parede do fundo)
    vec3 vanityPos = vec3((V1_X + V2_X) - 0.55, 0.25, H1_Z + 1.85);
    d = min(d, mapVanity(p - vanityPos).x);
    #endif

    #ifdef HAS_BED
    // cama de casal: posição correta (âncora)
    vec3 bedPos = vec3(LEFT_IN_X + 1.2, 0.25, BOTTOM_IN_Z + 1.0);
    d = min(d, mapBed(p - bedPos).x);
    #endif

    #ifdef HAS_WARDROBE
    // guarda-roupas: movido para a parede oposta à cama (H1_Z), dentro do quarto
    vec3 wardrobePos = vec3(LEFT_IN_X + 1.0, 1.0, H1_Z - 0.25);
    d = min(d, mapWardrobe(p - wardrobePos).x);
    #endif

    #ifdef HAS_GAS
    // bujão: movido para a esquerda da pia, seguindo a linha da parede

    vec3 gasPos = vec3(RIGHT_IN_X - 0.2, 0.4, H2_Z - 2.5);
    d = min(d, mapGasCylinder(p - gasPos).x);
    #endif

    #ifdef HAS_STOOL
    // tamborete: em frente à pia/bancada
    vec3 stoolPos = vec3(RIGHT_IN_X - 1.7, 0.225, H2_Z + 1.2);
    d = min(d, mapStool(p - stoolPos).x);
    #endif

    #ifdef HAS_BOX
    // caixa colocada próxima ao tamborete (stool)
    vec3 boxPos = vec3(RIGHT_IN_X - 1.4, 0.35, H2_Z + 2.35);
    d = min(d, mapBox(p - boxPos).x);
    #endif

    return d;
}

float rayMarch(vec3 ro, vec3 rd) {
    float t = MIN_DIST;
    for (int i = 0; i < MAX_MARCHING_STEPS; ++i) {
        float dist = sceneSDF(ro + rd * t);
        if (dist < EPSILON) return t;
        t += dist;
        if (t >= MAX_DIST) break;
    }
    return MAX_DIST;
}

vec3 calcNormal(vec3 p) {
    float h = 0.0015;
    return normalize(vec3(
        sceneSDF(vec3(p.x + h, p.y, p.z)) - sceneSDF(vec3(p.x - h, p.y, p.z)),
                          sceneSDF(vec3(p.x, p.y + h, p.z)) - sceneSDF(vec3(p.x, p.y - h, p.z)),
                          sceneSDF(vec3(p.x, p.y, p.z + h)) - sceneSDF(vec3(p.x, p.y, p.z - h))
    ));
}

void main() {
    vec2 uv = (gl_FragCoord.xy - 0.5 * iResolution.xy) / iResolution.y;

    vec3 ro = iCameraPos;
    vec3 forward = normalize(iCameraDir);
    vec3 right = normalize(cross(forward, vec3(0.0, 1.0, 0.0)));
    vec3 up = cross(right, forward);
    vec3 rd = normalize(forward + uv.x * right + uv.y * up);

    float t = rayMarch(ro, rd);
    vec3 skyColor = vec3(0.5, 0.7, 1.0);
    vec3 color = skyColor;

    if (t < MAX_DIST) {
        vec3 p = ro + rd * t;
        vec3 n = calcNormal(p);

        bool handled = false;
        vec3 baseColor = vec3(0.8);
        vec3 n_shaded = n;

        // 1) house walls (mapHouse returns dWalls, matId)
        #ifdef HAS_SCENE_HOUSE
        {
            vec2 mh = mapHouse(p);
            float dWalls = mh.x;
            float matId = mh.y;
            if (dWalls < 0.02) {
                n_shaded = getHouseDetailNormal(p, n);
                baseColor = shadeHouse(matId, p, n_shaded);
                handled = true;
            }
        }
        #endif

        // 2) if not house walls, check house floor explicitly
        #ifdef HAS_SCENE_HOUSE
        if (!handled) {
            if (houseIsFloor(p)) {
                n_shaded = getHouseDetailNormal(p, n);
                baseColor = shadeHouse(0.0, p, n_shaded);
                handled = true;
            }
        }
        #endif

        // 3) other modules: check each instance by calling mapX with p - pos
        if (!handled) {
            #ifdef HAS_FRIDGE
            if (!handled) {
                // POSIÇÃO ALINHADA COM A USADA EM sceneSDF
                vec3 pos = vec3(RIGHT_IN_X - 0.6, 0.9, H2_Z - 0.5);
                vec2 mf = mapFridge(p - pos);
                if (abs(mf.x) < 0.02) {
                    n_shaded = getFridgeDetailNormal(p - pos, n);
                    baseColor = shadeFridge(mf.y, p - pos, n_shaded);
                    handled = true;
                }
            }
            #endif

            #ifdef HAS_STOVE
            if (!handled) {
                // POSIÇÃO E ROTATION ALINHADOS COM A USADA EM sceneSDF
                vec3 pos = vec3(RIGHT_IN_X - 0.50, 0.15, H2_Z - 1.75);
                float stoveAngle = radians(90.0);
                float cs = cos(stoveAngle);
                float sn = sin(stoveAngle);

                // coordenada local do ponto (aplica rotação inversa ao ponto)
                vec3 rel = p - pos;
                vec3 relRot = vec3(cs * rel.x - sn * rel.z, rel.y, sn * rel.x + cs * rel.z);

                // normal também precisa ser transformada para o espaço local antes do shade/getDetail
                vec3 nLocal = vec3(cs * n.x - sn * n.z, n.y, sn * n.x + cs * n.z);

                vec2 ms = mapStove(relRot);
                if (abs(ms.x) < 0.02) {
                    n_shaded = getStoveDetailNormal(relRot, nLocal);
                    baseColor = shadeStove(ms.y, relRot, nLocal);
                    handled = true;
                }
            }
            #endif

            #ifdef HAS_SINK
            if (!handled) {
                // POSIÇÃO ALINHADA COM A USADA EM sceneSDF
                vec3 pos = vec3(RIGHT_IN_X - 1.7, 0.15, H2_Z - 0.5);
                vec2 mk = mapSink(p - pos);
                if (abs(mk.x) < 0.02) {
                    n_shaded = getSinkDetailNormal(p - pos, n);
                    baseColor = shadeSink(mk.y, p - pos, n_shaded);
                    handled = true;
                }
            }
            #endif

            #ifdef HAS_CABINET
            if (!handled) {
                // POSIÇÃO ALINHADA COM A USADA EM sceneSDF
                vec3 pos = vec3(RIGHT_IN_X - 1.7, 1.7, H2_Z - 0.2);
                vec2 mc = mapCabinet(p - pos);
                if (abs(mc.x) < 0.02) {
                    n_shaded = getCabinetDetailNormal(p - pos, n);
                    baseColor = shadeCabinet(mc.y, p - pos, n_shaded);
                    handled = true;
                }
            }
            #endif

            #ifdef HAS_VANITY
            if (!handled) {
                // POSIÇÃO ALINHADA COM A USADA EM sceneSDF
                vec3 pos = vec3((V1_X + V2_X) - 0.55, 0.25, H1_Z + 1.85);
                vec2 mv = mapVanity(p - pos);
                if (abs(mv.x) < 0.02) {
                    n_shaded = getVanityDetailNormal(p - pos, n);
                    baseColor = shadeVanity(mv.y, p - pos, n_shaded);
                    handled = true;
                }
            }
            #endif

            #ifdef HAS_BED
            if (!handled) {
                // POSIÇÃO ALINHADA COM A USADA EM sceneSDF
                vec3 pos = vec3(LEFT_IN_X + 1.2, 0.25, BOTTOM_IN_Z + 1.0);
                vec2 mb = mapBed(p - pos);
                if (abs(mb.x) < 0.02) {
                    n_shaded = getBedDetailNormal(p - pos, n);
                    baseColor = shadeBed(mb.y, p - pos, n_shaded);
                    handled = true;
                }
            }
            #endif


            #ifdef HAS_WARDROBE
            if (!handled) {
                // POSIÇÃO ALINHADA COM A USADA EM sceneSDF:
                vec3 pos = vec3(LEFT_IN_X + 1.0, 1.0, H1_Z - 0.25);
                vec2 mw = mapWardrobe(p - pos);
                if (abs(mw.x) < 0.02) {
                    n_shaded = getWardrobeDetailNormal(p - pos, n);
                    baseColor = shadeWardrobe(mw.y, p - pos, n_shaded);
                    handled = true;
                }
            }
            #endif

            #ifdef HAS_GAS
            if (!handled) {
                // POSIÇÃO ALINHADA COM A USADA EM sceneSDF
                vec3 pos = vec3(RIGHT_IN_X - 0.2, 0.4, H2_Z - 2.5);
                vec2 mg = mapGasCylinder(p - pos);
                if (abs(mg.x) < 0.02) {
                    n_shaded = getGasDetailNormal(p - pos, n);
                    baseColor = shadeGasCylinder(mg.y, p - pos, n_shaded);
                    handled = true;
                }
            }
            #endif

            #ifdef HAS_STOOL
            if (!handled) {
                // POSIÇÃO ALINHADA COM A USADA EM sceneSDF (stool y = 0.225)
                vec3 pos = vec3(RIGHT_IN_X - 1.7, 0.225, H2_Z + 1.2);
                vec2 ms = mapStool(p - pos);
                if (abs(ms.x) < 0.02) {
                    n_shaded = getStoolDetailNormal(p - pos, n);
                    baseColor = shadeStool(ms.y, p - pos, n_shaded);
                    handled = true;
                }
            }
            #endif

            #ifdef HAS_BOX
            if (!handled) {
                // POSIÇÃO ALINHADA COM A USADA EM sceneSDF (box z = H2_Z + 2.35)
                vec3 pos = vec3(RIGHT_IN_X - 1.4, 0.35, H2_Z + 2.35);
                vec2 mb = mapBox(p - pos);
                if (abs(mb.x) < 0.02) {
                    n_shaded = getBoxDetailNormal(p - pos, n);
                    baseColor = shadeBox(mb.y, p - pos, n_shaded);
                    handled = true;
                }
            }
            #endif
        }

        // fallback default material if still not handled
        if (!handled) {
            if (abs(p.y) < 0.15 || dot(n, vec3(0,1,0))>0.95) baseColor = vec3(0.45,0.35,0.22);
            else baseColor = vec3(0.8);
        }

        // lighting
        vec3 lightDir = normalize(vec3(0.0, 8.0, 5.0) - p);
        float diff = max(dot(n_shaded, lightDir), 0.0);
        color = baseColor * (0.2 + 0.8 * diff);

        // fog
        float fog = 1.0 - exp(-t * 0.03);
        color = mix(color, skyColor, clamp(fog, 0.0, 1.0));
    }

    color = pow(clamp(color, 0.0, 1.0), vec3(0.4545));
    FragColor = vec4(color, 1.0);
}
