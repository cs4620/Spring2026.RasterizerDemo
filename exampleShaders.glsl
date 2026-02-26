// =============================================================
// Example Fragment Shaders
// =============================================================
// Copy and paste any example into fragmentShader.glsl to try it.
// Each example is a complete, ready-to-paste shader.
//
// Functions like perlinNoise(), fbm(), voronoi(), simplexNoise(),
// etc. come from shaderLib.glsl — automatically available.
//
// Available varyings (from vertex shader):
//   varying vec3 vPosition;  — world-space position
//   varying vec3 vNormal;    — surface normal
//   varying vec2 vUV;        — UV coordinates (0 to 1)
//   varying float vTime;     — elapsed time (animates)
//
// Many examples have an UNLIT version (flat color / pattern only)
// and a LIT version (with diffuse lighting applied) so you can
// see the difference lighting makes on the same pattern.
// =============================================================


// =============================================================
// 1. SOLID COLOR — UNLIT
//
// The absolute simplest fragment shader you can write: every
// pixel outputs the exact same color. There is no lighting,
// no texture, no noise — just a flat RGBA value. This is a
// great starting point to make sure your setup is working
// before you add complexity. Notice how you lose all sense of
// the 3D shape because every surface point looks identical.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Shader
//   https://learnopengl.com/Getting-started/Shaders
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  gl_FragColor = vec4(0.2, 0.5, 0.8, 1.0);
}


// =============================================================
// 2. SOLID COLOR — LIT (Diffuse / Lambertian)
//
// This adds basic directional lighting to the same solid color
// from Example 1. Diffuse (Lambertian) shading computes the
// dot product between the surface normal and a light direction
// vector. Surfaces facing the light are bright; surfaces facing
// away are dark. The 0.2 ambient term prevents pure black in
// shadow. Compare this with Example 1 to see how even simple
// lighting dramatically reveals the 3D form of the model.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Lambertian_reflectance
//   https://learnopengl.com/Lighting/Basic-Lighting
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  vec3 lightDir = normalize(vec3(1.0, 1.0, -1.0));
  vec3 normal = normalize(vNormal);
  float diffuse = max(dot(normal, lightDir), 0.0);
  vec3 color = vec3(0.2, 0.5, 0.8) * (diffuse * 0.8 + 0.2);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 3. SPECULAR HIGHLIGHT (Blinn-Phong)
//
// This example adds a bright specular "hot spot" on top of
// diffuse shading. The Blinn-Phong model computes a halfway
// vector between the light direction and the view direction,
// then raises the dot product of that halfway vector with the
// surface normal to a high power (the "shininess" exponent).
// Higher exponents produce tighter, shinier highlights — think
// polished plastic or metal. The view direction is computed
// per-fragment as normalize(-vPosition), which points from the
// fragment back toward the origin where the camera is. This
// gives a correct, position-dependent specular highlight.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Blinn%E2%80%93Phong_reflection_model
//   https://learnopengl.com/Lighting/Basic-Lighting
//   https://en.wikipedia.org/wiki/Phong_reflection_model
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  vec3 lightDir = normalize(vec3(1.0, 1.0, -1.0));
  vec3 viewDir  = normalize(-vPosition);   // points from fragment toward camera
  vec3 normal   = normalize(vNormal);

  // Diffuse (Lambertian)
  float diffuse = max(dot(normal, lightDir), 0.0);

  // Specular (Blinn-Phong): halfway vector between light and view
  vec3 halfDir  = normalize(lightDir + viewDir);
  float spec    = pow(max(dot(normal, halfDir), 0.0), 64.0);

  vec3 baseColor = vec3(0.2, 0.5, 0.8);
  vec3 ambient   = baseColor * 0.15;
  vec3 color = ambient + baseColor * diffuse * 0.7 + vec3(1.0) * spec * 0.6;
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 4. UV CHECKERBOARD — UNLIT
//
// A procedural checkerboard generated entirely in math — no
// texture image needed. It works by multiplying the UV
// coordinates by a frequency (10), taking the floor to get
// integer cell indices, and using modular arithmetic to
// alternate black and white. This is one of the most common
// test patterns in computer graphics because it immediately
// shows UV mapping quality, distortion, and seams.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Checkerboard
//   https://en.wikipedia.org/wiki/UV_mapping
//   https://thebookofshaders.com/09/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float checker = mod(floor(vUV.x * 10.0) + floor(vUV.y * 10.0), 2.0);
  vec3 color = mix(vec3(0.1), vec3(0.9), checker);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 5. UV CHECKERBOARD — LIT
