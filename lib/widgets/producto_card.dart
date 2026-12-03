// ignore: deprecated_member_use
import 'package:flutter/material.dart'; // material_ui exige Flutter >= 3.47; así compila con 3.44.8 y 3.50.

import '../models/producto.dart';

/// Tarjeta reutilizable con los datos de un producto y sus acciones.
class ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const ProductoCard({super.key, required this.producto, required this.onEditar, required this.onEliminar});

  static const Color colorPrecio = Color(0xFFB45309);

  /// Verde con más de 10 unidades, ámbar de 1 a 10 y rojo sin existencias.
  Color get _colorStock {
    if (producto.cantidad > 10) return const Color(0xFF15803D);
    if (producto.cantidad > 0) return const Color(0xFFB45309);
    return const Color(0xFFB91C1C);
  }

  /// Solo elimina si el usuario pulsa Confirmar (RF7).
  Future<void> _confirmarEliminacion(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Eliminar producto'),
        content: Text('¿Desea eliminar «${producto.nombre}» del inventario?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmado == true) onEliminar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sinDescripcion = producto.descripcion.trim().isEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: _colorStock, width: 6)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    producto.nombre,
                    style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 12),
                // Precios muy largos se reducen en vez de desbordar la tarjeta.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        '\$${producto.precio.toStringAsFixed(2)}',
                        style: tema.textTheme.titleLarge?.copyWith(
                          color: colorPrecio,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              sinDescripcion ? 'Sin descripción' : producto.descripcion,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
                fontStyle: sinDescripcion ? FontStyle.italic : null,
              ),
            ),
            Row(
              children: [
                Icon(Icons.inventory_2_outlined, size: 18, color: _colorStock),
                const SizedBox(width: 6),
                Text(
                  'Cantidad: ${producto.cantidad}',
                  style: tema.textTheme.bodyMedium?.copyWith(color: _colorStock, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Editar',
                  icon: const Icon(Icons.edit_outlined),
                  color: tema.colorScheme.primary,
                  onPressed: onEditar,
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  icon: const Icon(Icons.delete_outline),
                  color: tema.colorScheme.error,
                  onPressed: () => _confirmarEliminacion(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
