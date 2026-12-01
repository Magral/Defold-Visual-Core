#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };
#include "/visual_core/materials/noise.glsl"
void main()
{
    vec2 p=uv*2.0-1.0;
    float t=effect_params.x;
    float strength=effect_params.y;
    float detail=effect_params.z;
    float seed=effect_params.w;
    float n=value_noise(p*vec2(5.0,9.0)+vec2(t*0.13,seed*0.03));
    float wobble=sin(p.x*8.0+t*1.2+seed)*0.035+cos(p.y*6.0-t*0.8)*0.025;
    float radius=length(p+vec2(wobble,0.0));
    float edge=1.0-smoothstep(0.82,0.91,radius);
    float rim=smoothstep(0.65,0.86,radius)*(1.0-smoothstep(0.88,0.94,radius));
    float veins=1.0-smoothstep(0.018,0.055,abs(sin((p.x+p.y*0.7+n*0.12)*17.0+t*0.18)));
    float grain=detail>1.5?value_noise(p*18.0+seed):0.5;
    vec3 base=mix(vec3(0.025,0.22,0.24),vec3(0.16,0.58,0.52),n);
    base=mix(base,vec3(0.58,0.92,0.77),rim*0.7+veins*0.12);
    base+=grain*0.07;
    float alpha=edge*strength*(0.34+rim*0.38+veins*0.13);
    out_color=vec4(base*alpha,alpha);
}
