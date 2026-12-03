import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/screens/lista_productos_screen.dart';

void main() {
  test('formatoDinero usa dos decimales y separador de miles', () {
    expect(formatoDinero(0), '\$0.00');
    expect(formatoDinero(3.5), '\$3.50');
    expect(formatoDinero(1234.5), '\$1,234.50');
    expect(formatoDinero(1000000), '\$1,000,000.00');
  });
}
