#version 140

in highp vec4 var_position;
in mediump vec2 var_texcoord0;
in highp mat4 var_view;

out vec4 out_fragColor;

uniform mediump sampler2D texture_sampler;
uniform mediump sampler2D normal_sampler;

#define MAX_LIGHT_COUNT 4
#include "/builtins/materials/lighting.glsl"

vec3 mapped_normal()
{
    vec3 dpdx = dFdx(var_position.xyz);
    vec3 dpdy = dFdy(var_position.xyz);
    vec2 duvdx = dFdx(var_texcoord0);
    vec2 duvdy = dFdy(var_texcoord0);
    float determinant = duvdx.x * duvdy.y - duvdx.y * duvdy.x;

    vec3 geometric_normal = normalize(cross(dpdx, dpdy));
    if (abs(determinant) < 0.00001)
    {
        return geometric_normal;
    }

    vec3 tangent = (dpdx * duvdy.y - dpdy * duvdx.y) / determinant;
    vec3 bitangent = (-dpdx * duvdy.x + dpdy * duvdx.x) / determinant;

    tangent = normalize(tangent - geometric_normal * dot(geometric_normal, tangent));
    bitangent = normalize(bitangent - geometric_normal * dot(geometric_normal, bitangent)
        - tangent * dot(tangent, bitangent));

    if (dot(cross(tangent, bitangent), geometric_normal) < 0.0)
    {
        bitangent = -bitangent;
    }

    vec3 tangent_normal = texture(normal_sampler, var_texcoord0).xyz * 2.0 - 1.0;
    return normalize(tangent * tangent_normal.x
        + bitangent * tangent_normal.y
        + geometric_normal * tangent_normal.z);
}

void main()
{
    vec4 color = texture(texture_sampler, var_texcoord0);
    vec3 normal = mapped_normal();
    vec3 light = ambient_light() + diffuse_lambert(normal, var_position.xyz, var_view);
    out_fragColor = vec4(color.rgb * light, color.a);
}
