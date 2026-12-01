#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };

void main()
{
    float strength = effect_params.y;
    float time = effect_params.x;
    float detail = effect_params.z;
    float seed = effect_params.w;
    vec2 p = uv * vec2(16.0, 24.0);
    float phase = p.y + 0.9 * sin(p.x + time + seed) - time * 2.1;
    float wave = sin(phase);
    if (detail > 1.5) {
        wave = 0.72 * wave + 0.28 * sin(p.x * 1.6 + p.y * 0.8 + time * 1.3);
    }
    float foam = smoothstep(0.74, 0.98, wave) * strength;
    vec3 water = mix(vec3(0.02, 0.14, 0.24), vec3(0.10, 0.55, 0.59), 0.5 + 0.5 * wave);
    if (detail > 3.5) {
        float c1 = sin(p.x * 0.83 + sin(p.y * 0.57 + time * 0.8) * 1.45 + time * 0.42 + seed);
        float c2 = sin(p.y * 0.91 - sin(p.x * 0.49 - time * 0.63) * 1.35 - time * 0.56);
        float caustic = pow(max(0.0, c1 * c2), 5.0);
        float caustic_edge = pow(max(0.0, sin((p.x + p.y) * 0.34 + time * 0.28)), 12.0) * 0.16;
        water += vec3(0.30, 0.56, 0.48) * (caustic * 0.85 + caustic_edge) * strength;
    }
    out_color = vec4(mix(water, vec3(0.78, 0.96, 0.90), foam), 1.0);
}
