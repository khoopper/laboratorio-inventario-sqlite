import 'dart:math' as math;
import 'dart:ui' show FragmentProgram, FragmentShader, ImageFilter;

import 'package:flutter/rendering.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart'; // material_ui exige Flutter >= 3.47; así compila con 3.44.8 y 3.50.

/// Colores institucionales de la UTEC (vino), tomados de la hoja de estilos de utec.edu.sv.
abstract final class Utec {
  static const Color vino = Color(0xFF6C1D3C);
  static const Color vinoProfundo = Color(0xFF431220);
  static const Color fondoAlto = Color(0xFF34101F);
  static const Color fondoBajo = Color(0xFF1C0910);
}

/// Opacidades de texto sobre vidrio, como en iOS: nada de gris, solo blanco con alfa.
abstract final class TextoVidrio {
  static const Color valor = Colors.white;
  static final Color etiqueta = Colors.white.withValues(alpha: 0.55);
  static final Color placeholder = Colors.white.withValues(alpha: 0.35);
}

Color _blanco(double a) => Colors.white.withValues(alpha: a);

/// Shader de refracción; queda nulo si no se pudo cargar o si el motor no es Impeller.
FragmentProgram? programaVidrio;

Future<void> cargarVidrioLiquido() async {
  debugPrint(
    'Vidrio líquido: filtros con shader ${ImageFilter.isShaderFilterSupported ? 'disponibles' : 'no disponibles'}',
  );
  if (!ImageFilter.isShaderFilterSupported) return;
  try {
    programaVidrio = await FragmentProgram.fromAsset('shaders/vidrio_liquido.frag');
  } catch (e) {
    debugPrint('Vidrio líquido sin refracción: $e');
  }
}

/// Refracción real del vidrio líquido: cada lámina le pasa al shader su rectángulo en
/// pantalla para que el fondo se doble en su borde. Se repinta al desplazar la lista y en
/// las transiciones de pantalla, porque esos movimientos no repintan la lámina por sí solos.
class _Refraccion extends SingleChildRenderObjectWidget {
  final FragmentProgram programa;
  final double radio;
  final double sigma;
  final ColorFilter color;

  const _Refraccion({
    required this.programa,
    required this.radio,
    required this.sigma,
    required this.color,
    super.child,
  });

  Listenable _movimiento(BuildContext context) {
    final ruta = ModalRoute.of(context);
    return Listenable.merge([
      Scrollable.maybeOf(context)?.position,
      ruta?.animation,
      ruta?.secondaryAnimation,
    ]);
  }

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRefraccion(
    programa.fragmentShader(),
    radio,
    sigma,
    color,
    MediaQuery.devicePixelRatioOf(context),
    _movimiento(context),
  );

  @override
  void updateRenderObject(BuildContext context, _RenderRefraccion render) {
    render
      ..radio = radio
      ..sigma = sigma
      ..color = color
      ..dpr = MediaQuery.devicePixelRatioOf(context)
      ..movimiento = _movimiento(context);
  }
}

class _RenderRefraccion extends RenderProxyBox {
  _RenderRefraccion(this._shader, this.radio, this.sigma, this.color, this.dpr, Listenable movimiento)
    : _movimiento = movimiento;

  final FragmentShader _shader;
  double radio;
  double sigma;
  ColorFilter color;
  double dpr;
  Listenable _movimiento;

  set movimiento(Listenable valor) {
    if (attached) {
      _movimiento.removeListener(markNeedsPaint);
      valor.addListener(markNeedsPaint);
    }
    _movimiento = valor;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _movimiento.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _movimiento.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _shader.dispose();
    super.dispose();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    final origen = localToGlobal(Offset.zero) * dpr;
    final bisel = math.min(22.0, size.shortestSide * 0.45) * dpr;
    _shader
      ..setFloat(2, origen.dx)
      ..setFloat(3, origen.dy)
      ..setFloat(4, size.width * dpr)
      ..setFloat(5, size.height * dpr)
      ..setFloat(6, radio * dpr)
      ..setFloat(7, bisel)
      ..setFloat(8, bisel * 0.9);
    final capa = (layer as BackdropFilterLayer?) ?? BackdropFilterLayer();
    capa.filter = ImageFilter.compose(
      outer: ImageFilter.compose(
        outer: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        inner: color,
      ),
      inner: ImageFilter.shader(_shader),
    );
    layer = capa;
    context.pushLayer(capa, super.paint, offset);
  }
}