//
// The same checkerboard with Lambertian diffuse lighting added.
// This combines a procedural texture with shading, which is a
// very common pattern in real-time graphics. The lighting
// contribution is multiplied into the checkerboard color so
// that the pattern is still visible but the 3D curvature of
// the surface comes through. The 0.3 ambient floor prevents
// the dark squares from vanishing entirely in shadow.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Lambertian_reflectance
//   https://en.wikipedia.org/wiki/Procedural_texture
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float checker = mod(floor(vUV.x * 10.0) + floor(vUV.y * 10.0), 2.0);
  vec3 color = mix(vec3(0.1), vec3(0.9), checker);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.7 + 0.3), 1.0);
}


// =============================================================
// 6. PERLIN NOISE — UNLIT
//
// Perlin noise is one of the most important algorithms in
// computer graphics. Invented by Ken Perlin in 1983 (earning
// him an Academy Award), it produces smooth, continuous random
// values that look natural rather than harsh and grainy. Here
// the noise output is remapped from its native [-1, 1] range
// to [0, 1] and used to blend between a deep indigo and a
// bright cyan. Try changing the 8.0 frequency multiplier to
// see how scale affects the pattern.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Perlin_noise
//   https://thebookofshaders.com/11/
//   https://mrl.cs.nyu.edu/~perlin/paper445.pdf
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = perlinNoise(vUV * 8.0) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.05, 0.0, 0.2), vec3(0.4, 0.9, 0.95), n);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 7. PERLIN NOISE — LIT
//
// The same Perlin noise color pattern from Example 6 but with
// diffuse lighting multiplied in. This lets you see how the
// noise pattern wraps around the 3D surface and interacts with
// light. Without lighting (Example 6), the shape looks flat;
// with it, you can perceive curvature even through the noise.
// This is the fundamental idea behind "textured + lit" shading
// that drives most real-time 3D rendering.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Perlin_noise
//   https://learnopengl.com/Lighting/Basic-Lighting
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = perlinNoise(vUV * 8.0) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.05, 0.0, 0.2), vec3(0.4, 0.9, 0.95), n);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.7 + 0.3), 1.0);
}


// =============================================================
// 8. ANIMATED PERLIN NOISE — UNLIT
//
// Adding vTime to the noise coordinate scrolls the entire
// pattern across the surface over time, creating a flowing,
// organic animation. This is one of the easiest ways to bring
// a shader to life. Because Perlin noise is continuous, the
// motion is smooth rather than jittery. The dark teal to
// seafoam color ramp gives an underwater or plasma feel.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Perlin_noise
//   https://thebookofshaders.com/11/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = perlinNoise(vUV * 6.0 + vTime) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.0, 0.1, 0.15), vec3(0.2, 0.85, 0.7), n);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 9. ANIMATED PERLIN NOISE — LIT
//
// The same scrolling noise animation from Example 8 with
// diffuse lighting applied. Watch how the light interacts
// with the moving color pattern — the lit portions of the
// surface reveal the noise more brightly while shadowed areas
// are muted. This combination of animated procedural texture
// and lighting is a staple technique in game effects like
// energy shields, magic spells, and alien surfaces.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Perlin_noise
//   https://en.wikipedia.org/wiki/Lambertian_reflectance
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = perlinNoise(vUV * 6.0 + vTime) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.0, 0.1, 0.15), vec3(0.2, 0.85, 0.7), n);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.7 + 0.3), 1.0);
}


