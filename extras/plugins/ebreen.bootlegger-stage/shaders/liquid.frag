#version 440
// K.G.L.W. Bootlegger — Live Liquid-Light Overhead Projector Shader.
// Renders calm, translucent premultiplied-alpha psychedelic oil-plate caustics
// over the official gatefold wallpaper. Phase (`time`) is integrated smoothly
// on the host so energy/focus changes never jump or rewind the flow.
// Strictly NO const arrays (NVIDIA GLSL 1.20 compatibility).

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float energy;
    float pulse;
    float seed;
    vec2 res;
    vec4 color1;
    vec4 color2;
    vec4 color3;
};

float hash(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float amp = 0.5;
    mat2 rot = mat2(0.80, -0.60, 0.60, 0.80);
    for (int i = 0; i < 4; i++) {
        v += amp * noise(p);
        p = rot * p * 2.02 + vec2(1.7, 9.2);
        amp *= 0.5;
    }
    return v;
}

void main() {
    vec2 uv = qt_TexCoord0;
    float aspect = max(0.5, res.x / max(1.0, res.y));
    vec2 p = (uv - 0.5) * vec2(aspect, 1.0);

    // `time` is already pre-integrated monotonic phase from QML -> strictly smooth.
    float t = time + seed * 17.0;

    // Two-stage domain warp mimicking slow, warm oil & dye floating on glass plates
    vec2 q = vec2(
        fbm(p * 1.85 + vec2(t * 0.52, -t * 0.34)),
        fbm(p * 1.85 + vec2(-t * 0.40 + 4.3, t * 0.46 + 1.9))
    );
    vec2 r = vec2(
        fbm(p * 2.3 + 2.0 * q + vec2(1.7, 9.2) + t * 0.26),
        fbm(p * 2.3 + 2.0 * q + vec2(8.3, 2.8) - t * 0.22)
    );
    float f = fbm(p * 2.0 + 1.7 * r);

    // Soft iridescent oil-lamp caustic contours
    float contour = sin(f * 13.0 + r.x * 4.5 - t * 1.15);
    float caustic = pow(max(0.0, 1.0 - abs(contour)), 5.0);

    // Expanding harmonic ring ONLY when explicitly triggered by Jam Pulse / stop press
    vec2 discCenter = vec2(0.75, 0.51);
    float distDisc = length((uv - discCenter) * vec2(aspect, 1.0));
    float ringRadius = 0.28 + (1.0 - pulse) * 0.62;
    float pulseRing = exp(-abs(distDisc - ringRadius) * 14.0) * smoothstep(0.0, 0.35, pulse) * pulse;

    // Protect the LP cover sleeve rectangle (x: 0.43..0.83, y: 0.16..0.86)
    vec2 sleeveDist = abs(uv - vec2(0.63, 0.51)) - vec2(0.21, 0.35);
    float outsideSleeve = smoothstep(-0.04, 0.14, max(sleeveDist.x, sleeveDist.y));

    // Calm center, atmospheric stage perimeter
    float edgeMask = smoothstep(0.18, 0.88, length(p * vec2(0.82, 1.05)));
    float stageMask = clamp(outsideSleeve * (0.45 + 0.55 * edgeMask), 0.06, 1.0);

    // Blend the three live tour spot-inks organically
    vec3 col = mix(color1.rgb, color2.rgb, smoothstep(0.22, 0.78, q.x));
    col = mix(col, color3.rgb, smoothstep(0.58, 0.92, r.y) * 0.50);
    col += mix(color1.rgb, color3.rgb, 0.5) * caustic * 0.48;
    col += color2.rgb * pulseRing * 0.65;

    // Static tactile screenprint micro-grain (no per-frame flicker)
    float grain = (hash(floor(uv * res * 0.5)) - 0.5) * 0.025;
    col = max(vec3(0.0), col + grain);

    // Gentle, calm translucent premultiplied alpha
    float bodyAlpha = smoothstep(0.32, 0.82, f) * (0.14 + energy * 0.06 + pulse * 0.10);
    float lineAlpha = caustic * (0.09 + energy * 0.05 + pulse * 0.12);
    float alpha = clamp((bodyAlpha + lineAlpha + pulseRing * 0.18) * stageMask, 0.0, 0.38) * qt_Opacity;

    fragColor = vec4(col * alpha, alpha);
}