/// Fondo de una lámina: refracción con shader si el motor lo permite; si no, desenfoque.
Widget _fondoVidrio({
  required BorderRadius radio,
  required double sigma,
  required ColorFilter color,
  required Widget child,
}) {
  final programa = programaVidrio;
  if (programa == null) {
    return BackdropFilter(
      filter: ImageFilter.compose(
        outer: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        inner: color,
      ),
      child: child,
    );
  }
  return _Refraccion(
    programa: programa,
    radio: radio.topLeft.x,
    sigma: sigma * 0.3,
    color: color,
    child: child,
  );
}

/// Fondo oscuro y tranquilo con manchas vino muy tenues y el escudo de la UTEC translúcido.
class FondoUtec extends StatelessWidget {
  final Widget child;

  const FondoUtec({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Utec.fondoAlto, Utec.fondoBajo],
            ),
          ),
        ),
        const _Mancha(alineacion: Alignment(1.15, -0.95), tamano: 1.3, color: Color(0xFF92214C), alfa: 0.6),
        const _Mancha(alineacion: Alignment(-1.25, 0.2), tamano: 1.2, color: Utec.vino, alfa: 0.6),
        const _Mancha(alineacion: Alignment(1.1, 1.0), tamano: 1.1, color: Color(0xFF80173A), alfa: 0.5),
        const _Mancha(alineacion: Alignment(-0.3, -0.45), tamano: 1.5, color: Colors.white, alfa: 0.13),
        const _Mancha(alineacion: Alignment(0.5, 0.45), tamano: 1.2, color: Colors.white, alfa: 0.08),
        Align(
          alignment: const Alignment(0, 0.05),
          child: FractionallySizedBox(
            widthFactor: 0.86,
            child: Image.asset(
              'assets/utec/utec_escudo.png',
              color: _blanco(0.08),
              colorBlendMode: BlendMode.modulate,
            ),
          ),
        ),
        Align(
          alignment: const Alignment(0, 0.7),
          child: Image.asset(
            'assets/utec/utec_logotipo.png',
            width: 190,
            color: _blanco(0.12),
            colorBlendMode: BlendMode.modulate,
          ),
        ),
        child,
      ],
    );
  }
}

/// Mancha de color circular, oscura y con caída radial muy suave.
class _Mancha extends StatelessWidget {
  final Alignment alineacion;
  final double tamano; // fracción del ancho de pantalla
  final Color color;
  final double alfa;

  const _Mancha({required this.alineacion, required this.tamano, required this.color, required this.alfa});

