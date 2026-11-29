#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };
#include "/visual_core/materials/noise.glsl"

void main()
{
    float strength = effect_params.y;
    float time = effect_params.x;
    float detail = effect_params.z;
    float seed = effect_params.w;
    vec2 p = (uv - 0.5) * vec2(1.4, 1.0);
    float r = length(p);
    float disk = 1.0 - smoothstep(0.299, 0.303, r);
    vec3 normal = normalize(vec3(p, sqrt(max(0.00001, 0.09 - r * r))));
    vec3 light = normalize(vec3(cos(time * 0.6 + seed), 0.45, 0.58));
    float diffuse = max(dot(normal, light), 0.0);
    float air = (1.0 - smoothstep(0.30, 0.36, r)) * (1.0 - disk) * strength;
    vec3 planet = vec3(0.11, 0.46, 0.58) * (0.12 + diffuse * 0.73);
    if (detail > 1.5) {
        planet += vec3(0.19, 0.29, 0.34) * disk * smoothstep(0.50, 0.72, value_noise(p * 32.0 + seed));
    }
    out_color = vec4(planet * disk + vec3(0.25, 0.62, 0.99) * air, disk + air);
}
