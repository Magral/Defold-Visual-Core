#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };
void main()
{
    float time = effect_params.x;
    float strength = effect_params.y;
    float detail = effect_params.z;
    float seed = effect_params.w;
    vec2 p = (uv - 0.5) * 2.0;
    float radius = length(p);
    float progress = fract(time * 0.72 + seed * 0.001);
    float ring_radius = mix(0.16, 0.94, progress);
    float ring_width = mix(0.105, 0.025, progress);
    float ring = 1.0 - smoothstep(ring_width, ring_width + 0.035, abs(radius - ring_radius));
    float core = (1.0 - smoothstep(0.04, 0.34, radius)) * (1.0 - progress);
    float rays = 0.0;
    if (detail > 1.5)
    {
        float angle = atan(p.y, p.x);
        rays = pow(max(0.0, cos(angle * 12.0 + seed)), 20.0)
            * (1.0 - smoothstep(0.2, 1.0, radius));
    }
    float fade = (1.0 - progress) * strength;
    float alpha = clamp((ring + core * 0.55 + rays * 0.22) * fade, 0.0, 1.0);
    vec3 color = mix(vec3(1.0, 0.19, 0.035), vec3(1.0, 0.88, 0.52),
        clamp(ring * 0.72 + core * 0.45, 0.0, 1.0));
    out_color = vec4(color * alpha, alpha);
}
