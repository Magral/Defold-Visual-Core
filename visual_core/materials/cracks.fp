#version 140
in highp vec2 uv;
out vec4 out_color;
uniform FragmentData { highp vec4 effect_params; };
#include "/visual_core/materials/noise.glsl"
void main()
{
    vec2 p=uv*7.0+vec2(effect_params.w*0.031,effect_params.w*0.057);
    p+=vec2(value_noise(p*0.72),value_noise(p*0.72+17.1))*0.58;
    vec2 cell=floor(p);
    float first=10.0,second=10.0;
    for(int y=-2;y<=2;y++) {
        for(int x=-2;x<=2;x++) {
            vec2 c=cell+vec2(float(x),float(y));
            vec2 point=c+vec2(lattice(c+4.3),lattice(c+31.7));
            float d=length(point-p);
            if(d<first){second=first;first=d;}
            else if(d<second){second=d;}
        }
    }
    float edge=second-first;
    float width=mix(0.012,0.11,effect_params.y);
    float fissure=1.0-smoothstep(width,width+0.045,edge);
    float glow=1.0-smoothstep(width,0.23,edge);
    float pulse=0.75+0.25*sin(effect_params.x*2.7+value_noise(p)*5.0);
    float alpha=clamp((fissure+0.28*glow)*effect_params.y*pulse,0.0,1.0);
    vec3 color=mix(vec3(0.79,0.10,0.015),vec3(1.0,0.83,0.25),fissure);
    out_color=vec4(color*alpha,alpha);
}
