import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/models/producto.dart';

void main() {
  const cuaderno = Producto(
    id: 1,
    nombre: 'Cuaderno',
    descripcion: 'Rayado',
    precio: 3.5,
    cantidad: 25,
  );

  test('toMap usa las columnas de la tabla productos', () {
    expect(cuaderno.toMap(), {
      'id': 1,
      'nombre': 'Cuaderno',
      'descripcion': 'Rayado',
      'precio': 3.5,
      'cantidad': 25,
    });
  });

  test('fromMap convierte precio entero a double y descripcion nula a vacía', () {
    final p = Producto.fromMap({
      'id': 7,
      'nombre': 'Regla',
      'descripcion': null,
      'precio': 4,
      'cantidad': 0,
    });
    expect(p.id, 7);
    expect(p.precio, 4.0);
    expect(p.precio, isA<double>());
    expect(p.descripcion, '');
  });

  test('fromMap(toMap()) conserva todos los datos', () {
    final copia = Producto.fromMap(cuaderno.toMap());
    expect(copia.toMap(), cuaderno.toMap());
  });

  test('copyWith cambia solo los campos indicados', () {
    final editado = cuaderno.copyWith(precio: 4.0, cantidad: 20);
    expect(editado.id, 1);
    expect(editado.nombre, 'Cuaderno');
    expect(editado.descripcion, 'Rayado');
    expect(editado.precio, 4.0);
    expect(editado.cantidad, 20);
  });
}
