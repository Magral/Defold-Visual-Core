#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };
const float TAU = 6.28318530718;
float line(float d,float w) { return 1.0-smoothstep(w,w+0.012,abs(d)); }
void main()
{
    vec2 p=(uv-0.5)*2.0;
    float r=length(p);
    float t=effect_params.x;
    float a=atan(p.y,p.x+0.000001)+t*0.35+effect_params.w*0.17;
    float n=5.0+mod(floor(effect_params.w),4.0);
    float outer=line(r-0.78,0.007)+line(r-0.86,0.005);
    float inner=line(r-0.40,0.009)+line(r-0.48,0.004);
    float sector=mod(a+TAU/n*0.5,TAU/n)-TAU/n*0.5;
    float polygon=0.62*cos(3.14159265/n)/max(0.1,cos(sector));
    float star=line(r-polygon,0.009);
    float ticks=line(sin(a*n*3.0),0.12)*smoothstep(0.69,0.72,r)*(1.0-smoothstep(0.75,0.77,r));
    float rune=line(abs(sector)*r-0.04,0.009)*smoothstep(0.51,0.53,r)*(1.0-smoothstep(0.60,0.63,r));
    float core=line(r-0.11,0.012)+line(abs(p.x)-abs(p.y),0.008)*(1.0-smoothstep(0.15,0.29,r));
    float ink=clamp(outer+inner+star+ticks+rune+core,0.0,1.0);
    float glow=0.15*exp(-abs(r-0.80)*18.0)+0.09*exp(-abs(r-0.48)*15.0);
    float alpha=clamp((ink+glow)*effect_params.y*(0.83+0.17*sin(t*3.0)),0.0,1.0);
    vec3 hue=mix(vec3(0.18,0.48,1.0),vec3(0.65,0.98,1.0),ink);
    out_color=vec4(hue*alpha,alpha);
}
