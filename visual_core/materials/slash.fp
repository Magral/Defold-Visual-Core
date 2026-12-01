#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };
const float PI = 3.14159265359;
const float TAU = 6.28318530718;
void main()
{
    float time = effect_params.x;
    float strength = effect_params.y;
    float seed = effect_params.w;
    vec2 p = (uv - 0.5) * 2.0;
    float radius = length(p);
    float angle = mod(atan(p.y, p.x) + TAU, TAU);
    float phase = fract(time * 0.58 + seed * 0.001);
    float start_angle = 0.15 + phase * 0.28;
    float end_angle = start_angle + 1.72;
    float in_arc = step(start_angle, angle) * step(angle, end_angle);
    float arc_progress = clamp((angle - start_angle) / 1.72, 0.0, 1.0);
    float arc_radius = 0.78 - 0.13 * sin(arc_progress * PI);
    float width = mix(0.025, 0.085, sin(arc_progress * PI));
    float band = 1.0 - smoothstep(width, width + 0.035, abs(radius - arc_radius));
    float tips = pow(max(0.0, sin(arc_progress * PI)), 0.55);
    float alpha = band * in_arc * tips * strength * (0.78 + 0.22 * sin(time * 9.0 + seed));
    vec3 color = mix(vec3(0.12, 0.52, 1.0), vec3(0.86, 0.97, 1.0), clamp(band * 0.82, 0.0, 1.0));
    out_color = vec4(color * alpha, alpha);
}
