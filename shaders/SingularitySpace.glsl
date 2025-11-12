#version 400

#ifdef GL_ES
    precision mediump float;
#endif

uniform vec3      iResolution;              // viewport resolution (in pixels)
uniform float     iTime;                    // shader playback time (in seconds)

uniform sampler2D iChannel0;

layout(location = 0) out vec4 fragColor;


// Começa aqui

//#define DEBUG_CULLING
//#define DEBUG_LOOP
//#define DEBUG_LIST
#define EFFECT

#define FOV 0.5
#define ENTITY_MAX 5000
#define MARCH_STEP 100
#define MARCH_DISTANCE 20.0

#define SINGULARITY_RADIUS 6.667

#define QUATER 0.7853981633974483
#define HALF 1.5707963267948966
#define PI 3.141592653589793
#define CIRCLE 6.283185307179586

#define TS max( 1.0, sqrt( (iResolution.x * iResolution.y * 4.0) / float(ENTITY_MAX) ) )
#define TileSize (TS - mod(TS, 2.0))
#define listResolution (iResolution.xy - mod( iResolution.xy, vec2(TileSize) ))
#define EntityCount int(min( float(ENTITY_MAX), (listResolution.x / TileSize) * (listResolution.y / TileSize) * 4.0 ))

#define hasInResolution(pos,rez) all(bvec2(all(greaterThanEqual(ivec2(pos),ivec2(0.0))),bvec2(all(lessThan(ivec2(pos),ivec2(rez))))))

struct Camera {
	vec3 position;
	vec2 direction;//pitch yaw
	float fov;

};

struct Entity {
	vec3 position;
    float rotate;
    float radius;
    
};
    
struct Singularity
{
   	vec3 position;
    float radius;
    float force;
    
};
struct Project {
    vec2 uv;
    float radius;
    
};

const vec2 checkerOffset[4] = vec2[4](
	vec2( 0, 0),
    vec2(-1, 0),
    vec2( 0, 1),
    vec2( 0,-1)
);

vec2 getAspect ( const in vec2 resolution )
{
    return resolution.xy / min( resolution.x, resolution.y );
    
}

float getFrameTime ( const in float delta )
{
  	return delta * 100.0 / 2.0;
    
}

float hash ( const in float p )
{
    return (fract( sin( p ) * CIRCLE ) - 0.5) / 0.5;
    
}
  
float hashAbs ( const in float p )
{
    return fract( sin( p ) * CIRCLE );
    
}

float modI ( const in float a, const in float b )
{
    float m = a - floor( (a + 0.5) / b ) * b;
    
    return floor( m + 0.5 );
    
}

float atan2 ( const in float y, const in float x )
{
    return x == 0.0 ? sign( y ) * PI / 2.0 : atan( y, x );
    
}

vec3 rotate ( const vec3 pos, const vec3 axis, const float theta )
{
    vec3 a = normalize( axis );
    
    vec3 v = cross( pos, a );
    vec3 u = cross( a, v );
    
    return u * cos( theta ) + v * sin( theta ) + a * dot( pos, a );   
    
}

vec2 restoreCheckerCoord ( const in vec2 coord )
{
	return vec2(floor(coord.x) * 2.0 + mod( coord.y, 2.0 ), coord.y);

}

vec2 calcCheckerCoord ( const in vec2 coord, const in vec2 rez )
{
	return restoreCheckerCoord( coord ) / vec2(rez.x * 2.0, rez.y);

}

vec4 getCheckerPixel ( const in sampler2D tex, const in vec2 coord, const in vec2 rez, inout float div )
{
	if (!hasInResolution( coord, rez ))
	{
		return vec4(0.0);

	}

	div++;

    ivec2 cd = ivec2(coord * vec2(0.5, 1.0));

	return texelFetch( tex, cd, 0 );

}

vec4 restoreCheckerboardBuffer ( const in sampler2D tex, const in vec2 coord, const in vec2 rez )
{
	vec4 color = vec4(0.0);
	float div = 0.0;

	float ch = step( mod( coord.x + coord.y, 2.0 ), 0.5 );

	color += getCheckerPixel( tex, coord + vec2(1, 0) * ch, rez, div );
	color += getCheckerPixel( tex, coord + vec2(0, 1) * ch, rez, div );
	color += getCheckerPixel( tex, coord - vec2(1, 0) * ch, rez, div );
	color += getCheckerPixel( tex, coord - vec2(0, 1) * ch, rez, div );

	return color / div;
	
}

//Copy to https://www.shadertoy.com/view/MdlGz4
vec3 yawPitchToDirection ( const in vec2 dir, const in vec2 uv , const in float fov )
{
	float xCos = cos( dir.x );
	float xSin = sin( dir.x );
	float yCos = cos( dir.y );
	float ySin = sin( dir.y );
	
	float gggxd = uv.x - 0.5;
	float ggyd = uv.y - 0.5;
	float ggzd = fov;
	
	float gggzd = ggzd * yCos + ggyd * ySin;
	
	return normalize( vec3(
		gggzd * xCos - gggxd * xSin,
		ggyd * yCos - ggzd * ySin,
		gggxd * xCos + gggzd * xSin
		
	) );

}

