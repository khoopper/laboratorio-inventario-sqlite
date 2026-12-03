#version 460 core
// Refracción del vidrio líquido: el fondo se dobla en el bisel del borde, como una lente,
// y el centro se ve levemente ampliado. Lo usa ImageFilter.shader dentro de un BackdropFilter.
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;      // tamaño de la textura del fondo (lo fija el motor)
uniform vec4 uRect;      // lámina en coordenadas de la textura: x, y, ancho, alto
uniform float uRadio;    // radio de las esquinas
uniform float uBisel;    // ancho de la zona curva del borde
uniform float uFuerza;   // cuánto se desplaza la imagen en el borde
uniform sampler2D uFondo;

out vec4 fragColor;

float cajaRedondeada(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + vec2(r);
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 mitad = uRect.zw * 0.5;
  vec2 p = frag - (uRect.xy + mitad);
  float r = min(uRadio, min(mitad.x, mitad.y));

  float d = cajaRedondeada(p, mitad, r); // negativo dentro de la lámina, 0 en el borde
  vec2 g = vec2(
    cajaRedondeada(p + vec2(1.0, 0.0), mitad, r) - cajaRedondeada(p - vec2(1.0, 0.0), mitad, r),
    cajaRedondeada(p + vec2(0.0, 1.0), mitad, r) - cajaRedondeada(p - vec2(0.0, 1.0), mitad, r)
  );
  vec2 normal = g / max(length(g), 1e-4);

  // Bisel circular: plano en el centro, se curva hacia el borde.
  float t = clamp(1.0 + d / uBisel, 0.0, 1.0);
  float curva = 1.0 - sqrt(1.0 - t * t);

  vec2 muestra = frag - normal * curva * uFuerza - p * 0.035;
  fragColor = texture(uFondo, muestra / uSize);
}
