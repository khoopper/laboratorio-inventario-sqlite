import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/screens/formulario_producto_screen.dart';

void main() {
  group('nombre', () {
    test('vacío o solo espacios', () {
      expect(validarNombre(''), 'El nombre es obligatorio');
      expect(validarNombre('   '), 'El nombre es obligatorio');
      expect(validarNombre(null), 'El nombre es obligatorio');
    });
    test('válido', () => expect(validarNombre('Cuaderno'), isNull));
  });

  group('precio', () {
    test('no numérico', () {
      expect(validarPrecio('abc'), 'Ingrese un precio numérico');
      expect(validarPrecio(''), 'Ingrese un precio numérico');
      expect(validarPrecio('NaN'), 'Ingrese un precio numérico');
      expect(validarPrecio('Infinity'), 'Ingrese un precio numérico');
    });
    test('negativo', () => expect(validarPrecio('-5'), 'El precio no puede ser negativo'));
    test('válido con punto o coma decimal', () {
      expect(validarPrecio('3.50'), isNull);
      expect(validarPrecio('0'), isNull);
      expect(parsearPrecio('3,50'), 3.5);
    });
  });

  group('cantidad', () {
    test('no entera', () {
      expect(validarCantidad('2.5'), 'Ingrese una cantidad entera válida');
      expect(validarCantidad('abc'), 'Ingrese una cantidad entera válida');
      expect(validarCantidad(''), 'Ingrese una cantidad entera válida');
    });
    test('negativa', () => expect(validarCantidad('-1'), 'La cantidad no puede ser negativa'));
    test('válida', () {
      expect(validarCantidad('20'), isNull);
      expect(validarCantidad('0'), isNull);
    });
  });
}