//Copy to https://www.shadertoy.com/view/MscSRr
Project projectSphere ( const in vec3 rdX, const in vec3 rdY, const in vec3 rdZ, const in vec3 ro, const in vec3 so, const in float sr, const in float fov )
{
	vec3 vel = so - ro;

	float cx = dot( vel, rdX );
	float cy = dot( vel, rdY );
	float cz = dot( vel, rdZ );
	
	float dz = dot( vel, rdZ );

    return Project(
		vec2(
            (cx / cz),
			(cy / cz)
            
        ) * fov,
		(sr * distance(vec2(1.0), vec2(0.0)) / dz) * fov
		
	);

}

Camera createCamera ( const in vec4 mouse, const in float time )
{
    float t = time / 10.0;
    vec3 pos = vec3((MARCH_DISTANCE / 2.0) + (MARCH_DISTANCE / 4.0) * sin( t ), MARCH_DISTANCE / 4.0, (MARCH_DISTANCE / 2.0) + (MARCH_DISTANCE / 4.0) * cos( t ));
    vec2 dir = vec2( atan2( pos.z - (MARCH_DISTANCE / 2.0), pos.x - (MARCH_DISTANCE / 2.0) ), -HALF - QUATER + 0.1);
    
    return Camera( pos, dir, FOV );
    
}

Entity getEntity ( const in sampler2D buffer, const in int index, const in int length, const in vec2 resolution )
{
    int i = length + index + 1;
    vec4 entity = texelFetch( buffer, ivec2(modI( float(i), resolution.x ), floor( float(i) / resolution.x )), 0  );
    vec3 pos = entity.rgb;
    float rotate = entity.a;
    float scale = 0.325 + hashAbs( float(index) * 0.87965 * float(index) ) * 0.125;

    if (pos.x == 0.0 && pos.y == 0.0 && pos.z == 0.0)
    {
        pos = vec3(
            hashAbs( float(index) * 0.012345 ) * MARCH_DISTANCE,
           	hashAbs( float(index) * 0.023154 ) * MARCH_DISTANCE,
            hashAbs( float(index) * 0.035312 ) * MARCH_DISTANCE

        );
        
        rotate = hashAbs( float(index) * 0.045131 );

    }
    
    pos = mod( pos, vec3(MARCH_DISTANCE) );
    
    return Entity( pos, rotate, scale );
    
}

Singularity getSingularity ( const in float time )
{
    float speed = 2.0;
    float radius = SINGULARITY_RADIUS;
    
    int index = int(floor( time / speed ));
    
   	vec3 pos = vec3(
        radius / 2.0 + hashAbs( float(index + 5) * 0.151 ) * (MARCH_DISTANCE - radius),
        radius / 2.0 + hashAbs( float(index + 5) * 0.781 ) * (MARCH_DISTANCE - radius),
        radius / 2.0 + hashAbs( float(index + 5) * 0.914 ) * (MARCH_DISTANCE - radius)
    
    );
    
    float force = cos( mod( time, speed ) / speed * PI );
    
    radius *= max( 0.0, sin( force * PI / 2.0 ) );
    
    return Singularity( pos, radius, force );
    
}


float calcUV ( const in vec2 uv, const in float m )
{	
	float vig = (0.0 + 1.0 * 16.0 * uv.x * uv.y * (1.0 - uv.x) * (1.0 - uv.y));
	
	return max( m, 1.0 - pow( vig, 0.175 ) );

}

vec2 getDistortion ( const in vec2 coord )
{
   	return restoreCheckerboardBuffer( iChannel0, coord, iResolution.xy ).ba;
    
}

float getDepth ( const in vec2 coord )
{
    return restoreCheckerboardBuffer( iChannel0, coord, iResolution.xy ).g;
    
}

vec3 getColor ( const in vec2 coord )
{
    float col = restoreCheckerboardBuffer( iChannel0, coord, iResolution.xy ).r;
    
    return vec3(col / 1.5, col / 1.75, col);
    
}

vec3 blur ( const in int count, const in float radius, const in float force, const in vec2 uv )
{

    float f = float(count);
	
    vec3 color = vec3(0.0);
	float totalw = 0.0;
	
	for (int x = 0; x < count; x++)
	{
		vec2 p = uv;
		float fi1 = float(x) / f;
		float dir = fi1 * CIRCLE;

		p += vec2(sin( dir ), cos( dir )) * radius;
        color += getColor( p * iResolution.xy ) * force;
        totalw += 1.0;

	}

	return totalw > 0.0 ? color / totalw : color;

}

void main()
{

    vec2 resolution = iResolution.xy;
    vec2 coord = gl_FragCoord.xy;
    
    vec2 uv = coord.xy / resolution.xy;
    
    vec2 distortion = getDistortion( uv * resolution.xy );
        
    #ifdef EFFECT
        float vig = calcUV( uv, 0.125 );
        vec2 u = uv;

        u.xy += distortion * 0.05;

        vec3 color = getColor( u * resolution.xy );

    	color = blur( 15, max( 0.0125 * vig, max( 0.0125 * getDepth( uv * resolution.xy ), 0.01 * max( distortion.x, distortion.y ) ) ), 1.0, u );
    #else
        vec3 color = getColor( uv * resolution.xy );
    
    #endif
    
    if (distortion.x != 0.0 || distortion.y != 0.0)
    {
        Singularity singularity = getSingularity(iTime);

        color += (1.0 - singularity.radius / SINGULARITY_RADIUS) * vec3(0.75, 0.75, 1.0);
    }

    #ifdef DEBUG_LIST
        fragColor = texture(iChannel1, uv);

    #else
    	fragColor = vec4(color, 0.0);
    #endif
}
