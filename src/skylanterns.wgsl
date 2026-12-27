struct Uniforms {
    res: vec2f,
    time: f32,
    fade: f32,
    seed: f32,
    // 1 on the main monitor (and in the preview), 0 on the others.
    main_screen: f32,
    // Where this screen's centre sits from the main one's, in main screen heights (y up), its
    // height relative to it, and a seed that all screens share.
    offset: vec2f,
    scale: f32,
    world: f32,
    // How fast things move; 1 is as designed.
    pace: f32,
    lanterns: f32,
    breeze: f32,
}

@group(0) @binding(0) var<uniform> u: Uniforms;
@group(0) @binding(1) var<storage, read> data: array<f32>;

@vertex
fn vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
    let uv = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
    return vec4f(uv * 2.0 - 1.0, 0.0, 1.0);
}

fn hash(n: f32) -> f32 {
    var x = bitcast<u32>(n + 1.5);
    x = (x ^ (x >> 16u)) * 0x45d9f3bu;
    x = (x ^ (x >> 16u)) * 0x45d9f3bu;
    x = x ^ (x >> 16u);
    return f32(x >> 8u) / 16777216.0;
}

fn hash2(a: f32, b: f32) -> f32 {
    return hash(a + hash(b) * 4099.0);
}

// Smooth 1D value noise.
fn noise(x: f32) -> f32 {
    let i = floor(x);
    let f = x - i;
    return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f));
}

// World units: main screen heights from the main screen's centre. The lake lies
// along the bottom of the main screen; the lanterns climb on into the one above.

const SHORE = -0.22;
const PAN = 0.0025;

fn noise2(p: vec2f) -> f32 {
    let i = floor(p);
    let f = smoothstep(vec2f(0.0), vec2f(1.0), p - i);
    return mix(mix(hash2(i.x, i.y), hash2(i.x + 1.0, i.y), f.x),
               mix(hash2(i.x, i.y + 1.0), hash2(i.x + 1.0, i.y + 1.0), f.x), f.y);
}

// How long, in seconds, the lanterns take to lift off one after another at the start.
const LAUNCH = 45.0;

// Every lantern, drawn at `p`. They float on the lake at first and set off in random order. With
// `mirror`, `p` is a point of the water, and this gives what is reflected there.
fn lanterns(p: vec2f, mirror: bool, behind: vec3f) -> vec3f {
    let aspect = u.res.x / u.res.y;
    let t = u.time;
    var col = behind;
    // Far ones first, so nearer ones pass in front.
    for (var i = 0.0; i < u.lanterns; i += 1.0) {
        let near = pow(i / u.lanterns, 2.2);
        let h = hash(i * 13.7 + u.world);
        let size = 0.0055 + 0.034 * near;
        // The nearer ones float lower down the lake.
        let water = SHORE - 0.20 * near;
        var w = p;
        var smear = 1.0;
        if (mirror) {
            if (p.y > water) {
                continue;
            }
            smear = 1.8 + (water - p.y) * 5.0;
            w = vec2f(p.x, 2.0 * water - p.y);
        }
        // Each waits its own time before the first lift off.
        let wait = 3.0 + (LAUNCH - 3.0) * hash(i * 7.31 + u.world + 101.0);
        let climb = max(t - wait, 0.0) * u.pace * (0.0065 + 0.013 * near) / 2.0;
        let life = fract(climb);
        let first = climb < 1.0;
        let again = floor(climb) * 47.0 + i;
        // Slowly at first, as the lantern leaves the water.
        let age = life * 2.0 * mix(0.25, 1.0, smoothstep(0.0, 0.1, life));
        let bob = 0.25 * size * sin(t * 1.3 + h * 30.0) * (1.0 - smoothstep(0.0, 0.05, life));
        // They set off from along the far shore and lean with the breeze.
        let x = (hash(again * 3.1 + u.world) - 0.5) * aspect * 0.95
              + age * (0.07 + 0.06 * sin(again)) * u.breeze + 0.018 * sin(t * 0.23 + h * 40.0);
        let at = vec2f(x, water + size + age + bob);
        var q = w - at;
        q.y /= smear;
        if (abs(q.x) > size * 7.0 || abs(q.y) > size * 7.0) {
            continue;
        }
        let tip = 0.10 * sin(t * 0.7 + h * 20.0);
        q = vec2f(q.x - q.y * tip, q.y + q.x * tip);
        let e = q / size;
        let px = u.scale / (u.res.y * size);
        let flame = 0.86 + 0.18 * noise(t * 5.0 + i * 9.0);
        let born = select(smoothstep(0.0, 0.025, life), 1.0, first) * smoothstep(1.0, 0.93, life);

        col += vec3f(1.0, 0.42, 0.09) * (0.20 * exp(-length(e) * 0.95)) * flame * born * (0.35 + 0.65 * near);

        // Paper bag: rounded on top, drawn in to a narrow mouth below.
        let wide = 0.62 + 0.20 * smoothstep(-1.0, 0.45, e.y);
        let dome = length(vec2f(e.x / wide, max(e.y - 0.35, 0.0) / 0.65)) - 1.0;
        let d = max(dome * wide, -e.y - 1.0);
        let cover = smoothstep(px, -px, d) * born;
        if (cover > 0.0) {
            let across = e.x / wide;
            var paper = mix(vec3f(0.62, 0.15, 0.02), vec3f(1.0, 0.56, 0.14), smoothstep(1.0, -0.8, e.y));
            paper *= 1.0 - 0.32 * across * across;
            paper *= 0.90 + 0.10 * smoothstep(0.0, 0.25, abs(fract(across * 1.7 + 0.5) - 0.5));
            paper += vec3f(0.55, 0.45, 0.22) * exp(-length((e - vec2f(0.0, -0.78)) * vec2f(1.6, 2.4)));
            paper *= flame * (0.62 + 0.38 * near);
            if (e.y < -0.92) { paper = vec3f(0.14, 0.05, 0.01); }
            col = mix(col, paper, cover);
        }
    }
    return col;
}

