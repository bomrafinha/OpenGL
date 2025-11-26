#define HAS_SCENE_HOUSE 1

 
float sdBox(vec3 p, vec3 b);
float sdPlane(vec3 p, vec3 n, float h);
float opSubtract(float a, float b);
float opUnion(float a, float b);

 
const float ADJUST_DOORV1_Z = -0.15;       

 
const float PLAN_W = 6.89;        
const float PLAN_D = 6.89;        
const float WALL_T  = 0.14;       
const float FLOOR_Y = 0.0;
const float CEIL_H  = 3.0;        
const float HALF_H  = CEIL_H * 0.5;
const vec3 OUTER_HALF = vec3(PLAN_W * 0.5, HALF_H, PLAN_D * 0.5);

 
const float LEFT_IN_X = -OUTER_HALF.x + WALL_T;
const float RIGHT_IN_X = OUTER_HALF.x - WALL_T;
const float TOP_IN_Z = OUTER_HALF.z - WALL_T;
const float BOTTOM_IN_Z = -OUTER_HALF.z + WALL_T;

 
const float H1_Z = OUTER_HALF.z - WALL_T - 3.16 - (WALL_T * 0.5);  
const float H2_Z = -OUTER_HALF.z + WALL_T + 3.00 + (WALL_T * 0.5);  
const float V1_X = -OUTER_HALF.x + WALL_T + 2.56 + (WALL_T * 0.5);  
const float V2_X = V1_X + (WALL_T * 0.5) + 1.21 + (WALL_T * 0.5);      
const float V3_X = -OUTER_HALF.x + WALL_T + 3.16 + (WALL_T * 0.5);  

 
const float DOOR_H = 2.10;               
const float DOOR_HALF_Y = DOOR_H * 0.5;
const float DOOR_BASE_Y = FLOOR_Y;
const float DOOR_CENTER_PL_Y = (DOOR_BASE_Y + DOOR_HALF_Y) - (FLOOR_Y + HALF_H);
 

