#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };

void main()
{
    float strength = effect_params.y;
    vec2 p = uv - 0.5;
    float shade = smoothstep(0.12, 0.45, dot(p, p)) * strength;
    out_color = vec4(vec3(0.014, 0.018, 0.04) * shade, shade);
}
