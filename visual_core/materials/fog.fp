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
    vec2 p = uv * vec2(4.0, 2.3) + vec2(time * 0.11, seed * 0.013);
    float broad = value_noise(p + vec2(0.0, -time * 0.025));
    float wisps = value_noise(p * 2.7 + vec2(-time * 0.19, time * 0.035));
    float density = mix(broad, wisps, 0.30);
    if (detail > 2.5) density = mix(density, value_noise(p * 5.2 + 17.0), 0.12);
    float band = 1.0 - smoothstep(0.18, 0.52, abs(uv.y - (0.46 + (broad - 0.5) * 0.22)));
    float lower = 1.0 - smoothstep(0.78, 1.0, uv.y);
    float alpha = smoothstep(0.28, 0.74, density) * band * lower * strength * 0.56;
    vec3 color = mix(vec3(0.31, 0.39, 0.48), vec3(0.78, 0.84, 0.88), density);
    out_color = vec4(color * alpha, alpha);
}
