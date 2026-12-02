#version 460 core
#include <flutter/runtime_effect.glsl>

// ============================================
// SHADER DO FLUIDO "ART MODE"
// Roda na placa de video, pixel por pixel.
// Faz a tinta colorida se contorcer dentro do botao.
// ============================================

uniform vec2 uTamanho;  // largura e altura da pilula
uniform float uTempo;   // segundos correndo

out vec4 fragColor;

// Numero pseudo-aleatorio a partir de um ponto
float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

// Ruido suave (interpola entre os aleatorios vizinhos)
float ruido(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  float a = hash(i + vec2(0.0, 0.0));
  float b = hash(i + vec2(1.0, 0.0));
  float c = hash(i + vec2(0.0, 1.0));
  float d = hash(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// Camadas de ruido empilhadas. Poucas camadas = formas
// grandes e lisas (seda). Muitas = marmore picotado.
float fbm(vec2 p) {
  float v = 0.0;
  float amp = 0.58;
  for (int i = 0; i < 4; i++) {
    v += amp * ruido(p);
    p *= 2.05;
    amp *= 0.46;
  }
  return v;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uTamanho;
  float t = uTempo;

  // Achata o eixo vertical: as manchas viram faixas
  // compridas de cima a baixo, como seda escorrendo.
  vec2 p = vec2(uv.x * 1.5, uv.y * 0.68);

  // "Domain warping": usa ruido para torcer as coordenadas
  // de outro ruido. E isso que da o aspecto de liquido.
  vec2 q;
  q.x = fbm(p * 1.7 + vec2(0.0, t * 0.10));
  q.y = fbm(p * 1.7 + vec2(3.2, 1.3) + t * 0.085);

  float f = fbm(p * 1.9 + 2.1 * q + vec2(0.0, t * 0.055));

  // Paleta
  vec3 roxo    = vec3(0.46, 0.13, 0.95);
  vec3 magenta = vec3(1.00, 0.13, 0.58);
  vec3 laranja = vec3(1.00, 0.40, 0.02);
  vec3 amarelo = vec3(1.00, 0.95, 0.35);

  // A posicao horizontal manda na cor, mas o ruido
  // empurra ela pra la e pra ca -> a tinta "escorre"
  float x = clamp(uv.x + (f - 0.5) * 0.52, 0.0, 1.0);

  // Ordem igual a do video: uma lasca de roxo na esquerda,
  // a FAIXA AMARELA logo em seguida, e depois
  // laranja virando magenta ate o fim.
  vec3 cor = roxo;
  cor = mix(cor, magenta, smoothstep(0.02, 0.13, x));
  cor = mix(cor, laranja, smoothstep(0.16, 0.26, x));
  cor = mix(cor, amarelo, smoothstep(0.26, 0.34, x));
  cor = mix(cor, laranja, smoothstep(0.37, 0.47, x));
  cor = mix(cor, magenta, smoothstep(0.49, 0.72, x));

  // Veios dourados, so dentro da faixa quente estreita
  float zonaQuente = 1.0 - smoothstep(0.0, 0.16, abs(x - 0.30));
  float veio = smoothstep(0.46, 0.84, f + 0.10 * sin(t * 0.6 + uv.y * 5.0));
  cor += amarelo * veio * zonaQuente * 0.7;

  // Tira um pouco do estouro de luz
  cor *= 0.92;

  // Um respiro de brilho geral
  cor *= 0.94 + 0.10 * sin(t * 0.5);

  fragColor = vec4(cor, 1.0);
}
