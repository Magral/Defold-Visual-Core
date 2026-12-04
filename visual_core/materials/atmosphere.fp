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
    // detail 5/6 shares the atmosphere material slot for local light rays.
    if (detail > 4.5) {
        vec2 ray = uv - vec2(0.5, 1.06);
        ray.x *= 1.3;
        float radius = length(ray);
        float angle = atan(ray.x, -ray.y);
        float fan = 1.0 - smoothstep(0.42, 0.94, abs(angle));
        float broad = 0.5 + 0.5 * sin(angle * 10.0 + seed + sin(time * 0.18));
        float narrow = 0.5 + 0.5 * sin(angle * 27.0 + sin(angle * 5.0 + seed) * 2.2 - time * 0.11);
        float rays = pow(broad, 8.0) * 0.58 + pow(narrow, 15.0) * 0.42;
        float variation = value_noise(vec2(angle * 11.0 + seed, radius * 2.8 - time * 0.08));
        rays *= 0.76 + variation * 0.42;
        if (detail > 5.5) {
            float dust = value_noise(vec2(uv.x * 36.0 + seed, uv.y * 22.0 - time * 0.025));
            rays += pow(max(0.0, dust - 0.76) * 4.1, 3.0) * 0.11;
        }
        float fade = exp(-radius * 1.28) * fan * smoothstep(0.0, 0.22, 1.0 - uv.y);
        float pulse = 0.88 + 0.12 * sin(time * 0.7 + seed);
        float alpha = clamp(rays * fade * strength * 0.66 * pulse, 0.0, 0.72);
        vec3 color = mix(vec3(0.96, 0.67, 0.32), vec3(0.56, 0.86, 1.0),
            clamp(0.35 + broad * 0.55 + (detail > 5.5 ? 0.12 : 0.0), 0.0, 1.0));
        out_color = vec4(color * alpha, alpha);
        return;
    }
    if (detail > 3.5) {
        vec2 p = uv * 2.0 - 1.0;
        float horizon = smoothstep(-0.95, -0.60, p.y) * (1.0 - smoothstep(0.72, 0.98, p.y));
        float wave = 0.23 * sin(p.x * 2.7 + time * 0.22 + seed) +
            0.085 * sin(p.x * 7.1 - time * 0.17 + seed * 0.37);
        float curtain = 0.5 + 0.5 * sin(p.x * 18.0 +
            sin(p.x * 4.2 + time * 0.13 + seed) * 2.1 + time * 0.28);
        float band_a = exp(-pow((p.y - (0.20 + wave)) / 0.14, 2.0));
        float band_b = exp(-pow((p.y - (0.52 + wave * 0.58)) / 0.105, 2.0)) * 0.58;
        float rays = pow(max(0.0, sin(p.x * 34.0 +
            sin(p.x * 6.0 + time * 0.20 + seed) * 1.7)), 6.0);
        float glow = clamp((band_a + band_b) * (0.38 + curtain * 0.48 + rays * 0.32), 0.0, 1.0);
        float stars = pow(value_noise(p * 86.0 + seed), 18.0) * 0.08;
        float alpha = clamp((glow + stars) * horizon * strength * 0.88, 0.0, 0.92);
        vec3 color = mix(vec3(0.035, 0.16, 0.54), vec3(0.12, 0.94, 0.62),
            clamp(curtain * 0.88 + rays * 0.28, 0.0, 1.0));
        color = mix(color, vec3(0.66, 0.25, 0.86), band_b * 0.62);
        out_color = vec4(color * alpha, alpha);
        return;
    }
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
