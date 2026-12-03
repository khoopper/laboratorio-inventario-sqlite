// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart'; // material_ui exige Flutter >= 3.47; así compila con 3.44.8 y 3.50.

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../widgets/vidrio.dart';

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

  bool get _valido =>
      validarNombre(_nombre.text) == null &&
      validarPrecio(_precio.text) == null &&
      validarCantidad(_cantidad.text) == null;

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
      mostrarAviso(
        context,
        _editando ? 'Producto actualizado' : 'Producto guardado',
        icono: CupertinoIcons.checkmark_alt_circle,
      );
      Navigator.pop(context, true);
    } on DatabaseHelperException catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarAviso(context, e.mensaje, icono: CupertinoIcons.exclamationmark_circle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final arriba = MediaQuery.paddingOf(context).top + 64;

    return FondoUtec(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          flexibleSpace: const BarraVidrio(),
          toolbarHeight: 64,
          automaticallyImplyLeading: false,
          leadingWidth: 74,
          leading: Center(
            child: BotonVidrio(
              icono: CupertinoIcons.back,
              tooltip: 'Volver',
              onPressed: () => Navigator.maybePop(context),
            ),
          ),
          centerTitle: true,
          title: Text(
            _editando ? 'Editar producto' : 'Nuevo producto',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.2),
          ),
          // Como en iOS, la acción principal va en la barra; se tiñe con el acento cuando el formulario es válido.
          actions: [
            Vidrio(
              radio: const BorderRadius.all(Radius.circular(21)),
              relleno: 0.06,
              acento: _valido,
              child: SizedBox(
                height: 42,
                child: TextButton(
                  onPressed: _guardando ? null : _guardar,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    minimumSize: const Size(0, 42),
                    shape: const StadiumBorder(),
                  ),
                  child: _guardando
                      ? const CupertinoActivityIndicator(color: Colors.white)
                      : Text(_editando ? 'Actualizar' : 'Guardar'),
                ),
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: Form(
          key: _formKey,
          onChanged: () => setState(() {}), // recalcula si el botón Guardar se muestra con acento
          autovalidateMode: _intentoGuardar ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, arriba + 20, 16, 24),
            children: [
              Vidrio(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      _Fila(
                        etiqueta: 'Nombre',
                        campo: TextFormField(
                          controller: _nombre,
                          style: _estiloCampo,
                          decoration: const InputDecoration(hintText: 'Obligatorio'),
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          validator: validarNombre,
                        ),
                      ),
                      const SeparadorVidrio(),
                      _Fila(
                        etiqueta: 'Descripción',
                        campo: TextFormField(
                          controller: _descripcion,
                          style: _estiloCampo,
                          decoration: const InputDecoration(hintText: 'Opcional'),
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          minLines: 1,
                          maxLines: 3,
                        ),
                      ),
                      const SeparadorVidrio(),
                      _Fila(
                        etiqueta: 'Precio',
                        campo: TextFormField(
                          controller: _precio,
                          style: _estiloCampo,
                          decoration: const InputDecoration(hintText: '0.00', prefixText: '\$ '),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                          textInputAction: TextInputAction.next,
                          validator: validarPrecio,
                        ),
                      ),
                      const SeparadorVidrio(),
                      _Fila(
                        etiqueta: 'Cantidad',
                        campo: TextFormField(
                          controller: _cantidad,
                          style: _estiloCampo,
                          decoration: const InputDecoration(hintText: '0'),
                          keyboardType: const TextInputType.numberWithOptions(signed: true),
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _guardando ? null : _guardar(),
                          validator: validarCantidad,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                child: Text(
                  'La descripción es opcional. El precio y la cantidad no pueden ser negativos.',
                  style: TextStyle(color: TextoVidrio.etiqueta, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _estiloCampo = TextStyle(color: Colors.white, fontSize: 17);

/// Fila de la lámina de vidrio al estilo iOS: etiqueta a la izquierda y valor a la derecha.
class _Fila extends StatelessWidget {
  final String etiqueta;
  final Widget campo;

  const _Fila({required this.etiqueta, required this.campo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Padding(
              padding: const EdgeInsets.only(top: 15),
              child: Text(etiqueta, style: TextStyle(color: TextoVidrio.etiqueta, fontSize: 17)),
            ),
          ),
          Expanded(child: campo),
        ],
      ),
    );
  }
}
