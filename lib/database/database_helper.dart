import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';

/// Acceso único a la base de datos local `inventario.db` (patrón Singleton).
class DatabaseHelper {
  static final DatabaseHelper _instancia = DatabaseHelper._interno();

  factory DatabaseHelper() => _instancia;

  DatabaseHelper._interno();

  static const String nombreBaseDatos = 'inventario.db';
  static const String tablaProductos = 'productos';
  static const int version = 1;

  static Database? _database;

  Future<Database> get database async => _database ??= await _abrir();

  Future<Database> _abrir() async {
    final ruta = join(await getDatabasesPath(), nombreBaseDatos);
    return openDatabase(ruta, version: version, onCreate: _crearTablas);
  }

  /// Se ejecuta solo la primera vez que se abre la app (RF1).
  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
CREATE TABLE productos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  descripcion TEXT,
  precio REAL NOT NULL CHECK (precio >= 0),
  cantidad INTEGER NOT NULL CHECK (cantidad >= 0)
);
''');
    debugPrint('Base de datos creada: ${db.path} (tabla $tablaProductos)');
  }

  /// Inserta un producto y devuelve el id generado.
  Future<int> insertarProducto(Producto producto) async {
    try {
      final db = await database;
      return await db.insert(tablaProductos, producto.toMap());
    } catch (e) {
      throw DatabaseHelperException('No se pudo guardar el producto', e);
    }
  }

  /// Devuelve todos los productos ordenados alfabéticamente por nombre.
  Future<List<Producto>> obtenerProductos() async {
    try {
      final db = await database;
      // NOCASE: "lápiz" y "Lápiz" se ordenan juntos.
      final filas = await db.query(tablaProductos, orderBy: 'nombre COLLATE NOCASE ASC');
      return filas.map(Producto.fromMap).toList();
    } catch (e) {
      throw DatabaseHelperException('No se pudieron cargar los productos', e);
    }
  }

  /// Actualiza el producto con el mismo id y devuelve las filas afectadas.
  Future<int> actualizarProducto(Producto producto) async {
    try {
      final db = await database;
      return await db.update(
        tablaProductos,
        producto.toMap(),
        where: 'id = ?',
        whereArgs: [producto.id],
      );
    } catch (e) {
      throw DatabaseHelperException('No se pudo actualizar el producto', e);
    }
  }

  /// Elimina el producto con ese id y devuelve las filas afectadas.
  Future<int> eliminarProducto(int id) async {
    try {
      final db = await database;
      return await db.delete(tablaProductos, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw DatabaseHelperException('No se pudo eliminar el producto', e);
    }
  }
}

/// Error de base de datos con un mensaje listo para mostrar en la interfaz (RF10).
class DatabaseHelperException implements Exception {
  final String mensaje;
  final Object causa;

  DatabaseHelperException(this.mensaje, this.causa) {
    debugPrint('$mensaje: $causa');
  }

  @override
  String toString() => mensaje;
}