// =============================================================
// 10. FRACTAL BROWNIAN MOTION (fBm) — UNLIT
//
// Fractal Brownian Motion layers multiple "octaves" of Perlin
// noise at increasing frequencies and decreasing amplitudes.
// The result is much richer and more detailed than a single
// layer of noise — it resembles clouds, terrain, or smoke.
// The integer parameter (5) controls how many octaves are
// summed; more octaves add finer detail but cost more GPU
// time. fBm is one of the most widely used techniques in
// procedural content generation.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Fractional_Brownian_motion
//   https://thebookofshaders.com/13/
//   https://iquilezles.org/articles/fbm/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = fbm(vUV * 5.0 + vTime * 0.5, 5) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.05, 0.05, 0.2), vec3(1.0, 1.0, 1.0), n);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 11. FRACTAL BROWNIAN MOTION (fBm) — LIT
//
// The same cloud-like fBm pattern with diffuse shading. The
// bright white areas of the noise are darkened on surfaces
// facing away from the light, giving the impression of soft
// clouds wrapped around a solid form. Combining fBm with
// lighting is a classic approach for planet surfaces, marble
// textures, and atmospheric effects in real-time rendering.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Fractional_Brownian_motion
//   https://learnopengl.com/Lighting/Basic-Lighting
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = fbm(vUV * 5.0 + vTime * 0.5, 5) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.05, 0.05, 0.2), vec3(1.0, 1.0, 1.0), n);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.7 + 0.3), 1.0);
}


// =============================================================
// 12. VORONOI CELLS — UNLIT
//
// Voronoi diagrams partition space into cells, each containing
// all points closest to a particular seed. The result looks
// like a stained-glass window or biological cell structure.
// The voronoi() function returns the distance to the nearest
// cell edge, which we use to interpolate between a deep purple
// and a bright teal. Voronoi patterns are used extensively in
// procedural texturing for scales, cracked earth, stone tiles,
// and organic tissue.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Voronoi_diagram
//   https://thebookofshaders.com/12/
//   https://iquilezles.org/articles/voronoise/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float v = voronoi(vUV * 8.0);
  vec3 color = mix(vec3(0.1, 0.0, 0.3), vec3(0.3, 0.9, 0.8), v);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 13. VORONOI CELLS — LIT
//
// The same Voronoi cellular pattern with Lambertian diffuse
// lighting. The lighting gives curvature to the surface while
// the Voronoi pattern adds visual interest. Together they
// create the appearance of a textured, three-dimensional
// material. This pairing of procedural pattern + shading is
// fundamental to how modern game engines and film renderers
// create realistic surfaces without relying solely on image
// textures.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Voronoi_diagram
//   https://en.wikipedia.org/wiki/Lambertian_reflectance
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float v = voronoi(vUV * 8.0);
  vec3 color = mix(vec3(0.1, 0.0, 0.3), vec3(0.3, 0.9, 0.8), v);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.7 + 0.3), 1.0);
}


// =============================================================
// 14. SIMPLEX NOISE — UNLIT
//
// Simplex noise is an improved version of Perlin noise, also
// created by Ken Perlin. It has less directional artifact
// ("grid bias") and scales better to higher dimensions. The
// visual result is similar to Perlin noise but slightly more
// organic and isotropic. Here it blends between a warm red and
// a bright green. Try swapping simplexNoise for perlinNoise to
// compare the two side by side.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Simplex_noise
//   https://en.wikipedia.org/wiki/Perlin_noise
//   https://weber.itn.liu.se/~stegu/simplexnoise/simplexnoise.pdf
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = simplexNoise(vUV * 10.0) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.7, 0.1, 0.2), vec3(0.1, 0.8, 0.4), n);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 15. SIMPLEX NOISE — LIT
//
// Simplex noise with diffuse shading layered on top. The
// lighting modulates the red-green noise pattern so you can
// see the 3D shape underneath. This is the same idea as
// Examples 7/8 (Perlin) but using simplex noise, which may
// produce slightly different visual characteristics. In
// practice, the choice between Perlin and simplex noise is
// often aesthetic — both are valid gradient noise functions.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Simplex_noise
//   https://learnopengl.com/Lighting/Basic-Lighting
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = simplexNoise(vUV * 10.0) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.7, 0.1, 0.2), vec3(0.1, 0.8, 0.4), n);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(0.5, 1.0, -0.5))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.7 + 0.3), 1.0);
}


