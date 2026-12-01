#version 140

in highp vec4 var_position;
in mediump vec2 var_texcoord0;
in highp mat4 var_view;

out vec4 out_fragColor;

uniform mediump sampler2D texture_sampler;
uniform mediump sampler2D normal_sampler;
uniform mediump sampler2D surface_sampler;

uniform SurfaceData
{
    highp vec4 surface_params; // x: specular strength, y: AO strength, z: emission strength
    highp vec4 normal_params;  // x: normal-map strength
    highp vec4 emission_color; // RGB emission tint
};

#define MAX_LIGHT_COUNT 4
#include "/builtins/materials/lighting.glsl"

vec3 surface_normal()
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

    vec3 tangent = (dpdx * duvdy.y - dpdy * duvdy.x) / determinant;
    vec3 bitangent = (-dpdx * duvdy.x + dpdy * duvdy.x) / determinant;

    tangent = normalize(tangent - geometric_normal * dot(geometric_normal, tangent));
    bitangent = normalize(bitangent - geometric_normal * dot(geometric_normal, bitangent)
        - tangent * dot(tangent, bitangent));

    if (dot(cross(tangent, bitangent), geometric_normal) < 0.0)
    {
        bitangent = -bitangent;
    }

    vec3 tangent_normal = texture(normal_sampler, var_texcoord0).xyz * 2.0 - 1.0;
    tangent_normal = normalize(mix(vec3(0.0, 0.0, 1.0), tangent_normal,
        clamp(normal_params.x, 0.0, 1.0)));

    return normalize(tangent * tangent_normal.x
        + bitangent * tangent_normal.y
        + geometric_normal * tangent_normal.z);
}

void main()
{
    vec4 base = texture(texture_sampler, var_texcoord0);
    vec4 surface = texture(surface_sampler, var_texcoord0);
    vec3 normal = surface_normal();
    vec3 view_direction = normalize(-var_position.xyz);

    float roughness = clamp(surface.g, 0.04, 1.0);
    float specular_mask = clamp(surface.r, 0.0, 1.0);
    float ao = mix(1.0, clamp(surface.b, 0.0, 1.0),
        clamp(surface_params.y, 0.0, 1.0));

    vec3 diffuse_light = vec3(0.0);
    vec3 specular_light = vec3(0.0);
    float shininess = mix(128.0, 4.0, roughness * roughness);

    for (int i = 0; i < MAX_LIGHT_COUNT; ++i)
    {
        if (i >= light_count())
        {
            break;
        }

        vec3 light_direction;
        vec3 radiance;
        sample_light(i, var_position.xyz, var_view, light_direction, radiance);

        float ndotl = max(dot(normal, light_direction), 0.0);
        diffuse_light += radiance * ndotl;

        if (ndotl > 0.0)
        {
            vec3 half_direction = normalize(light_direction + view_direction);
            float highlight = pow(max(dot(normal, half_direction), 0.0), shininess);
            float specular_energy = specular_mask * max(surface_params.x, 0.0)
                * (1.0 - 0.35 * roughness);
            specular_light += radiance * highlight * specular_energy;
        }
    }

    vec3 ambient = ambient_light() * ao;
    vec3 emission = emission_color.rgb * clamp(surface.a, 0.0, 1.0)
        * max(surface_params.z, 0.0);

    vec3 lit_color = base.rgb * (ambient + diffuse_light)
        + specular_light + emission;

    out_fragColor = vec4(lit_color, base.a);
}