fn sky(w: vec2f) -> vec3f {
    let h = w.y - SHORE;
    var col = mix(vec3f(0.135, 0.062, 0.085), vec3f(0.030, 0.042, 0.105), smoothstep(0.02, 0.35, h));
    col = mix(col, vec3f(0.004, 0.008, 0.026), smoothstep(0.3, 1.3, h));
    let g = (w + vec2f(u.time * 0.0007, 0.0)) * 80.0;
    let cell = floor(g);
    let n = hash2(cell.x, cell.y + u.world);
    if (n > 0.975) {
        let c = 0.25 + 0.5 * vec2f(hash(n * 991.0), hash(n * 577.0));
        col += vec3f(0.55, 0.62, 0.8) * smoothstep(0.14, 0.02, length(fract(g) - c))
             * (0.7 + 0.3 * sin(u.time * (0.8 + hash(n * 71.0)) + n * 900.0)) * smoothstep(0.12, 0.5, h);
    }
    return col;
}

// Height of the far hills above the water.
fn hills(x: f32) -> f32 {
    let s = x + u.time * PAN;
    let big = noise(s * 1.7 + u.world);
    return 0.030 + 0.150 * big * big + 0.030 * noise(s * 7.0) + 0.006 * noise(s * 60.0);
}

fn scene(p: vec2f) -> vec3f {
    let aspect = u.res.x / u.res.y;
    let w = (p - vec2f(aspect * 0.5, 0.5)) * u.scale + u.offset;
    let t = u.time;

    if (w.y >= SHORE) {
        var col = sky(w);
        if (w.y - SHORE < hills(w.x)) {
            col = vec3f(0.008, 0.012, 0.022);
        }
        return lanterns(w, false, col);
    }

    // The lake: the same scene upside down, broken into ripples.
    let depth = SHORE - w.y;
    let q = vec2f((w.x + t * PAN) * 14.0, depth / (depth + 0.07) * 55.0);
    let wave = noise2(q + vec2f(t * 0.11, -t * 0.40)) - 0.5;
    let fine = noise2(q * vec2f(3.5, 2.2) - vec2f(t * 0.25, t * 0.75)) - 0.5;
    let bend = (wave + 0.5 * fine) * (0.003 + depth * 0.09);
    let m = vec2f(w.x + bend * 0.5, SHORE + depth + bend);
    let ripple = vec2f(w.x + bend * 0.5, w.y - bend);
    var col = sky(m);
    if (m.y - SHORE < hills(m.x)) {
        col = vec3f(0.006, 0.010, 0.018);
    }
    col = col * 0.55 + vec3f(0.003, 0.008, 0.016);
    let lit = lanterns(ripple, true, vec3f(0.0));
    col += lit * (0.55 - depth * 0.6) * (0.85 + fine * 0.9);
    // The ones floating on the water itself.
    return lanterns(w, false, col);
}

// p: y runs 0 (bottom) to 1 (top), x runs 0 to the aspect ratio.
@fragment
fn fs(@builtin(position) pos: vec4f) -> @location(0) vec4f {
    let p = vec2f(pos.x, u.res.y - pos.y) / u.res.y;
    var col = scene(p);
    col += (fract(52.9829189 * fract(dot(pos.xy, vec2f(0.06711056, 0.00583715)))) - 0.5) / 255.0;
    return vec4f(col * u.fade, 1.0);
}
