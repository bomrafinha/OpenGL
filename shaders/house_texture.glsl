// house_texture.glsl (adicionada função houseIsFloor)
// Substitua este arquivo no seu projeto. Não altera geometria.

precision highp float;

// UNIFORMS (opcionais)
uniform sampler2D u_tex_wall;
uniform sampler2D u_tex_floor;
uniform int u_useTexWall;
uniform int u_useTexFloor;
uniform float u_scale_wall;
uniform float u_scale_floor;

// triplanar sampler
vec3 triplanarSample(sampler2D tex, vec3 p, vec3 n, float scale) {
    vec3 a = texture(tex, p.yz * scale).rgb;
    vec3 b = texture(tex, p.xz * scale).rgb;
    vec3 c = texture(tex, p.xy * scale).rgb;
    vec3 w = abs(n);
    w /= (w.x + w.y + w.z + 1e-6);
    return a * w.x + b * w.y + c * w.z;
}
float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// procedural masonry helpers (per-UV) and triplanar blend
vec3 procMasonryUV(vec2 uv, float tileW, float tileH) {
    float row = floor(uv.y / tileH);
    float offset = mod(row, 2.0) * 0.5 * tileW;
    vec2 local = vec2(uv.x + offset, uv.y);
    vec2 id = floor(vec2(local.x / tileW, local.y / tileH));
    vec2 f = fract(vec2(local.x / tileW, local.y / tileH));
    float grout = 0.08;
    float mask = step(grout, f.x) * step(grout, f.y) * step(grout, 1.0 - f.x) * step(grout, 1.0 - f.y);
    float v = hash21(id);
    vec3 brickA = vec3(0.72, 0.28, 0.20);
    vec3 brickB = vec3(0.58, 0.20, 0.18);
    vec3 brick = mix(brickA, brickB, fract(v * 2.3));
    vec3 groutCol = vec3(0.78, 0.78, 0.78);
    float n = hash21(id + 0.5) * 0.06;
    brick += n;
    return mix(groutCol, brick, mask);
}
vec3 procMasonryTriplanar(vec3 p, vec3 n, float tileW, float tileH) {
    vec2 ux = p.yz;
    vec2 uy = p.xz;
    vec2 uz = p.xy;
    vec3 a = procMasonryUV(ux, tileW, tileH);
    vec3 b = procMasonryUV(uy, tileW, tileH);
    vec3 c = procMasonryUV(uz, tileW, tileH);
    vec3 w = abs(n);
    w /= (w.x + w.y + w.z + 1e-6);
    return a * w.x + b * w.y + c * w.z;
}
vec3 procPorcelanatoTriplanar(vec3 p, vec3 n, float tileSize) {
    vec3 groutCol = vec3(0.68, 0.68, 0.68);
    float groutW = 0.03;

    vec2 ux = p.yz / tileSize;
    vec2 uy = p.xz / tileSize;
    vec2 uz = p.xy / tileSize;

    vec2 idx = floor(ux); vec2 idy = floor(uy); vec2 idz = floor(uz);
    float nx = hash21(idx) * 0.06;
    float ny = hash21(idy) * 0.06;
    float nz = hash21(idz) * 0.06;

    // Cor da face do azulejo
    vec3 tileX = vec3(0.92 + nx*0.1, 0.92 + nx*0.06, 0.92 + nx*0.06);
    vec3 tileY = vec3(0.92 + ny*0.1, 0.92 + ny*0.06, 0.92 + ny*0.06);
    vec3 tileZ = vec3(0.92 + nz*0.1, 0.92 + nz*0.06, 0.92 + nz*0.06);

    // Máscara e blend para o plano YZ
    vec2 fx = fract(ux);
    float maskX = step(groutW, fx.x) * step(groutW, fx.y) * step(groutW, 1.0 - fx.x) * step(groutW, 1.0 - fx.y);
    vec3 a = mix(groutCol, tileX, maskX);

    // Máscara e blend para o plano XZ
    vec2 fy = fract(uy);
    float maskY = step(groutW, fy.x) * step(groutW, fy.y) * step(groutW, 1.0 - fy.x) * step(groutW, 1.0 - fy.y);
    vec3 b = mix(groutCol, tileY, maskY);

    // Máscara e blend para o plano XY
    vec2 fz = fract(uz);
    float maskZ = step(groutW, fz.x) * step(groutW, fz.y) * step(groutW, 1.0 - fz.x) * step(groutW, 1.0 - fz.y);
    vec3 c = mix(groutCol, tileZ, maskZ);

    vec3 w = abs(n);
    w /= (w.x + w.y + w.z + 1e-6);
    return a * w.x + b * w.y + c * w.z;
}

