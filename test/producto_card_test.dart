// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/models/producto.dart';
import 'package:inventario_sqlite/widgets/producto_card.dart';

void main() {
  late int eliminaciones;

  Future<void> mostrar(WidgetTester tester, Producto producto) {
    eliminaciones = 0;
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductoCard(producto: producto, onEditar: () {}, onEliminar: () => eliminaciones++),
        ),
      ),
    );
  }

  testWidgets('muestra los 4 datos y «Sin descripción» si está vacía', (tester) async {
    await mostrar(tester, const Producto(id: 1, nombre: 'Lápiz', precio: 0.5, cantidad: 100));
    expect(find.text('Lápiz'), findsOneWidget);
    expect(find.text('Sin descripción'), findsOneWidget);
    expect(find.text('\$0.50'), findsOneWidget);
    expect(find.text('Cantidad: 100'), findsOneWidget);
  });

  testWidgets('Cancelar en el diálogo no elimina; Confirmar sí', (tester) async {
    await mostrar(tester, const Producto(id: 1, nombre: 'Lápiz', precio: 0.5, cantidad: 100));

    await tester.tap(find.byTooltip('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Desea eliminar «Lápiz» del inventario?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(eliminaciones, 0);

    await tester.tap(find.byTooltip('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(eliminaciones, 1);
  });
}
