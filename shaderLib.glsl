precision highp float;

// =============================================================
// Shader Library - utility functions available in fragmentShader
// =============================================================

// --- Hash / random helpers ---

float hash(float n) {
  return fract(sin(n) * 43758.5453123);
}

float hash2(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

vec3 hash3(vec2 p) {
  vec3 q = vec3(dot(p, vec2(127.1, 311.7)),
                dot(p, vec2(269.5, 183.3)),
                dot(p, vec2(419.2, 371.9)));
  return fract(sin(q) * 43758.5453);
}

// --- Perlin-style value noise (2D) ---

float valueNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  // Smooth interpolation
  vec2 u = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash2(i + vec2(0.0, 0.0)),
                 hash2(i + vec2(1.0, 0.0)), u.x),
             mix(hash2(i + vec2(0.0, 1.0)),
                 hash2(i + vec2(1.0, 1.0)), u.x), u.y);
}

// --- Classic Perlin gradient noise (2D) ---

float perlinNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);

  float a = hash2(i + vec2(0.0, 0.0));
  float b = hash2(i + vec2(1.0, 0.0));
  float c = hash2(i + vec2(0.0, 1.0));
  float d = hash2(i + vec2(1.0, 1.0));

  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y) * 2.0 - 1.0;
}

// --- Classic Perlin gradient noise (3D) ---

float perlinNoise3D(vec3 p) {
  vec3 i = floor(p);
  vec3 f = fract(p);
  vec3 u = f * f * (3.0 - 2.0 * f);

  float n000 = hash2(i.xy + i.z * 37.0);
  float n100 = hash2(i.xy + vec2(1.0, 0.0) + i.z * 37.0);
  float n010 = hash2(i.xy + vec2(0.0, 1.0) + i.z * 37.0);
  float n110 = hash2(i.xy + vec2(1.0, 1.0) + i.z * 37.0);
  float n001 = hash2(i.xy + (i.z + 1.0) * 37.0);
  float n101 = hash2(i.xy + vec2(1.0, 0.0) + (i.z + 1.0) * 37.0);
  float n011 = hash2(i.xy + vec2(0.0, 1.0) + (i.z + 1.0) * 37.0);
  float n111 = hash2(i.xy + vec2(1.0, 1.0) + (i.z + 1.0) * 37.0);

  float x0 = mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y);
  float x1 = mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y);
  return mix(x0, x1, u.z) * 2.0 - 1.0;
}

// --- Fractal Brownian Motion (fBm) ---

float fbm(vec2 p, int octaves) {
  float value = 0.0;
  float amplitude = 0.5;
  float frequency = 1.0;
  for (int i = 0; i < 8; i++) {
    if (i >= octaves) break;
    value += amplitude * perlinNoise(p * frequency);
    frequency *= 2.0;
    amplitude *= 0.5;
  }
  return value;
}

float fbm3D(vec3 p, int octaves) {
  float value = 0.0;
  float amplitude = 0.5;
  float frequency = 1.0;
  for (int i = 0; i < 8; i++) {
    if (i >= octaves) break;
    value += amplitude * perlinNoise3D(p * frequency);
    frequency *= 2.0;
    amplitude *= 0.5;
  }
  return value;
}

// --- Simplex-like noise (2D) ---

float simplexNoise(vec2 p) {
  const float K1 = 0.366025404; // (sqrt(3)-1)/2
  const float K2 = 0.211324865; // (3-sqrt(3))/6
  vec2 i = floor(p + (p.x + p.y) * K1);
  vec2 a = p - i + (i.x + i.y) * K2;
  float m = step(a.y, a.x);
  vec2 o = vec2(m, 1.0 - m);
  vec2 b = a - o + K2;
  vec2 c = a - 1.0 + 2.0 * K2;
  vec3 h = max(0.5 - vec3(dot(a, a), dot(b, b), dot(c, c)), 0.0);
  vec3 n = h * h * h * h * vec3(dot(a, hash3(i).xy * 2.0 - 1.0),
                                 dot(b, hash3(i + o).xy * 2.0 - 1.0),
                                 dot(c, hash3(i + 1.0).xy * 2.0 - 1.0));
  return dot(n, vec3(70.0));
}

// --- Voronoi / cellular noise ---

float voronoi(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  float minDist = 1.0;
  for (int y = -1; y <= 1; y++) {
    for (int x = -1; x <= 1; x++) {
      vec2 neighbor = vec2(float(x), float(y));
      vec2 point = hash3(i + neighbor).xy;
      vec2 diff = neighbor + point - f;
      float dist = length(diff);
      minDist = min(minDist, dist);
    }
  }
  return minDist;
}

// --- Utility: remap ---

float remap(float value, float inMin, float inMax, float outMin, float outMax) {
  return outMin + (outMax - outMin) * (value - inMin) / (inMax - inMin);
}
