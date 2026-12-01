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
    vec2 p = vec2(uv.x * 3.8 + sin(uv.y * 5.2 + time * 0.55 + seed) * 0.34,
                  uv.y * 3.2 - time * 0.48);
    float cloud = value_noise(p + seed * 0.017);
    cloud = mix(cloud, value_noise(p * 1.9 + vec2(4.7, -time * 0.23)), 0.38);
    if (detail > 2.5) cloud = mix(cloud, value_noise(p * 3.5 + 9.1), 0.16);
    float center = 0.5 + sin(uv.y * 4.7 + time * 0.42 + seed) * 0.12;
    float envelope = 1.0 - smoothstep(0.14, 0.48, abs(uv.x - center));
    float base = smoothstep(0.0, 0.16, uv.y);
    float top = 1.0 - smoothstep(0.72, 1.0, uv.y);
    float billow = smoothstep(0.34, 0.72, cloud);
    float alpha = envelope * base * top * billow * strength * 0.72;
    vec3 smoke = mix(vec3(0.12, 0.16, 0.22), vec3(0.58, 0.64, 0.70), cloud);
    out_color = vec4(smoke * alpha, alpha);
}
