#version 400

layout(location = 0) in vec4 position;
layout(location = 1) in vec2 texCoord;

out vec2 v_TexCoord;

void main()
{

   vec2 pos = position.xy * 2. - 1.;
   vec4 pos4 = vec4(pos,vec2(1.0));

   gl_Position = pos4;
   v_TexCoord = texCoord;
};

