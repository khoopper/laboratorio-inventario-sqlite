// ignore: deprecated_member_use
import 'package:flutter/material.dart'; // material_ui exige Flutter >= 3.47; así compila con 3.44.8 y 3.50.

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../widgets/producto_card.dart';
import 'formulario_producto_screen.dart';

class ListaProductosScreen extends StatefulWidget {
  const ListaProductosScreen({super.key});

  @override
  State<ListaProductosScreen> createState() => _ListaProductosScreenState();
}

class _ListaProductosScreenState extends State<ListaProductosScreen> {
  late Future<List<Producto>> _productos = DatabaseHelper().obtenerProductos();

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
    final messenger = ScaffoldMessenger.of(context);
    final colorError = Theme.of(context).colorScheme.error;
    try {
      await DatabaseHelper().eliminarProducto(producto.id!);
      messenger.showSnackBar(
        const SnackBar(content: Text('Producto eliminado'), backgroundColor: Color(0xFFB4534F)),
      );
      if (mounted) _recargar();
    } on DatabaseHelperException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.mensaje), backgroundColor: colorError));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      body: FutureBuilder<List<Producto>>(
        future: _productos,
        builder: (context, snapshot) {
          // Al recargar, FutureBuilder conserva los datos anteriores: el spinner solo sale en la primera carga.
          if (!snapshot.hasData && !snapshot.hasError) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _Aviso(
              icono: Icons.error_outline,
              texto: '${snapshot.error}',
              color: Theme.of(context).colorScheme.error,
              accion: FilledButton.tonal(onPressed: _recargar, child: const Text('Reintentar')),
            );
          }
          final productos = snapshot.data!;
          if (productos.isEmpty) {
            return const _Aviso(icono: Icons.inventory_2_outlined, texto: 'No hay productos registrados');
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 88),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        tooltip: 'Registrar producto',
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Mensaje centrado con ícono grande: lista vacía o error de la base de datos.
class _Aviso extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Color? color;
  final Widget? accion;

  const _Aviso({required this.icono, required this.texto, this.color, this.accion});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 96, color: color ?? tema.colorScheme.primary),
            const SizedBox(height: 16),
            Text(texto, textAlign: TextAlign.center, style: tema.textTheme.titleMedium),
            if (accion != null) ...[const SizedBox(height: 16), accion!],
          ],
        ),
      ),
    );
  }
}