// =============================================================
// 16. MARBLE EFFECT — UNLIT
//
// This classic technique uses fBm noise to distort a sine wave,
// producing veined patterns that closely resemble real marble.
// The sine function creates the repeating vein lines, and the
// noise warps them so they look irregular and natural. This
// approach was popularized by Ken Perlin's original 1985 paper
// and remains one of the best demonstrations of how simple
// math can produce convincing natural materials.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Procedural_texture
//   https://thebookofshaders.com/13/
//   https://en.wikipedia.org/wiki/Marble
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = fbm(vUV * 4.0, 6);
  float marble = sin((vUV.x * 10.0 + n * 5.0)) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.1, 0.1, 0.15), vec3(0.95, 0.9, 0.85), marble);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 17. MARBLE EFFECT — LIT
//
// The marble vein pattern from Example 16 combined with diffuse
// lighting. The shading adds depth and convincingly makes the
// flat noise pattern feel like a solid stone surface. The
// higher ambient term (0.4) keeps the dark veins visible even
// in shadow. This combination of procedural material + lighting
// is exactly how materials work in engines like Unity and
// Unreal — a texture (here, procedural) is modulated by a
// lighting model.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Phong_reflection_model
//   https://en.wikipedia.org/wiki/Procedural_texture
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = fbm(vUV * 4.0, 6);
  float marble = sin((vUV.x * 10.0 + n * 5.0)) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.1, 0.1, 0.15), vec3(0.95, 0.9, 0.85), marble);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.6 + 0.4), 1.0);
}


// =============================================================
// 18. LAVA / FIRE EFFECT — UNLIT
//
// Animated fBm noise drives a three-color ramp (dark red to
// bright red to yellow) to simulate molten lava or fire. The
// vertical scrolling via vTime makes the pattern rise like
// flames. The nested mix() calls create a nonlinear color
// ramp that concentrates the hottest yellow in the brightest
// noise peaks. This kind of animated procedural effect is
// common for spell effects, lava pits, and fire surfaces in
// video games.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Fractional_Brownian_motion
//   https://thebookofshaders.com/13/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = fbm(vUV * 3.0 + vec2(0.0, vTime * 0.8), 5) * 0.5 + 0.5;
  vec3 hot = vec3(1.0, 0.9, 0.0);
  vec3 cool = vec3(0.8, 0.1, 0.0);
  vec3 dark = vec3(0.1, 0.0, 0.0);
  vec3 color = mix(dark, mix(cool, hot, n), n);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 19. LAVA / FIRE EFFECT — LIT
//
// The same lava animation with diffuse lighting to reveal
// surface curvature. On convex shapes facing the light the
// bright yellows really pop, while the shadow side shows only
// the dark smoldering reds. In practice, lava and fire effects
// often use emissive rendering (no lighting modulation), but
// this lit version shows how lighting interacts with a warm
// color palette and can create interesting results.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Lambertian_reflectance
//   https://en.wikipedia.org/wiki/Lava
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = fbm(vUV * 3.0 + vec2(0.0, vTime * 0.8), 5) * 0.5 + 0.5;
  vec3 hot = vec3(1.0, 0.9, 0.0);
  vec3 cool = vec3(0.8, 0.1, 0.0);
  vec3 dark = vec3(0.1, 0.0, 0.0);
  vec3 color = mix(dark, mix(cool, hot, n), n);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.6 + 0.4), 1.0);
}


// =============================================================
// 20. 3D NOISE ON POSITION — UNLIT
//
// Instead of sampling noise with the 2D UV coordinates, this
// shader uses the 3D world-space position (vPosition). The
// huge advantage is that there are no UV seams — the pattern
// is continuous across the entire surface regardless of how
// the mesh is unwrapped. This is essential for organic models
// like characters, trees, or terrain where UV seams would be
// distracting. The trade-off is that the pattern is tied to
// world position, so moving the object moves the pattern too.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Perlin_noise
//   https://en.wikipedia.org/wiki/Solid_texture
//   https://thebookofshaders.com/11/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = perlinNoise3D(vPosition * 2.0 + vTime * 0.3) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.0, 0.2, 0.1), vec3(0.3, 0.85, 0.4), n);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 21. 3D NOISE ON POSITION — LIT
//
// The same seamless 3D noise from Example 20 combined with
// diffuse lighting. Because the noise has no UV seams, the lit
// result looks like a naturally textured material — moss on a
// rock, or alien organic skin. This is essentially how "solid
// textures" (also called "hypertextures") work in offline
// renderers like RenderMan and Blender Cycles.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Solid_texture
//   https://en.wikipedia.org/wiki/Lambertian_reflectance
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = perlinNoise3D(vPosition * 2.0 + vTime * 0.3) * 0.5 + 0.5;
  vec3 color = mix(vec3(0.0, 0.2, 0.1), vec3(0.3, 0.85, 0.4), n);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.7 + 0.3), 1.0);
}


