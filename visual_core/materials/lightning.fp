#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };
#include "/visual_core/materials/noise.glsl"
void main()
{
    float time = effect_params.x;
    float strength = effect_params.y;
    float detail = effect_params.z;
    float seed = effect_params.w;
    float x = uv.x;
    float noise = value_noise(vec2(x * 13.0 + time * 1.7, seed + 2.4));
    if (detail > 1.5)
        noise = mix(noise, value_noise(vec2(x * 29.0 - time * 2.1, seed + 7.1)), 0.3);
    float center = 0.5 + (noise - 0.5) * 0.27 + sin(x * 31.0 + time * 8.0) * 0.018;
    float edge_fade = smoothstep(0.0, 0.10, x) * (1.0 - smoothstep(0.90, 1.0, x));
    float distance_to_bolt = abs(uv.y - center);
    float core = 1.0 - smoothstep(0.008, 0.027, distance_to_bolt);
    float glow = 1.0 - smoothstep(0.018, 0.15, distance_to_bolt);
    float branch_center = center + (x - 0.48) * 0.55;
    float branch_gate = smoothstep(0.36, 0.52, x) * (1.0 - smoothstep(0.76, 0.90, x));
    float branch = (1.0 - smoothstep(0.009, 0.025, abs(uv.y - branch_center))) * branch_gate;
    float pulse = 0.72 + 0.28 * sin(time * 17.0 + seed);
    float alpha = clamp((core + glow * 0.28 + branch * 0.62) * edge_fade * strength * pulse, 0.0, 1.0);
    vec3 color = mix(vec3(0.10, 0.28, 0.95), vec3(0.86, 0.97, 1.0), clamp(core + branch * 0.4, 0.0, 1.0));
    out_color = vec4(color * alpha, alpha);
}