  @override
  Widget build(BuildContext context) {
    final lado = MediaQuery.sizeOf(context).width * tamano;
    return Align(
      alignment: alineacion,
      child: SizedBox.square(
        dimension: lado,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: alfa),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lámina de vidrio líquido luminosa, como en iOS: aclara lo que pasa por detrás (nunca lo
/// oscurece), degradado interno que simula el grosor, contorno que brilla, reflejo de luz en el
/// borde inferior y una sombra que solo se dibuja por fuera para que la lámina flote.
class Vidrio extends StatelessWidget {
  final Widget child;
  final BorderRadius radio;
  final double relleno; // opacidad del centro; arriba +0.06 y abajo +0.03
  final bool acento; // tiñe la lámina con el vino de la UTEC (chip de la app, acción principal)

  const Vidrio({
    super.key,
    required this.child,
    this.radio = const BorderRadius.all(Radius.circular(26)),
    this.relleno = 0.04,
    this.acento = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SombraExterior(radio),
      child: ClipRRect(
        borderRadius: radio,
        child: _fondoVidrio(
          radio: radio,
          sigma: 20,
          color: _brillo,
          child: CustomPaint(
            painter: _RellenoVidrio(radio, relleno, acento),
            foregroundPainter: _CantoVidrio(radio),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Sube ~4 % el brillo de la capa desenfocada, sin cambiarle el color.
const ColorFilter _brillo = ColorFilter.matrix(<double>[
  1.02, 0, 0, 0, 6, //
  0, 1.02, 0, 0, 6, //
  0, 0, 1.02, 0, 6, //
  0, 0, 0, 1, 0, //
]);

/// Sombra suave bajo la lámina, recortada para no verse a través del vidrio.
class _SombraExterior extends CustomPainter {
  final BorderRadius radio;

  const _SombraExterior(this.radio);

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = radio.toRRect(Offset.zero & size);
    canvas.save();
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect((Offset.zero & size).inflate(80)),
        Path()..addRRect(rrect),
      ),
    );
    canvas.drawRRect(
      rrect.shift(const Offset(0, 12)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SombraExterior old) => old.radio != radio;
}

class _RellenoVidrio extends CustomPainter {
  final BorderRadius radio;
  final double relleno;
  final bool acento;

  const _RellenoVidrio(this.radio, this.relleno, this.acento);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shader = acento
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xD992214C), Color(0xB36C1D3C)],
          ).createShader(rect)
        // Grosor del vidrio: más luz arriba, menos al centro y un repunte abajo.
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_blanco(relleno + 0.06), _blanco(relleno), _blanco(relleno + 0.03)],
            stops: const [0, 0.5, 1],
          ).createShader(rect);
    canvas.drawRRect(radio.toRRect(rect), Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_RellenoVidrio old) =>
      old.radio != radio || old.relleno != relleno || old.acento != acento;
}

/// Botón circular de vidrio para las acciones de la barra (volver, etc.).
class BotonVidrio extends StatelessWidget {
  final IconData icono;
  final String tooltip;
  final VoidCallback onPressed;

  const BotonVidrio({super.key, required this.icono, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Vidrio(
      radio: const BorderRadius.all(Radius.circular(21)),
      relleno: 0.06,
      child: SizedBox.square(
        dimension: 42,
        child: IconButton(
          tooltip: tooltip,
          padding: EdgeInsets.zero,
          iconSize: 22,
          color: Colors.white,
          icon: Icon(icono),
          onPressed: onPressed,
        ),
      ),
    );
  }
}

class _CantoVidrio extends CustomPainter {
  final BorderRadius radio;

  const _CantoVidrio(this.radio);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radio.toRRect(rect);

    // Brillo interior sutil pegado al borde superior.
    canvas.drawRRect(
      rrect,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 4)
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_blanco(0.16), _blanco(0)],
          stops: const [0, 0.3],
        ).createShader(rect),
    );

    // Reflejo inferior: la luz rebota dentro del canto en los últimos 14 px.
    canvas.save();
    canvas.clipRRect(rrect);
    final franja = Rect.fromLTWH(0, size.height - 14, size.width, 14);
    canvas.drawRect(
      franja,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [_blanco(0.2), _blanco(0)],
        ).createShader(franja),
    );
    canvas.restore();

    final canto = radio.toRRect(rect.deflate(0.5));
    // Contorno completo: 0.28 arriba, 0.18 a los lados y 0.22 abajo.
    canvas.drawRRect(
      canto,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_blanco(0.28), _blanco(0.18), _blanco(0.18), _blanco(0.22)],
          stops: const [0, 0.3, 0.7, 1],
        ).createShader(rect),
    );
    // Las cuatro esquinas brillan un poco más (ángulos calculados según la proporción).
    final esquina = math.atan2(size.height, size.width) / (2 * math.pi);
    canvas.drawRRect(
      canto,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = SweepGradient(
          colors: [
            _blanco(0), _blanco(0.14), _blanco(0), _blanco(0.14), _blanco(0), //
            _blanco(0.18), _blanco(0), _blanco(0.16), _blanco(0),
          ],
          stops: [
            0, esquina, 0.25, 0.5 - esquina, 0.5, //
            0.5 + esquina, 0.75, 1 - esquina, 1,
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_CantoVidrio old) => old.radio != radio;
}

/// Barra superior de vidrio neutra: el contenido se desliza por debajo.
class BarraVidrio extends StatelessWidget {
  const BarraVidrio({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.compose(outer: ImageFilter.blur(sigmaX: 20, sigmaY: 20), inner: _brillo),
        child: CustomPaint(painter: _BordeBarra(), child: const SizedBox.expand()),
      ),
    );
  }
}

class _BordeBarra extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_blanco(0.05), _blanco(0.1)],
        ).createShader(rect),
    );
    // Línea inferior que capta la luz, más clara al centro.
    final linea = Rect.fromLTWH(0, size.height - 0.5, size.width, 0.5);
    canvas.drawRect(
      linea,
      Paint()
        ..shader = LinearGradient(colors: [_blanco(0.08), _blanco(0.28), _blanco(0.08)]).createShader(linea),
    );
  }

  @override
  bool shouldRepaint(_BordeBarra old) => false;
}

/// Separador hairline entre filas dentro de una lámina de vidrio.
class SeparadorVidrio extends StatelessWidget {
  final double sangria;

  const SeparadorVidrio({super.key, this.sangria = 16});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: sangria),
      child: SizedBox(
        height: 0.5,
        width: double.infinity,
        child: ColoredBox(color: _blanco(0.08)),
      ),
    );
  }
}

/// SnackBar de vidrio; se usa para confirmaciones y errores de la base de datos.
void mostrarAviso(BuildContext context, String texto, {IconData? icono}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      content: Vidrio(
        relleno: 0.08,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              if (icono != null) ...[Icon(icono, color: Colors.white, size: 20), const SizedBox(width: 10)],
              Expanded(
                child: Text(
                  texto,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
