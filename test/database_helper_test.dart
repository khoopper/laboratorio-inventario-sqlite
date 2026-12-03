import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/database/database_helper.dart';
import 'package:inventario_sqlite/models/producto.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final helper = DatabaseHelper();

  setUpAll(() async {
    // En el escritorio de pruebas sqflite usa FFI; en Android/iOS usa el plugin nativo.
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await deleteDatabase(join(await getDatabasesPath(), 'inventario.db'));
  });

  test('DatabaseHelper es un Singleton', () {
    expect(identical(DatabaseHelper(), helper), isTrue);
  });

  test('crea inventario.db con la tabla productos en el primer arranque', () async {
    final db = await helper.database;
    expect(basename(db.path), 'inventario.db');
    final tabla = await db.rawQuery("SELECT sql FROM sqlite_master WHERE type = 'table' AND name = ?", [
      'productos',
    ]);
    final sql = tabla.single['sql'] as String;
    expect(sql, contains('id INTEGER PRIMARY KEY AUTOINCREMENT'));
    expect(sql, contains('CHECK (precio >= 0)'));
    expect(sql, contains('CHECK (cantidad >= 0)'));
  });

  test('obtenerProductos con la tabla vacía devuelve una lista vacía', () async {
    expect(await helper.obtenerProductos(), isEmpty);
  });

  test('insertarProducto devuelve el id y obtenerProductos ordena por nombre', () async {
    final id = await helper.insertarProducto(
      const Producto(nombre: 'Cuaderno', descripcion: 'Rayado', precio: 3.5, cantidad: 25),
    );
    expect(id, greaterThan(0));
    await helper.insertarProducto(const Producto(nombre: 'Lápiz', precio: 0.5, cantidad: 100));
    await helper.insertarProducto(const Producto(nombre: 'Borrador', precio: 0.75, cantidad: 40));
    await helper.insertarProducto(const Producto(nombre: 'Regla', precio: 1.2, cantidad: 15));

    final productos = await helper.obtenerProductos();
    expect(productos.map((p) => p.nombre), ['Borrador', 'Cuaderno', 'Lápiz', 'Regla']);
    expect(productos[1].id, id);
    expect(productos[1].descripcion, 'Rayado');
  });

  test('actualizarProducto modifica solo el producto indicado', () async {
    final cuaderno = (await helper.obtenerProductos()).firstWhere((p) => p.nombre == 'Cuaderno');
    final filas = await helper.actualizarProducto(cuaderno.copyWith(precio: 4.0, cantidad: 20));
    expect(filas, 1);

    final productos = await helper.obtenerProductos();
    final editado = productos.firstWhere((p) => p.id == cuaderno.id);
    expect(editado.precio, 4.0);
    expect(editado.cantidad, 20);
    expect(productos.firstWhere((p) => p.nombre == 'Lápiz').precio, 0.5);
  });

  test('eliminarProducto borra solo el producto indicado', () async {
    final regla = (await helper.obtenerProductos()).firstWhere((p) => p.nombre == 'Regla');
    expect(await helper.eliminarProducto(regla.id!), 1);
    expect((await helper.obtenerProductos()).map((p) => p.nombre), ['Borrador', 'Cuaderno', 'Lápiz']);
    expect(await helper.eliminarProducto(regla.id!), 0);
  });

  test('un valor que viola el CHECK lanza un error con mensaje para el usuario (RF10)', () async {
    expect(
      () => helper.insertarProducto(const Producto(nombre: 'Malo', precio: -1, cantidad: 1)),
      throwsA(
        isA<DatabaseHelperException>().having(
          (e) => e.toString(),
          'mensaje',
          'No se pudo guardar el producto',
        ),
      ),
    );
    expect((await helper.obtenerProductos()).length, 3);
  });
}
