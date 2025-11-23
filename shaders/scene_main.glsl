// scene_main.glsl (pequena alteração: usa houseIsFloor quando mapHouse não reivindica)
// Substitua apenas este arquivo no seu projeto (ou cole o bloco de decisão no main).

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
bool houseIsFloor(vec3 p);           // NEW exported helper
#endif

#ifdef HAS_BOX
float sceneSDF_box(vec3 p);
#ifdef HAS_BOX_SHADE
vec3 shadeBox(float matId, vec3 p, vec3 n);
#endif
#endif

#ifdef HAS_BARREL
float sceneSDF_barrel(vec3 p);
#ifdef HAS_BARREL_SHADE
vec3 shadeBarrel(float matId, vec3 p, vec3 n);
#endif
#endif

// sceneSDF (legacy combine) used for raymarch stepping (keeps instance offsets)
float sceneSDF(vec3 p) {
    float d = 1e9;
    #ifdef HAS_SCENE_HOUSE
    d = min(d, sceneSDF_house(p));
    #endif
    #ifdef HAS_BOX
    d = min(d, sceneSDF_box(p - vec3(-2.0, 0.5, -1.0)));
    d = min(d, sceneSDF_box(p - vec3( 2.0, 0.5,  1.0)));
    #endif
    #ifdef HAS_BARREL
    d = min(d, sceneSDF_barrel(p - vec3(1.5, 0.0, -2.0)));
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

        #ifdef HAS_SCENE_HOUSE
        {
            vec2 mh = mapHouse(p); // (dWalls, matId)
            float dWalls = mh.x;
            float matId = mh.y;
            if (dWalls < 0.02) {
                n_shaded = getHouseDetailNormal(p, n);
                baseColor = shadeHouse(matId, p, n_shaded);
                handled = true;
            }
        }
        #endif

        // if not walls, check for house floor explicitly
        #ifdef HAS_SCENE_HOUSE
        if (!handled) {
            if (houseIsFloor(p)) {
                n_shaded = getHouseDetailNormal(p, n);
                baseColor = shadeHouse(0.0, p, n_shaded); // matId not needed for floor
                handled = true;
            }
        }
        #endif

        // other modules (boxes, barrel) with instance offsets
        if (!handled) {
            #ifdef HAS_BOX
            float db1 = sceneSDF_box(p - vec3(-2.0, 0.5, -1.0));
            if (abs(db1) < 0.02) {
                #ifdef HAS_BOX_SHADE
                baseColor = shadeBox(0.0, p - vec3(-2.0, 0.5, -1.0), n);
                #else
                baseColor = vec3(0.8);
                #endif
                handled = true;
            }
            float db2 = sceneSDF_box(p - vec3(2.0, 0.5, 1.0));
            if (!handled && abs(db2) < 0.02) {
                #ifdef HAS_BOX_SHADE
                baseColor = shadeBox(0.0, p - vec3(2.0, 0.5, 1.0), n);
                #else
                baseColor = vec3(0.8);
                #endif
                handled = true;
            }
            #endif

            #ifdef HAS_BARREL
            if (!handled) {
                float db = sceneSDF_barrel(p - vec3(1.5, 0.0, -2.0));
                if (abs(db) < 0.02) {
                    #ifdef HAS_BARREL_SHADE
                    baseColor = shadeBarrel(0.0, p - vec3(1.5, 0.0, -2.0), n);
                    #else
                    baseColor = vec3(0.8);
                    #endif
                    handled = true;
                }
            }
            #endif
        }

        if (!handled) {
            if (abs(p.y) < 0.15 || dot(n, vec3(0,1,0))>0.95) baseColor = vec3(0.45,0.35,0.22);
            else baseColor = vec3(0.8);
        }

        vec3 lightDir = normalize(vec3(0.0, 8.0, 5.0) - p);
        float diff = max(dot(n_shaded, lightDir), 0.0);
        color = baseColor * (0.2 + 0.8 * diff);

        float fog = 1.0 - exp(-t * 0.03);
        color = mix(color, skyColor, clamp(fog, 0.0, 1.0));
    }

    color = pow(clamp(color, 0.0, 1.0), vec3(0.4545));
    FragColor = vec4(color, 1.0);
}