// ---------- Dependências assumidas do house_module.glsl ----------
/*
 * const float HALF_H, OUTER_HALF.x/.z, WALL_T, FLOOR_Y;
 * const float LEFT_IN_X, RIGHT_IN_X, TOP_IN_Z, BOTTOM_IN_Z;
 * const float V1_X, V2_X, V3_X, H1_Z, H2_Z;
 * float thinWallLocal(vec3 pl, vec3 center, vec3 halfExt);
 * float boxHoleLocal(vec3 pl, vec3 center, vec3 halfSize);
 * float sceneSDF_house(vec3 p);
 */

// local distance helpers (ignore floor plane)
float distWallFront_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    vec3 frontCenter = vec3(0.0, 0.0, -OUTER_HALF.z + WALL_T * 0.5);
    vec3 frontHalf   = vec3(OUTER_HALF.x, OUTER_HALF.y, WALL_T * 0.5);
    return abs(thinWallLocal(pl, frontCenter, frontHalf));
}
float distWallBack_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    vec3 backCenter  = vec3(0.0, 0.0, OUTER_HALF.z - WALL_T * 0.5);
    vec3 backHalf    = vec3(OUTER_HALF.x, OUTER_HALF.y, WALL_T * 0.5);
    return abs(thinWallLocal(pl, backCenter, backHalf));
}
float distWallRight_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    vec3 rightCenter = vec3(OUTER_HALF.x - WALL_T * 0.5, 0.0, 0.0);
    vec3 rightHalf   = vec3(WALL_T * 0.5, OUTER_HALF.y, OUTER_HALF.z);
    return abs(thinWallLocal(pl, rightCenter, rightHalf));
}
float distWallLeft_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    vec3 leftCenter  = vec3(-OUTER_HALF.x + WALL_T * 0.5, 0.0, 0.0);
    vec3 leftHalf    = vec3(WALL_T * 0.5, OUTER_HALF.y, OUTER_HALF.z);
    return abs(thinWallLocal(pl, leftCenter, leftHalf));
}
float distWallH1_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    float h1_centerX = (LEFT_IN_X + V3_X) * 0.5;
    float h1_halfW = (V3_X - LEFT_IN_X) * 0.5 + 0.07;
    return abs(thinWallLocal(pl, vec3(h1_centerX, 0.0, H1_Z), vec3(h1_halfW, OUTER_HALF.y, WALL_T * 0.5)));
}
float distWallH2_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    float h2_centerX = (V2_X + RIGHT_IN_X) * 0.5;
    float h2_halfW = (RIGHT_IN_X - V2_X) * 0.5 + 0.07;
    return abs(thinWallLocal(pl, vec3(h2_centerX, 0.0, H2_Z), vec3(h2_halfW, OUTER_HALF.y, WALL_T * 0.5)));
}
float distWallV1_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    float v1_centerZ = (H1_Z + TOP_IN_Z) * 0.5;
    float v1_halfD = (TOP_IN_Z - H1_Z) * 0.5;
    return abs(thinWallLocal(pl, vec3(V1_X - 0.25, 0.0, v1_centerZ), vec3(WALL_T * 0.5, OUTER_HALF.y, v1_halfD)));
}
float distWallV2_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    float v2_centerZ = (H2_Z + TOP_IN_Z) * 0.5;
    float v2_halfD = (TOP_IN_Z - H2_Z) * 0.5;
    return abs(thinWallLocal(pl, vec3(V2_X, 0.0, v2_centerZ), vec3(WALL_T * 0.5, OUTER_HALF.y, v2_halfD)));
}
float distWallV3_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    float v3_centerZ = (BOTTOM_IN_Z + H1_Z) * 0.5;
    float v3_halfD = (H1_Z - BOTTOM_IN_Z) * 0.5;
    return abs(thinWallLocal(pl, vec3(V3_X, 0.0, v3_centerZ), vec3(WALL_T * 0.5, OUTER_HALF.y, v3_halfD)));
}
float distExtraBathWall_local(vec3 p) {
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);
    float bathMinX = V1_X - WALL_T * 0.5;
    float bathMaxX = V2_X + WALL_T * 0.5;
    float bathMinZ = H1_Z;
    float bathMaxZ = TOP_IN_Z;

    vec3 bathWall1Center = vec3(V1_X, 0.0, (bathMinZ + bathMaxZ) * 0.5 + (0.25));
    vec3 bathWall1Half   = vec3(0.01, OUTER_HALF.y, (bathMaxZ - bathMinZ) * 0.5);
    float bw1 = abs(thinWallLocal(pl, bathWall1Center, bathWall1Half));

    vec3 bathWall2Center = vec3(((bathMinX + bathMaxX) * 0.5) - 0.25, 0.0, bathMaxZ - WALL_T * 0.5 + (-0.25));
    vec3 bathWall2Half   = vec3(((bathMaxX - bathMinX) * 0.5) + 0.00, OUTER_HALF.y, WALL_T * 0.5);
    float bw2 = abs(thinWallLocal(pl, bathWall2Center * 0.5, bathWall2Half));

    return min(bw1, bw2);
}

