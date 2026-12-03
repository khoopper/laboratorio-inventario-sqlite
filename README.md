# Laboratorio E5_A1 — App con base de datos local (Inventario)

| | |
|---|---|
| **Estudiante** | Brandon Antonio Silvestre Ramírez — Carné 2917712022 |
| **Asignatura** | Técnicas de Calidad de Software 01 (ETPS3) — Ciclo 02-2026 |
| **Docente** | Ing. Juan Jose Santos Escobar |
| **Actividad** | E5_A1 Laboratorio «App con base de datos local» |
| **Fecha** | 2 de diciembre de 2026 |

## Objetivo

Desarrollar una aplicación móvil de inventario con Flutter, Dart y SQLite que cree y estructure una base de datos local, realice operaciones CRUD completas mediante formularios con validación de datos y manejo de errores, conserve la información después de cerrar y volver a abrir la app, y documente el desarrollo y las pruebas realizadas.

## Descripción de la aplicación

**Inventario** permite registrar, consultar, editar y eliminar productos (nombre, descripción, precio y cantidad) guardados en la base de datos local `inventario.db`.

- **Lista de productos** (`ListaProductosScreen`): AppBar «Inventario» con título grande al estilo iOS y dos datos calculados desde la base de datos (número de productos y valor total en stock) que se compacta a un título centrado al desplazar; tarjetas ordenadas alfabéticamente; botón flotante (+) para registrar junto a una barra con las unidades en stock; indicador de carga mientras se consulta la base de datos; aviso con botón *Reintentar* si la consulta falla y el mensaje «No hay productos registrados» cuando la tabla está vacía.
- **Formulario** (`FormularioProductoScreen`): una sola pantalla para crear (botón **Guardar**) y editar (botón **Actualizar**), en la barra superior como en iOS; el botón se tiñe con el vino de la UTEC cuando los datos son válidos. Las validaciones se muestran debajo de cada campo y, si algo es inválido, no se guarda nada.
- **Tarjeta** (`ProductoCard`): muestra los 4 datos, el precio en formato monetario (`$3.50`) con tipografía mayor y los botones Editar y Eliminar. Eliminar abre una alerta de iOS (`CupertinoAlertDialog`) con Confirmar / Cancelar. Si la descripción está vacía se muestra «Sin descripción».
- **Diseño visual — Liquid Glass estilo iPhone con identidad UTEC**: fondo con el vino institucional de la Universidad Tecnológica de El Salvador (`#6C1D3C`, `#80173A`, `#92214C`, tomados de la hoja de estilos de utec.edu.sv) y el escudo y logotipo de la UTEC como marca de agua (extraídos en vectorial de la publicación oficial *Zona UTEC ciclo 01-2026*). Las tarjetas, el formulario, las barras y los botones son láminas de vidrio (`lib/widgets/vidrio.dart`): un *fragment shader* (`shaders/vidrio_liquido.frag`, `ImageFilter.shader` sobre Impeller) dobla el fondo en el bisel de cada lámina como una lente, con contorno luminoso, reflejo inferior y sombra exterior; si el motor gráfico no es Impeller se usa un desenfoque normal. El tema usa `platform: TargetPlatform.iOS` (transición con gesto de volver, rebote al desplazar).
- **SnackBars** de vidrio: «Producto guardado», «Producto actualizado» y «Producto eliminado»; si una operación de base de datos falla, el SnackBar muestra el mensaje de error (RF10).

## Tecnologías

| Herramienta | Versión |
|---|---|
| Flutter (canal stable) | 3.50.0 (la guía referencia 3.44.8; el proyecto declara `sdk: ^3.12.0` y no usa `material_ui` para compilar también con esa versión) |
| Dart | 3.14.0 (compatible desde 3.12.2) |
| sqflite | ^2.4.6 |
| path | ^1.9.1 |
| SQLite | motor incluido en Android |
| sqflite_common_ffi | ^2.4.7 (solo `dev_dependencies`, para las pruebas unitarias en el PC) |
| Emulador | Android 15 (API 35), `x86_64` |
| Control de versiones | Git + GitHub |

## Requisitos