// =============================================================
// 22. VALUE NOISE HEIGHTMAP — UNLIT
//
// Value noise (as opposed to gradient/Perlin noise) interpolates
// between random values at grid points. Here the noise value is
// treated as a "height" and mapped to discrete terrain colors:
// water, sand, grass, and snow. This demonstrates both value
// noise and the idea of a color ramp or transfer function,
// which maps a scalar field to colors — a technique used in
// scientific visualization, terrain rendering, and weather maps.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Value_noise
//   https://en.wikipedia.org/wiki/Heightmap
//   https://thebookofshaders.com/11/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float height = valueNoise(vUV * 6.0);
  vec3 water = vec3(0.0, 0.2, 0.6);
  vec3 sand  = vec3(0.8, 0.7, 0.4);
  vec3 grass = vec3(0.1, 0.5, 0.1);
  vec3 snow  = vec3(0.95, 0.95, 1.0);
  vec3 color = water;
  if (height > 0.3) color = sand;
  if (height > 0.45) color = grass;
  if (height > 0.75) color = snow;
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 23. VALUE NOISE HEIGHTMAP — LIT
//
// The same terrain color ramp with diffuse lighting applied.
// The lighting makes the surface feel three-dimensional and
// gives the terrain regions more visual weight. In a real
// terrain renderer you would also use the heightmap to
// displace vertices (vertex shader), but here we are only
// coloring the fragments to illustrate the concept.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Value_noise
//   https://en.wikipedia.org/wiki/Heightmap
//   https://learnopengl.com/Lighting/Basic-Lighting
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float height = valueNoise(vUV * 6.0);
  vec3 water = vec3(0.0, 0.2, 0.6);
  vec3 sand  = vec3(0.8, 0.7, 0.4);
  vec3 grass = vec3(0.1, 0.5, 0.1);
  vec3 snow  = vec3(0.95, 0.95, 1.0);
  vec3 color = water;
  if (height > 0.3) color = sand;
  if (height > 0.45) color = grass;
  if (height > 0.75) color = snow;
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.6 + 0.4), 1.0);
}


// =============================================================
// 24. RAINBOW NORMAL VISUALIZATION
//
// This diagnostic shader maps the surface normal vector
// directly to RGB color. The normal components (x, y, z) each
// range from -1 to 1, so we remap them to 0–1 for display.
// The result is a rainbow of color that reveals the orientation
// of every point on the surface. This is an essential debugging
// tool: if your normals are wrong (e.g., inverted or not
// normalized), this shader will immediately show it. Normal
// maps used in game texturing work on this exact same principle.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Normal_mapping
//   https://learnopengl.com/Advanced-Lighting/Normal-Mapping
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  vec3 color = normalize(vNormal) * 0.5 + 0.5;
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 25. ANIMATED VORONOI CELLS — UNLIT
//
// This takes the Voronoi pattern from Example 12 and animates
// it by adding vTime to the UV coordinates, so the cell
// boundaries shift over time. Each cell gets a pseudo-random
// color generated by hashing its integer cell coordinate. The
// smoothstep on the distance creates thin dark edges between
// cells, giving a stained-glass or reptile-scale look.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Voronoi_diagram
//   https://thebookofshaders.com/12/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float v = voronoi(vUV * 6.0 + vTime * 0.5);
  float edge = smoothstep(0.0, 0.05, v);
  vec3 cellColor = vec3(hash2(floor(vUV * 6.0 + vTime * 0.5)),
                        hash2(floor(vUV * 6.0 + vTime * 0.5) + 13.0),
                        hash2(floor(vUV * 6.0 + vTime * 0.5) + 37.0));
  gl_FragColor = vec4(cellColor * edge, 1.0);
}