// pointInsideHouseRect_world (world-space rectangle)
bool pointInsideHouseRect_world(vec3 p) {
    float minX = -OUTER_HALF.x + WALL_T;
    float maxX =  OUTER_HALF.x - WALL_T;
    float minZ = -OUTER_HALF.z + WALL_T;
    float maxZ =  OUTER_HALF.z - WALL_T;
    float eps = 0.02;
    if (p.x < (minX + eps)) return false;
    if (p.x > (maxX - eps)) return false;
    if (p.z < (minZ + eps)) return false;
    if (p.z > (maxZ - eps)) return false;
    return true;
}

// mapHouse: distance to walls only (ignores floor)
vec2 mapHouse(vec3 p) {
    float best = 1e9;
    float id = 0.0;
    float d;
    d = distWallFront_local(p); if (d < best) { best = d; id = 1.0; }
    d = distWallBack_local(p);  if (d < best) { best = d; id = 2.0; }
    d = distWallLeft_local(p);  if (d < best) { best = d; id = 3.0; }
    d = distWallRight_local(p); if (d < best) { best = d; id = 4.0; }
    d = distWallH1_local(p);    if (d < best) { best = d; id = 5.0; }
    d = distWallH2_local(p);    if (d < best) { best = d; id = 6.0; }
    d = distWallV1_local(p);    if (d < best) { best = d; id = 7.0; }
    d = distWallV2_local(p);    if (d < best) { best = d; id = 8.0; }
    d = distWallV3_local(p);    if (d < best) { best = d; id = 9.0; }
    d = distExtraBathWall_local(p); if (d < best) { best = d; id = 11.0; }
    return vec2(best, id);
}

// houseIsFloor(p): explicit test used by main to decide floor shading
bool houseIsFloor(vec3 p) {
    // direct world-space plane distance (robust)
    float dPlane = abs(p.y - FLOOR_Y);
    if (dPlane > 0.09) return false;   // slightly larger tolerance
        // and within interior rect
        return pointInsideHouseRect_world(p);
}

// shadeHouse(matId, p, n) -> albedo
vec3 shadeHouse(float matId, vec3 p, vec3 n) {
    // use explicit plane test inside as well (defensive)
    float dPlane = abs(p.y - FLOOR_Y);
    if (dPlane < 0.09 && pointInsideHouseRect_world(p)) {
        if (u_useTexFloor == 1) return triplanarSample(u_tex_floor, p, n, max(0.001, u_scale_floor));
        return procPorcelanatoTriplanar(p, n, 0.60);
    }
    if (u_useTexWall == 1) return triplanarSample(u_tex_wall, p, n, max(0.001, u_scale_wall));
    return procMasonryTriplanar(p, n, 0.24, 0.07);
}

// small bump normal
vec3 getHouseDetailNormal(vec3 p, vec3 n) {
    float bump = 0.02;
    float h = hash21(p.xz * 10.0);
    vec3 t = normalize(vec3(n.z, n.x, -n.y));
    vec3 b = normalize(cross(n, t));
    vec3 pert = n + (t * (h - 0.5) + b * (h - 0.5)) * bump;
    return normalize(pert);
}
