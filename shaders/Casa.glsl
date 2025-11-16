#version 400 core

out vec4 FragColor;

uniform float iTime;
uniform vec3 iResolution;
uniform vec4 iMouse;
uniform vec3 iCameraPos;
uniform vec3 iCameraDir;

const int MAX_MARCHING_STEPS = 200;
const float MIN_DIST = 0.01;
const float MAX_DIST = 200.0;
const float EPSILON = 0.0005;

// --- basic SDF primitives ---
float sdBox(vec3 p, vec3 b) {
    vec3 q = abs(p) - b;
    return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0);
}

float sdPlane(vec3 p, vec3 n, float h) {
    // signed distance to plane with normal n and offset h
    return dot(p, n) + h;
}

// boolean ops (clearer names)
float opDifference(float a, float b) { return max(a, -b); }
float opUnion(float a, float b) { return min(a, b); }

// --- scene SDF ---
float sceneSDF(vec3 p) {
    // floor plane at y = 0
    float floorDist = sdPlane(p, vec3(0.0, 1.0, 0.0), 0.0);

    // outer walls: a big box centered vertically so floor sits at y=0
    vec3 houseSize = vec3(5.0, 2.5, 4.0); // half-sizes
    float walls = sdBox(p - vec3(0.0, 2.5, 0.0), houseSize);

    // hollow interior slightly smaller than walls
    float interior = sdBox(p - vec3(0.0, 2.5, 0.0), houseSize - vec3(0.2, 0.0, 0.2));
    walls = opDifference(walls, interior); // walls minus interior

    // remove a roof slab
    float roof = sdBox(p - vec3(0.0, 5.2, 0.0), vec3(6.0, 0.3, 5.0));
    walls = opDifference(walls, roof);

    // partition walls (examples)
    float wall1 = sdBox(p - vec3(-1.5, 2.5, 0.0), vec3(0.1, 2.5, 4.0));
    float door1 = sdBox(p - vec3(-1.5, 1.0, 1.0), vec3(0.15, 1.0, 0.4));
    wall1 = opDifference(wall1, door1);

    float wall2 = sdBox(p - vec3(-1.5, 2.5, -2.0), vec3(1.8, 2.5, 0.1));
    float door2 = sdBox(p - vec3(-2.5, 1.0, -2.0), vec3(0.4, 1.0, 0.15));
    wall2 = opDifference(wall2, door2);

    // windows
    float window1 = sdBox(p - vec3(4.8, 3.0, 2.0), vec3(0.15, 0.6, 0.8));
    float window2 = sdBox(p - vec3(-4.8, 3.0, 1.0), vec3(0.15, 0.6, 0.8));
    float window3 = sdBox(p - vec3(-2.5, 3.0, -3.8), vec3(0.6, 0.6, 0.15));
    walls = opDifference(walls, window1);
    walls = opDifference(walls, window2);
    walls = opDifference(walls, window3);

    // combine everything
    float scene = opUnion(floorDist, walls);
    scene = opUnion(scene, wall1);
    scene = opUnion(scene, wall2);

    return scene;
}

// --- raymarch ---
float rayMarch(vec3 ro, vec3 rd) {
    float t = MIN_DIST;
    for (int i = 0; i < MAX_MARCHING_STEPS; ++i) {
        vec3 p = ro + rd * t;
        float d = sceneSDF(p);
        if (d < EPSILON) return t;
        t += d;
        if (t >= MAX_DIST) break;
    }
    return MAX_DIST;
}

// robust normal via central differences / rotated sampling
vec3 calcNormal(vec3 p) {
    const float h = 0.0015;
    vec3 n;
    n.x = sceneSDF(vec3(p.x + h, p.y, p.z)) - sceneSDF(vec3(p.x - h, p.y, p.z));
    n.y = sceneSDF(vec3(p.x, p.y + h, p.z)) - sceneSDF(vec3(p.x, p.y - h, p.z));
    n.z = sceneSDF(vec3(p.x, p.y, p.z + h)) - sceneSDF(vec3(p.x, p.y, p.z - h));
    return normalize(n);
}

// soft shadow from Inigo's method
float calcSoftShadow(vec3 ro, vec3 rd, float mint, float tmax) {
    float res = 1.0;
    float t = mint;
    for (int i = 0; i < 32; ++i) {
        float h = sceneSDF(ro + rd * t);
        if (h < 0.0001) return 0.0;
        res = min(res, 8.0 * h / t);
        t += clamp(h, 0.01, 0.2);
        if (t > tmax) break;
    }
    return clamp(res, 0.0, 1.0);
}

// simple ambient occlusion
float calcAO(vec3 p, vec3 n) {
    float occ = 0.0;
    float sca = 1.0;
    for (int i = 1; i <= 5; ++i) {
        float h = 0.02 * float(i);
        float d = sceneSDF(p + n * h);
        occ += (h - d) * sca;
        sca *= 0.7;
    }
    return clamp(1.0 - occ, 0.0, 1.0);
}

void main() {
    // normalized pixel coordinates (keep vertical aspect)
    vec2 uv = (gl_FragCoord.xy - 0.5 * iResolution.xy) / iResolution.y;

    // camera basis from provided uniforms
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

        // simple lighting
        vec3 lightPos = vec3(0.0, 8.0, 5.0);
        vec3 L = normalize(lightPos - p);
        float diff = max(dot(n, L), 0.0);

        // soft shadow
        float shadow = calcSoftShadow(p + n * EPSILON * 2.0, L, 0.01, 20.0);

        // AO
        float ao = calcAO(p, n);

        // base color selection (floor vs walls)
        vec3 baseColor = vec3(0.8, 0.8, 0.7); // walls - beige
        // detect floor by Y position (close to 0) OR by normal pointing up
        if (abs(p.y) < 0.15 || dot(n, vec3(0.0, 1.0, 0.0)) > 0.95) {
            baseColor = vec3(0.45, 0.35, 0.22); // wood floor
        }

        // final color
        vec3 lit = baseColor * (0.2 + 0.8 * diff * shadow);
        lit *= ao;

        // subtle rim lighting
        float rim = pow(max(0.0, 1.0 - dot(-rd, n)), 2.0) * 0.08;
        color = lit + rim;

        // fog
        float fogAmount = 1.0 - exp(-t * 0.03);
        color = mix(color, skyColor, clamp(fogAmount, 0.0, 1.0));
    }

    // gamma
    color = pow(clamp(color, 0.0, 1.0), vec3(0.4545));
    FragColor = vec4(color, 1.0);
}