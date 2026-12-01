#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };
#include "/visual_core/materials/noise.glsl"

void main()
{
    float progress = fract(effect_params.x * 0.19 + effect_params.w * 0.0007);
    float strength = effect_params.y;
    float detail = effect_params.z;
    float seed = effect_params.w;
    vec2 p = uv * vec2(5.5, 5.5) + vec2(seed * 0.013, seed * 0.029);
    float noise = value_noise(p);
    if (detail > 1.5) noise = mix(noise, value_noise(p * 2.0 + 11.3), 0.34);
    if (detail > 2.5) noise = mix(noise, value_noise(p * 4.0 - 5.7), 0.18);
    vec2 shape = (uv - 0.5) * vec2(1.0, 1.18);
    float silhouette = 1.0 - smoothstep(0.43, 0.49, length(shape));
    float threshold = mix(-0.12, 1.12, progress);
    float visible = 1.0 - smoothstep(threshold - 0.025, threshold + 0.025, noise);
    float edge = 1.0 - smoothstep(0.025, 0.105, abs(noise - threshold));
    float alpha = silhouette * visible * strength;
    vec3 base = vec3(0.13, 0.39, 0.72);
    vec3 ember = vec3(1.0, 0.34, 0.055);
    vec3 color = mix(base, ember, edge);
    out_color = vec4(color * alpha, alpha);
}
