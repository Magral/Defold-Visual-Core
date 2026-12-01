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
    float y = uv.y;
    vec2 p = vec2(uv.x * 4.2 + sin(y * 8.0 + time * 2.4 + seed) * 0.24,
                  y * 3.2 - time * 1.45);
    float n = value_noise(p + seed * 0.013);
    if (detail > 1.5) n = mix(n, value_noise(p * 2.0 + 13.7), 0.32);
    if (detail > 2.5) n = mix(n, value_noise(p * 3.7 - 7.1), 0.18);
    float center = 0.5 + (n - 0.5) * 0.22 + sin(y * 12.0 + time * 3.0 + seed) * 0.045;
    float width = mix(0.34, 0.025, y) + (n - 0.5) * 0.12;
    float body = 1.0 - smoothstep(width, width + 0.055, abs(uv.x - center));
    float base = smoothstep(0.015, 0.12, y);
    float tip = 1.0 - smoothstep(0.78, 1.0, y);
    float alpha = clamp(body * base * tip * strength, 0.0, 1.0);
    float hot = 1.0 - smoothstep(0.035, 0.22, abs(uv.x - center));
    vec3 color = mix(vec3(0.42, 0.018, 0.003), vec3(1.0, 0.19, 0.012), smoothstep(0.02, 0.62, y));
    color = mix(color, vec3(1.0, 0.72, 0.16), hot * (1.0 - y * 0.62));
    color = mix(color, vec3(1.0, 0.96, 0.72), hot * (1.0 - y) * 0.42);
    out_color = vec4(color * alpha, alpha);
}
