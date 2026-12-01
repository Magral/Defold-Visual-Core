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
    float seed=effect_params.w;
    float n=value_noise(p*vec2(4.0,6.0)+seed*0.07);
    float wobble=sin(p.y*7.0+t*0.9+seed)*0.045;
    float radius=length(p+vec2(wobble,0.0));
    float body=1.0-smoothstep(0.73,0.82,radius);
    float spots=0.0;
    for(int i=0;i<9;i++){
        float fi=float(i);
        vec2 c=vec2(sin(fi*2.4+seed)*0.49,cos(fi*1.73+seed*0.4)*0.49);
        float pulse=0.68+0.32*sin(t*2.4+fi*1.9);
        float d=length(p-c);
        spots=max(spots,(1.0-smoothstep(0.018,0.07,d))*pulse);
        spots=max(spots,0.34*(1.0-smoothstep(0.02,0.13,d))*pulse);
    }
    float filaments=1.0-smoothstep(0.012,0.04,abs(sin(atan(p.y+0.0001,p.x+0.0001)*7.0+n*2.5+t*0.25)));
    float glow=clamp(spots*0.95+filaments*0.18,0.0,1.0)*body;
    vec3 color=mix(vec3(0.025,0.12,0.16),vec3(0.08,0.68,0.62),glow);
    color=mix(color,vec3(0.55,1.0,0.82),spots*0.8);
    float alpha=body*strength*(0.48+glow*0.52);
    out_color=vec4(color*alpha,alpha);
}
