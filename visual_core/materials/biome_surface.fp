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
    vec2 p = uv * vec2(7.0, 5.0) + vec2(seed * 0.071, seed * 0.113);
    float broad = value_noise(p * 0.58);
    float medium = value_noise(p * 1.65 + vec2(time * 0.025, seed * 0.17));
    float fine = value_noise(p * mix(3.2, 8.5, step(1.5, detail)) + seed * 0.31);
    float height = broad * 0.48 + medium * 0.34 + fine * 0.18;
    float ridges = 1.0 - abs(medium * 2.0 - 1.0);
    float strata = 0.5 + 0.5 * sin((uv.y * 19.0 + broad * 6.0 + fine * 1.7) * 3.14159265);
    float mineral = smoothstep(0.70, 0.91, fine + ridges * 0.16);
    float fissure = 1.0 - smoothstep(0.012, 0.055, abs(height - (0.36 + broad * 0.22)));
    vec3 low = vec3(0.025, 0.10, 0.075);
    vec3 middle = vec3(0.12, 0.34, 0.20);
    vec3 high = vec3(0.49, 0.66, 0.31);
    vec3 accent = vec3(0.78, 0.91, 0.57);
    float palette = mod(floor(abs(seed)), 4.0);
    if (palette >= 1.0 && palette < 2.0)
    {
        low = vec3(0.18, 0.075, 0.025);
        middle = vec3(0.52, 0.25, 0.075);
        high = vec3(0.91, 0.62, 0.25);
        accent = vec3(1.0, 0.86, 0.57);
    }
    else if (palette >= 2.0 && palette < 3.0)
    {
        low = vec3(0.035, 0.12, 0.22);
        middle = vec3(0.16, 0.42, 0.60);
        high = vec3(0.57, 0.82, 0.91);
        accent = vec3(0.91, 0.98, 1.0);
    }
    else if (palette >= 3.0)
    {
        low = vec3(0.12, 0.018, 0.012);
        middle = vec3(0.48, 0.065, 0.018);
        high = vec3(0.93, 0.28, 0.035);
        accent = vec3(1.0, 0.78, 0.24);
    }
    vec3 surface = mix(low, middle, smoothstep(0.16, 0.54, height));
    surface = mix(surface, high, smoothstep(0.56, 0.88, height));
    surface = mix(surface, accent, mineral * (0.12 + strength * 0.28));
    surface *= 0.82 + 0.18 * strata;
    surface = mix(surface, accent * 0.42, fissure * strength * 0.18);
    if (detail > 2.5)
    {
        float grain = value_noise(p * 15.0 + time * 0.02);
        surface *= 0.92 + grain * 0.12;
    }
    out_color = vec4(surface, 1.0);
}
