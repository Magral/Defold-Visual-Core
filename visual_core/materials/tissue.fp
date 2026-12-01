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
    vec2 p = uv * 2.0 - 1.0;
    p.x *= 1.4;
    float wobble = sin(p.y * 7.0 + time + seed) * 0.09 * strength;
    float radius = length(p + vec2(wobble, 0.0));
    float edge = 1.0 - smoothstep(0.68, 0.74, radius);
    float rim = smoothstep(0.46, 0.70, radius);
    float grain = 0.5;
    if (detail > 1.5) {
        grain = value_noise(p * vec2(16.0, 7.0) - vec2(time * 0.4, seed));
    }
    float core = 1.0 - smoothstep(0.04, 0.30, length(p + vec2(0.13, -0.06)));
    vec3 pigment = mix(vec3(0.45, 0.07, 0.29), vec3(0.98, 0.51, 0.42), max(rim, grain * 0.55));
    pigment += core * vec3(0.20, 0.26, 0.31);
    out_color = vec4(pigment * edge, edge);
}
