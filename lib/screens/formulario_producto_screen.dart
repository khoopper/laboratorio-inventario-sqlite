// ignore: deprecated_member_use
import 'package:flutter/material.dart'; // material_ui exige Flutter >= 3.47; así compila con 3.44.8 y 3.50.

import '../database/database_helper.dart';
import '../models/producto.dart';

String? validarNombre(String? valor) =>
    (valor == null || valor.trim().isEmpty) ? 'El nombre es obligatorio' : null;

/// Acepta punto o coma decimal (los teclados en español suelen usar coma).
double? parsearPrecio(String? valor) {
  final precio = double.tryParse((valor ?? '').trim().replaceAll(',', '.'));
  return (precio != null && precio.isFinite) ? precio : null;
}

String? validarPrecio(String? valor) {
  final precio = parsearPrecio(valor);
  if (precio == null) return 'Ingrese un precio numérico';
  if (precio < 0) return 'El precio no puede ser negativo';
  return null;
}

String? validarCantidad(String? valor) {
  final cantidad = int.tryParse((valor ?? '').trim());
  if (cantidad == null) return 'Ingrese una cantidad entera válida';
  if (cantidad < 0) return 'La cantidad no puede ser negativa';
  return null;
}

/// Una sola pantalla para registrar (producto nulo) o editar un producto.
class FormularioProductoScreen extends StatefulWidget {
  final Producto? producto;

  const FormularioProductoScreen({super.key, this.producto});

  @override
  State<FormularioProductoScreen> createState() => _FormularioProductoScreenState();
}

class _FormularioProductoScreenState extends State<FormularioProductoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.producto?.nombre);
  late final _descripcion = TextEditingController(text: widget.producto?.descripcion);
  late final _precio = TextEditingController(text: widget.producto?.precio.toStringAsFixed(2));
  late final _cantidad = TextEditingController(text: widget.producto?.cantidad.toString());
  bool _intentoGuardar = false;
  bool _guardando = false;

  bool get _editando => widget.producto != null;

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _precio.dispose();
    _cantidad.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _intentoGuardar = true);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);
    // copyWith conserva el id cuando se edita.
    final producto = (widget.producto ?? const Producto(nombre: '', precio: 0, cantidad: 0)).copyWith(
      nombre: _nombre.text.trim(),
      descripcion: _descripcion.text.trim(),
      precio: parsearPrecio(_precio.text),
      cantidad: int.parse(_cantidad.text.trim()),
    );

    try {
      if (_editando) {
        final filas = await DatabaseHelper().actualizarProducto(producto);
        if (filas == 0) {
          throw DatabaseHelperException('No se pudo actualizar el producto', 'id ${producto.id} no existe');
        }
      } else {
        await DatabaseHelper().insertarProducto(producto);
      }
      if (!mounted) return;
      // El SnackBar vive en el ScaffoldMessenger de la app, así se ve también en la lista.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_editando ? 'Producto actualizado' : 'Producto guardado')));
      Navigator.pop(context, true);
    } on DatabaseHelperException catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.mensaje), backgroundColor: Theme.of(context).colorScheme.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar producto' : 'Nuevo producto')),
      body: Form(
        key: _formKey,
        autovalidateMode: _intentoGuardar ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombre,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                prefixIcon: Icon(Icons.label_outline),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: validarNombre,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descripcion,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              minLines: 1,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _precio,
              decoration: const InputDecoration(
                labelText: 'Precio',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              textInputAction: TextInputAction.next,
              validator: validarPrecio,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cantidad,
              decoration: const InputDecoration(
                labelText: 'Cantidad',
                prefixIcon: Icon(Icons.inventory_2_outlined),
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _guardando ? null : _guardar(),
              validator: validarCantidad,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: _guardando
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(_editando ? Icons.sync : Icons.save),
              label: Text(_editando ? 'Actualizar' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
