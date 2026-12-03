// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart'; // material_ui exige Flutter >= 3.47; así compila con 3.44.8 y 3.50.

import '../models/producto.dart';
import 'vidrio.dart';

/// Tarjeta reutilizable de vidrio con los datos de un producto y sus acciones.
class ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const ProductoCard({super.key, required this.producto, required this.onEditar, required this.onEliminar});

  /// Alerta nativa de iOS; solo elimina si el usuario pulsa Confirmar (RF7).
  Future<void> _confirmarEliminacion(BuildContext context) async {
    final confirmado = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Desea eliminar «${producto.nombre}» del inventario?'),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          CupertinoDialogAction(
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
    final secundario = TextoVidrio.etiqueta;
    final sinDescripcion = producto.descripcion.trim().isEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Vidrio(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 6, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      producto.nombre,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Precios muy largos se reducen en vez de desbordar la tarjeta.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Text(
                          '\$${producto.precio.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                sinDescripcion ? 'Sin descripción' : producto.descripcion,
                style: TextStyle(
                  color: secundario,
                  fontSize: 15,
                  fontStyle: sinDescripcion ? FontStyle.italic : null,
                ),
              ),
              Row(
                children: [
                  Text('Cantidad: ${producto.cantidad}', style: TextStyle(color: secundario, fontSize: 15)),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Editar',
                    icon: const Icon(CupertinoIcons.pencil),
                    color: Colors.white,
                    onPressed: onEditar,
                  ),
                  IconButton(
                    tooltip: 'Eliminar',
                    icon: const Icon(CupertinoIcons.delete),
                    color: Colors.white,
                    onPressed: () => _confirmarEliminacion(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