- Flutter SDK estable instalado (`flutter doctor` sin errores en *Android toolchain*).
- Android SDK con la plataforma 36 y un emulador o un teléfono Android (la app **no** está pensada para Windows ni Web, porque sqflite no funciona ahí sin configuración adicional).
- JDK 17 o superior (el que trae Android Studio sirve).
- Git.

## Instalación y ejecución

```bash
git clone https://github.com/khoopper/laboratorio-inventario-sqlite.git
cd laboratorio-inventario-sqlite
flutter pub get
flutter devices        # verificar que aparece el emulador o el teléfono Android
flutter analyze        # debe terminar sin errores
flutter test           # pruebas unitarias del modelo, la base de datos, las validaciones y la tarjeta
flutter run            # ejecutar en el dispositivo Android
```

La base de datos y la tabla se crean solas la primera vez que se abre la app (RF1); no hay que ejecutar ningún script.

## Estructura de carpetas

```
lib/
  main.dart                              # MaterialApp, tema iOS oscuro y carga del shader
  models/producto.dart                   # Clase Producto: toMap, fromMap, copyWith
  database/database_helper.dart          # Singleton: apertura, onCreate y CRUD parametrizado
  screens/lista_productos_screen.dart    # Lista, estado vacío, carga, errores, eliminar
  screens/formulario_producto_screen.dart# Crear / editar con validaciones
  widgets/producto_card.dart             # Tarjeta reutilizable con diálogo de confirmación
  widgets/vidrio.dart                    # Láminas de vidrio líquido, fondo UTEC y SnackBar
shaders/vidrio_liquido.frag              # Refracción del vidrio (fragment shader)
assets/utec/                             # Escudo y logotipo de la UTEC (marca de agua)
test/
  producto_test.dart                     # Modelo
  database_helper_test.dart              # CRUD sobre SQLite real (FFI)
  validaciones_test.dart                 # Mensajes exactos de validación
  formato_dinero_test.dart               # Formato monetario del encabezado
  producto_card_test.dart                # Tarjeta y diálogo Confirmar/Cancelar
docs/
  matriz_pruebas.md                      # Matriz de pruebas funcionales P01–P16
  evidencias/                            # Capturas E1–E8
```

## Base de datos

Archivo `inventario.db` (ruta obtenida con `getDatabasesPath()` + `join()`), versión 1, creada en `onCreate`:

```sql
CREATE TABLE productos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  descripcion TEXT,
  precio REAL NOT NULL CHECK (precio >= 0),
  cantidad INTEGER NOT NULL CHECK (cantidad >= 0)
);
```

## Operaciones CRUD

Todas pasan por `DatabaseHelper` (la interfaz nunca usa sqflite directamente), usan consultas parametrizadas y están dentro de `try/catch`. Si fallan, lanzan `DatabaseHelperException` con un mensaje que la interfaz muestra al usuario (RF10).

| Operación | Método | Detalle |
|---|---|---|
| **Create** | `Future<int> insertarProducto(Producto p)` | `db.insert('productos', p.toMap())`; devuelve el id generado |
| **Read** | `Future<List<Producto>> obtenerProductos()` | `db.query('productos', orderBy: 'nombre COLLATE NOCASE ASC')` |
| **Update** | `Future<int> actualizarProducto(Producto p)` | `where: 'id = ?', whereArgs: [p.id]`; devuelve filas afectadas |
| **Delete** | `Future<int> eliminarProducto(int id)` | `where: 'id = ?', whereArgs: [id]`; devuelve filas afectadas |

## Validaciones

| Caso | Mensaje |
|---|---|
| Nombre vacío | «El nombre es obligatorio» |
| Precio no numérico | «Ingrese un precio numérico» |
| Precio negativo | «El precio no puede ser negativo» |
| Cantidad no entera | «Ingrese una cantidad entera válida» |
| Cantidad negativa | «La cantidad no puede ser negativa» |
| Descripción vacía | Se permite; la lista muestra «Sin descripción» |

## Requisitos funcionales

