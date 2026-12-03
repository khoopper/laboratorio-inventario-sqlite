// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart'; // material_ui exige Flutter >= 3.47; así compila con 3.44.8 y 3.50.

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../widgets/producto_card.dart';
import '../widgets/vidrio.dart';
import 'formulario_producto_screen.dart';

class ListaProductosScreen extends StatefulWidget {
  const ListaProductosScreen({super.key});

  @override
  State<ListaProductosScreen> createState() => _ListaProductosScreenState();
}

class _ListaProductosScreenState extends State<ListaProductosScreen> {
  static const _alturaAmplia = 112.0;
  static const _alturaCompacta = 52.0;

  late Future<List<Producto>> _productos = DatabaseHelper().obtenerProductos();
  late final ScrollController _scroll = ScrollController()..addListener(_alDesplazar);
  bool _compacta = false;

  /// Al bajar la lista, el encabezado se compacta (como los títulos grandes de iOS).
  void _alDesplazar() {
    final compacta = _scroll.offset > 24;
    if (compacta != _compacta) setState(() => _compacta = compacta);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _recargar() {
    setState(() {
      _productos = DatabaseHelper().obtenerProductos();
    });
  }

  Future<void> _abrirFormulario([Producto? producto]) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormularioProductoScreen(producto: producto)),
    );
    if (guardado == true && mounted) _recargar();
  }

  Future<void> _eliminar(Producto producto) async {
    try {
      await DatabaseHelper().eliminarProducto(producto.id!);
      if (!mounted) return;
      mostrarAviso(context, 'Producto eliminado', icono: CupertinoIcons.delete);
      _recargar();
    } on DatabaseHelperException catch (e) {
      if (!mounted) return;
      mostrarAviso(context, e.mensaje, icono: CupertinoIcons.exclamationmark_circle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final margenSuperior = MediaQuery.paddingOf(context).top;
    final arriba = margenSuperior + _alturaAmplia;

    return FondoUtec(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(_alturaAmplia),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: _compacta ? _alturaCompacta : _alturaAmplia),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, altura, _) => Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: altura + margenSuperior,
                child: AppBar(
                  flexibleSpace: const BarraVidrio(),
                  toolbarHeight: altura,
                  centerTitle: false,
                  titleSpacing: 0,
                  title: FutureBuilder<List<Producto>>(
                    future: _productos,
                    builder: (context, snapshot) =>
                        _Encabezado(compacto: _compacta, productos: snapshot.data),
                  ),
                ),
              ),
            ),
          ),
        ),
        body: FutureBuilder<List<Producto>>(
          future: _productos,
          builder: (context, snapshot) {
            // Al recargar, FutureBuilder conserva los datos anteriores: el indicador solo sale en la primera carga.
            if (!snapshot.hasData && !snapshot.hasError) {
              return const Center(child: CupertinoActivityIndicator(radius: 14, color: Colors.white));
            }
            if (snapshot.hasError) {
              return _Aviso(
                icono: CupertinoIcons.exclamationmark_triangle,
                texto: '${snapshot.error}',
                accion: TextButton(onPressed: _recargar, child: const Text('Reintentar')),
              );
            }
            final productos = snapshot.data!;
            if (productos.isEmpty) {
              return const _Aviso(icono: CupertinoIcons.cube_box, texto: 'No hay productos registrados');
            }
            return ListView.builder(
              controller: _scroll,
              padding: EdgeInsets.only(top: arriba + 8, bottom: 112),
              itemCount: productos.length,
              itemBuilder: (context, i) => ProductoCard(
                key: ValueKey(productos[i].id),
                producto: productos[i],
                onEditar: () => _abrirFormulario(productos[i]),
                onEliminar: () => _eliminar(productos[i]),
              ),
            );
          },
        ),
        // Barra inferior de vidrio con el resumen y, a su lado, el botón (+) redondo.
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: SizedBox(
          width: MediaQuery.sizeOf(context).width - 32,
          child: Row(
            children: [
              Expanded(
                child: FutureBuilder<List<Producto>>(
                  future: _productos,
                  builder: (context, snapshot) => _BarraResumen(productos: snapshot.data),
                ),
              ),
              const SizedBox(width: 12),
              Vidrio(
                radio: const BorderRadius.all(Radius.circular(28)),
                child: FloatingActionButton(
                  onPressed: _abrirFormulario,
                  tooltip: 'Registrar producto',
                  child: const Icon(CupertinoIcons.add, size: 28),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unidades en stock en una barra de vidrio, a la altura del botón (+).
class _BarraResumen extends StatelessWidget {
  final List<Producto>? productos;

  const _BarraResumen({required this.productos});

  @override
  Widget build(BuildContext context) {
    final unidades = productos?.fold<int>(0, (total, p) => total + p.cantidad);

    return Vidrio(
      child: SizedBox(
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              const Icon(CupertinoIcons.cube_box, color: Colors.white, size: 22),
              const SizedBox(width: 12),
              Text(
                unidades == null ? 'Cargando…' : '$unidades',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  unidades == 1 ? 'unidad en stock' : 'unidades en stock',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: TextoVidrio.etiqueta, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Encabezado al estilo iOS: título grande con chips de vidrio que resumen el inventario;
/// al desplazar, el título se encoge y se centra como título de la barra.
class _Encabezado extends StatelessWidget {
  final bool compacto;
  final List<Producto>? productos;

  const _Encabezado({required this.compacto, required this.productos});

  static const _duracion = Duration(milliseconds: 220);
  static const _curva = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final lista = productos;
    final n = lista?.length;
    final valor = lista?.fold<double>(0, (total, p) => total + p.precio * p.cantidad);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedAlign(
            duration: _duracion,
            curve: _curva,
            alignment: compacto ? Alignment.center : Alignment.centerLeft,
            child: AnimatedDefaultTextStyle(
              duration: _duracion,
              curve: _curva,
              style: TextStyle(
                color: Colors.white,
                fontSize: compacto ? 17 : 34,
                fontWeight: compacto ? FontWeight.w600 : FontWeight.w700,
                letterSpacing: compacto ? -0.2 : -1.0,
                height: 1.15,
              ),
              child: const Text('Inventario'),
            ),
          ),
          AnimatedCrossFade(
            duration: _duracion,
            sizeCurve: _curva,
            crossFadeState: compacto ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  _Dato(
                    icono: CupertinoIcons.cube_box,
                    valor: n == null ? '–' : '$n',
                    etiqueta: n == 1 ? 'producto' : 'productos',
                  ),
                  const SizedBox(width: 8),
                  _Dato(
                    icono: CupertinoIcons.money_dollar_circle,
                    valor: valor == null ? '–' : formatoDinero(valor),
                    etiqueta: 'en stock',
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Chip de vidrio con un dato del inventario: ícono, valor y etiqueta.
class _Dato extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;

  const _Dato({required this.icono, required this.valor, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Vidrio(
      radio: const BorderRadius.all(Radius.circular(11)),
      relleno: 0.06,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              valor,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 4),
            Text(etiqueta, style: TextStyle(color: TextoVidrio.etiqueta, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

/// Formato monetario: dos decimales y separador de miles (`$1,234.50`).
String formatoDinero(double valor) {
  final partes = valor.toStringAsFixed(2).split('.');
  final enteros = partes[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '\$$enteros.${partes[1]}';
}

/// Mensaje centrado con ícono grande: lista vacía o error de la base de datos.
class _Aviso extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Widget? accion;

  const _Aviso({required this.icono, required this.texto, this.accion});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 88, color: Colors.white.withValues(alpha: 0.55)),
            const SizedBox(height: 18),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
              ),
            ),
            if (accion != null) ...[const SizedBox(height: 12), accion!],
          ],
        ),
      ),
    );
  }
}
