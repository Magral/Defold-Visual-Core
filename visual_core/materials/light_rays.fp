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
    vec2 p = uv - vec2(0.5, 1.06);
    p.x *= 1.3;
    float radius = length(p);
    float angle = atan(p.x, -p.y);
    float fan = 1.0 - smoothstep(0.42, 0.94, abs(angle));
    float broad = 0.5 + 0.5 * sin(angle * 10.0 + seed + sin(time * 0.18));
    float narrow = 0.5 + 0.5 * sin(angle * 27.0 + sin(angle * 5.0 + seed) * 2.2 - time * 0.11);
    float rays = pow(broad, 8.0) * 0.58 + pow(narrow, 15.0) * 0.42;
    if (detail > 1.5) {
        float variation = value_noise(vec2(angle * 11.0 + seed, radius * 2.8 - time * 0.08));
        rays *= 0.76 + variation * 0.42;
    }
    if (detail > 2.5) {
        float dust = value_noise(vec2(uv.x * 36.0 + seed, uv.y * 22.0 - time * 0.025));
        rays += pow(max(0.0, dust - 0.76) * 4.1, 3.0) * 0.11;
    }
    float fade = exp(-radius * 1.28) * fan * smoothstep(0.0, 0.22, 1.0 - uv.y);
    float pulse = 0.88 + 0.12 * sin(time * 0.7 + seed);
    float alpha = clamp(rays * fade * strength * 0.66 * pulse, 0.0, 0.72);
    vec3 color = mix(vec3(0.96, 0.67, 0.32), vec3(0.56, 0.86, 1.0),
        clamp(0.35 + broad * 0.55 + (detail > 2.5 ? 0.12 : 0.0), 0.0, 1.0));
    out_color = vec4(color * alpha, alpha);
}