| RF | Descripción | Dónde se cumple | Prueba |
|---|---|---|---|
| RF1 | BD y tabla se crean solas | `DatabaseHelper._abrir` / `onCreate` | P01, E1 |
| RF2 | Registrar productos | `FormularioProductoScreen` + `insertarProducto` | P02, P04, E2 |
| RF3 | Validaciones | `validarNombre`, `validarPrecio`, `validarCantidad` | P08–P12, E6 |
| RF4 | Consultar todos | `obtenerProductos` + `ListView` | P03, P04, E3 |
| RF5 | Mensaje sin productos | Estado vacío de la lista | P01, P16 |
| RF6 | Editar | Formulario en modo edición + `actualizarProducto` | P05, E4 |
| RF7 | Eliminar con confirmación | Diálogo en `ProductoCard` + `eliminarProducto` | P06, P07, E5 |
| RF8 | SnackBar de confirmación | Formulario y lista | P02, P05, P06 |
| RF9 | Persistencia | SQLite en el almacenamiento de la app | P13–P15, E7 |
| RF10 | Mensajes de error de BD | `DatabaseHelperException` → SnackBar / aviso con *Reintentar* | `test/database_helper_test.dart` |

## Pruebas y evidencias

- **Matriz de pruebas funcionales P01–P16:** [docs/matriz_pruebas.md](docs/matriz_pruebas.md), con el resultado obtenido y el estado de cada caso.
- **Evidencias** en [docs/evidencias/](docs/evidencias/): capturas reales del emulador Android tomadas con `adb exec-out screencap` el 02/12/2026 durante la ejecución de la matriz, agrupadas por caso con un título. E1 combina la captura de una consola real que consulta `inventario.db` dentro del emulador (`adb shell run-as … sqlite3`) con la pantalla de la app; se tomó al final, volviendo a registrar los productos del estado de P12, porque la matriz termina vaciando la tabla en P16.

| Evidencia | Archivo |
|---|---|
| E1 Base de datos funcionando | [E1_base_datos.png](docs/evidencias/E1_base_datos.png) |
| E2 Registro | [E2_registro.png](docs/evidencias/E2_registro.png) |
| E3 Consulta | [E3_consulta.png](docs/evidencias/E3_consulta.png) |
| E4 Actualización (antes / después) | [E4_actualizacion_antes.png](docs/evidencias/E4_actualizacion_antes.png) · [E4_actualizacion_despues.png](docs/evidencias/E4_actualizacion_despues.png) |
| E5 Eliminación | [E5_eliminacion.png](docs/evidencias/E5_eliminacion.png) |
| E6 Validaciones | [E6_validaciones.png](docs/evidencias/E6_validaciones.png) |
| E7 Persistencia | [E7_persistencia.png](docs/evidencias/E7_persistencia.png) |
| E8 Matriz de pruebas | [E8_matriz_pruebas.png](docs/evidencias/E8_matriz_pruebas.png) |

- **Pruebas automatizadas:** `flutter test` ejecuta 22 pruebas (modelo, CRUD sobre SQLite, validaciones, formato monetario y diálogo de eliminación).

## Conclusiones

1. **SQLite con sqflite cubre bien la persistencia local de una app móvil.** Con `openDatabase` + `onCreate` la base y la tabla se crean solas en el primer arranque, y los datos sobreviven al cierre completo de la app (P13–P15) sin configuración adicional.
2. **Diseñar la tabla con restricciones protege los datos aunque falle la interfaz.** Los `CHECK (precio >= 0)` y `CHECK (cantidad >= 0)` son una segunda línea de defensa: si un valor inválido llegara a la base, SQLite lo rechaza y el usuario ve un mensaje (RF10), como demuestra la prueba automatizada.
3. **Separar la interfaz de la capa de datos simplifica las pruebas.** Como las pantallas solo hablan con `DatabaseHelper` (Singleton) y todas las consultas usan `where`/`whereArgs`, el CRUD se probó por separado sobre SQLite real con `sqflite_common_ffi`, sin abrir la app, y sin riesgo de inyección SQL.
4. **Validar antes de guardar evita estados inconsistentes.** Los mensajes exactos de la guía aparecen debajo de cada campo y ninguna entrada inválida llega a la base: después de P08–P11 la tabla seguía con 3 filas.
5. **Una matriz ejecutada de verdad da confianza.** Las 16 pruebas se ejecutaron en el emulador con resultados reales y quedaron 16/16 aprobadas, junto con 22 pruebas automatizadas y `flutter analyze` sin observaciones. Así se trabaja la calidad del software como un proceso medible y repetible, no como una impresión.