const float WIN_SILL = 1.0;              
const float WIN_H = 1.21;
const float WIN_HALF_Y = WIN_H * 0.5;
const float WIN_CENTER_PL_Y = (WIN_SILL + WIN_HALF_Y) - (FLOOR_Y + HALF_H);

 
float thinWallLocal(vec3 pl, vec3 center, vec3 halfExt) {
    return sdBox(pl - center, halfExt);
}
float boxHoleLocal(vec3 pl, vec3 center, vec3 halfSize) {
    return sdBox(pl - center, halfSize);
}

 
float sceneSDF_house(vec3 p) {
     
    vec3 pl = p - vec3(0.0, HALF_H, 0.0);

     
    float floorDist = sdPlane(p, vec3(0.0,1.0,0.0), -FLOOR_Y);

     
     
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

     
     
    float doorX = V3_X + (WALL_T * 0.5) + 0.40;
    float frontDoor = boxHoleLocal(pl, vec3(doorX, DOOR_CENTER_PL_Y, frontCenter.z), vec3(0.40, DOOR_HALF_Y, WALL_T * 0.6));

     
    float winSalaX = RIGHT_IN_X - 0.45 - 0.755;
    float frontWin = boxHoleLocal(pl, vec3(winSalaX, WIN_CENTER_PL_Y, frontCenter.z), vec3(0.755, WIN_HALF_Y, WALL_T * 0.6));

     
    float winDorm1Z = (BOTTOM_IN_Z + H1_Z) * 0.5;
    float leftWin = boxHoleLocal(pl, vec3(leftCenter.x, WIN_CENTER_PL_Y, winDorm1Z), vec3(WALL_T * 0.6, WIN_HALF_Y, 0.755));

     
    float winCozZ = (H2_Z + TOP_IN_Z) * 0.5;
    float rightWin = boxHoleLocal(pl, vec3(rightCenter.x, WIN_CENTER_PL_Y, winCozZ), vec3(WALL_T * 0.6, WIN_HALF_Y, 0.40));

     
    float winDorm2X = (LEFT_IN_X + V1_X) * 0.5;
    float backWin1 = boxHoleLocal(pl, vec3(winDorm2X, WIN_CENTER_PL_Y, backCenter.z), vec3(0.605, WIN_HALF_Y, WALL_T * 0.6));

     
    float bathWinY = (1.60 + 0.305) - HALF_H;
    float winBanhoX = (V1_X + V2_X) * 0.5;
    float backWin2 = boxHoleLocal(pl, vec3(winBanhoX, bathWinY, backCenter.z), vec3(0.305, 0.305, WALL_T * 0.6));

    outerWalls = opSubtract(outerWalls, frontDoor);
    outerWalls = opSubtract(outerWalls, frontWin);
    outerWalls = opSubtract(outerWalls, leftWin);
    outerWalls = opSubtract(outerWalls, rightWin);
    outerWalls = opSubtract(outerWalls, backWin1);
    outerWalls = opSubtract(outerWalls, backWin2);

     

     
    float h1_centerX = (LEFT_IN_X + V3_X) * 0.5;
    float h1_halfW = (V3_X - LEFT_IN_X) * 0.5;
    float wallH1 = thinWallLocal(pl, vec3(h1_centerX, 0.0, H1_Z), vec3(h1_halfW + 0.07, OUTER_HALF.y, WALL_T * 0.5));

     
    float h2_centerX = (V2_X + RIGHT_IN_X) * 0.5;
    float h2_halfW = (RIGHT_IN_X - V2_X) * 0.5;
    float wallH2 = thinWallLocal(pl, vec3(h2_centerX, 0.0, H2_Z), vec3(h2_halfW + 0.07, OUTER_HALF.y, WALL_T * 0.5));

     
    float v1_centerZ = (H1_Z + TOP_IN_Z) * 0.5;
    float v1_halfD = (TOP_IN_Z - H1_Z) * 0.5;
    float wallV1 = thinWallLocal(pl, vec3(V1_X - 0.25, 0.0, v1_centerZ), vec3(WALL_T * 0.5, OUTER_HALF.y, v1_halfD));

 
    float v2_centerZ = (H2_Z + TOP_IN_Z) * 0.5;
    float v2_halfD = (TOP_IN_Z - H2_Z) * 0.5;
    float wallV2 = thinWallLocal(pl, vec3(V2_X, 0.0, v2_centerZ), vec3(WALL_T * 0.5, OUTER_HALF.y, v2_halfD));

     
    float v3_centerZ = (BOTTOM_IN_Z + H1_Z) * 0.5;
    float v3_halfD = (H1_Z - BOTTOM_IN_Z) * 0.5;
    float wallV3 = thinWallLocal(pl, vec3(V3_X, 0.0, v3_centerZ), vec3(WALL_T * 0.5, OUTER_HALF.y, v3_halfD));

     
    float doorH1_X = V3_X - (WALL_T * 0.5) - 0.35;
    float doorH1 = boxHoleLocal(pl, vec3(doorH1_X, DOOR_CENTER_PL_Y, H1_Z), vec3(0.35, DOOR_HALF_Y, WALL_T * 0.6));

    float doorH2_X = V2_X + (WALL_T * 0.5) + 0.35;
    float doorH2 = boxHoleLocal(pl, vec3(doorH2_X, DOOR_CENTER_PL_Y, H2_Z), vec3(0.35, DOOR_HALF_Y, WALL_T * 0.6));

    float doorV1_Z = H1_Z + (WALL_T * 0.5) + 0.5;
    float doorV1_centerZ = doorV1_Z + ADJUST_DOORV1_Z;
    float doorV1 = boxHoleLocal(pl, vec3(V1_X - 0.25, DOOR_CENTER_PL_Y, doorV1_centerZ), vec3(WALL_T * 0.6, DOOR_HALF_Y, 0.5));

    float doorV2_Z = H2_Z + (WALL_T * 0.5) + 0.35;
    float doorV2 = boxHoleLocal(pl, vec3(V2_X, DOOR_CENTER_PL_Y, doorV2_Z), vec3(WALL_T * 0.6, DOOR_HALF_Y, 0.35));

     
    wallH1 = opSubtract(wallH1, doorH1);
     
    wallV1 = opSubtract(wallV1, doorV1);
    wallV2 = opSubtract(wallV2, doorV2);

     
     
    float bathMinX = V1_X - WALL_T * 0.5;
    float bathMaxX = V2_X + WALL_T * 0.5;
    float bathMinZ = H1_Z;
    float bathMaxZ = TOP_IN_Z;

     
    vec3 bathWall1Center = vec3(V1_X, 0.0, (bathMinZ + bathMaxZ) * 0.5 + (0.25));
    vec3 bathWall1Half   = vec3(WALL_T * 0.0, OUTER_HALF.y, (bathMaxZ - bathMinZ) * 0.5);

     
    vec3 bathWall2Center = vec3(((bathMinX + bathMaxX) * 0.5) - 0.25, 0.0, bathMaxZ - WALL_T * 0.5 + (-0.25));
    vec3 bathWall2Half   = vec3(((bathMaxX - bathMinX) * 0.5) + 0.00, OUTER_HALF.y, WALL_T * 0.5);

    float bw2 = thinWallLocal(pl, bathWall2Center * (0.5), bathWall2Half);

     
    vec3 bw2Center = bathWall2Center * 0.5;

     
    vec3 bw2DoorHalf = vec3(0.35, DOOR_HALF_Y, WALL_T * 0.6);
    vec3 bw2DoorCenter = vec3(bw2Center.x + 0.25, DOOR_CENTER_PL_Y, bw2Center.z);

     
    float bw2Door = boxHoleLocal(pl, bw2DoorCenter, bw2DoorHalf);
    bw2 = opSubtract(bw2, bw2Door);


     
    float interior = opUnion(opUnion(wallH1, wallH2), opUnion(opUnion(wallV1, wallV2), wallV3));
    interior = opUnion(interior, bw2);

     
    float walls = opUnion(outerWalls, interior);

     
    float scene = opUnion(floorDist, walls);
    return scene;
}
