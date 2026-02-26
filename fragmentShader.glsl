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