// =============================================================
// 26. ANIMATED VORONOI CELLS — LIT
//
// The animated Voronoi cells from Example 25 with diffuse
// lighting. The lighting adds depth and helps distinguish
// the front-facing cells from those on the silhouette. This is
// a good example of how even a complex procedural pattern
// benefits from basic Lambertian shading to ground it on the
// 3D surface.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Voronoi_diagram
//   https://en.wikipedia.org/wiki/Lambertian_reflectance
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float v = voronoi(vUV * 6.0 + vTime * 0.5);
  float edge = smoothstep(0.0, 0.05, v);
  vec3 cellColor = vec3(hash2(floor(vUV * 6.0 + vTime * 0.5)),
                        hash2(floor(vUV * 6.0 + vTime * 0.5) + 13.0),
                        hash2(floor(vUV * 6.0 + vTime * 0.5) + 37.0));
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(cellColor * edge * (diffuse * 0.7 + 0.3), 1.0);
}


// =============================================================
// 27. TOON / CEL SHADING
//
// Toon (or cel) shading quantizes the continuous diffuse
// lighting value into a small number of discrete bands,
// mimicking the flat color regions of hand-drawn animation.
// The floor() function snaps the smooth gradient to 4 steps.
// Fewer steps give a bolder, more graphic look; more steps
// approach smooth shading. This is a lighting technique rather
// than a texture, so there is no separate "unlit" version.
// Cel shading became famous in games like Jet Set Radio,
// The Legend of Zelda: The Wind Waker, and Borderlands.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Cel_shading
//   https://learnopengl.com/Advanced-Lighting/Advanced-Lighting
//   https://roystan.net/articles/toon-shader/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  vec3 lightDir = normalize(vec3(1.0, 1.0, -1.0));
  float diffuse = max(dot(normalize(vNormal), lightDir), 0.0);
  diffuse = floor(diffuse * 4.0) / 4.0;
  vec3 color = vec3(0.3, 0.6, 0.9) * (diffuse * 0.8 + 0.2);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 28. WOOD GRAIN — UNLIT
//
// This shader creates concentric ring patterns distorted by
// Perlin noise, imitating the growth rings of real wood. The
// fract() function on a radial distance field produces the
// repeating rings, and adding noise breaks their perfect
// circularity so they look natural. The two-tone brown palette
// mimics the heartwood/sapwood contrast you see in a sawn
// plank. This is another classic from Ken Perlin's original
// 1985 paper on procedural texturing.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Procedural_texture
//   https://en.wikipedia.org/wiki/Wood_grain
//   https://thebookofshaders.com/13/
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = perlinNoise(vUV * 4.0) * 3.0;
  float ring = fract(length(vUV - 0.5) * 10.0 + n);
  vec3 darkWood = vec3(0.3, 0.15, 0.05);
  vec3 lightWood = vec3(0.6, 0.35, 0.15);
  vec3 color = mix(darkWood, lightWood, ring);
  gl_FragColor = vec4(color, 1.0);
}


// =============================================================
// 29. WOOD GRAIN — LIT
//
// The wood grain pattern from Example 28 with diffuse shading.
// The lighting adds depth and makes the concentric rings feel
// like they belong to a solid 3D object rather than a flat
// decal. This is how a simple wood material might look in a
// basic game engine — a procedural texture modulated by a
// Lambertian lighting term, with no image textures required.
//
// Learn more:
//   https://en.wikipedia.org/wiki/Lambertian_reflectance
//   https://en.wikipedia.org/wiki/Procedural_texture
// =============================================================
varying vec3 vPosition;
varying vec3 vNormal;
varying vec2 vUV;
varying float vTime;

void main() {
  float n = perlinNoise(vUV * 4.0) * 3.0;
  float ring = fract(length(vUV - 0.5) * 10.0 + n);
  vec3 darkWood = vec3(0.3, 0.15, 0.05);
  vec3 lightWood = vec3(0.6, 0.35, 0.15);
  vec3 color = mix(darkWood, lightWood, ring);
  float diffuse = max(dot(normalize(vNormal), normalize(vec3(1.0, 1.0, -1.0))), 0.0);
  gl_FragColor = vec4(color * (diffuse * 0.7 + 0.3), 1.0);
}
