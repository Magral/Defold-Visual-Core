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
    vec2 p = uv * mix(3.0, 16.0, strength) + vec2(time * 0.2, seed);
    float n = value_noise(p);
    if (detail > 1.5) {
        n = mix(n, value_noise(p * 2.0 + 11.0), 0.33);
    }
    if (detail > 2.5) {
        n = mix(n, value_noise(p * 4.0 + 23.0), 0.17);
    }
    out_color = vec4(mix(vec3(0.025, 0.06, 0.16), vec3(0.43, 0.90, 0.92), n), 1.0);
}
