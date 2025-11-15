#version 330 core
out vec4 FragColor;
in vec2 TexCoords;
uniform sampler2D tex0;
uniform bool useTexture;
uniform vec3 baseColor;

void main()
{
    if (useTexture)
        FragColor = texture(tex0, TexCoords);
    else
        FragColor = vec4(baseColor, 1.0);
}
