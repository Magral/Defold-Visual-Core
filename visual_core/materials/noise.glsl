float lattice(vec2 cell)
{
    vec3 p = fract(vec3(cell.xyx) * vec3(0.103, 0.119, 0.137));
    p += dot(p, p.yzx + 23.17);
    return fract((p.x + p.z) * p.y);
}

float value_noise(vec2 p)
{
    vec2 cell = floor(p);
    vec2 f = fract(p);
    vec2 blend = f * f * (3.0 - 2.0 * f);
    float south = mix(lattice(cell), lattice(cell + vec2(1, 0)), blend.x);
    float north = mix(lattice(cell + vec2(0, 1)), lattice(cell + vec2(1, 1)), blend.x);
    return mix(south, north, blend.y);
}
