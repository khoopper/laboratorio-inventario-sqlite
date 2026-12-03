# Matriz de pruebas funcionales — Inventario (P01–P16)

| | |
|---|---|
| **Estudiante** | Brandon Antonio Silvestre Ramírez — Carné 2917712022 |
| **Asignatura** | Técnicas de Calidad de Software 01 (ETPS3) — Ciclo 02-2026 |
| **Fecha de ejecución** | 2 de diciembre de 2026 (hora de El Salvador, UTC-6) |
| **Versión probada** | commit `424d85b` · compilación debug |
| **Entorno** | Flutter 3.50.0 · Dart 3.14.0 · emulador Android 15 (API 35, x86_64, Impeller) |
| **Resultado** | **16 de 16 pruebas aprobadas** |

**Cómo se ejecutó.** Cada caso se ejecutó sobre la app instalada en el emulador, partiendo de una instalación limpia y en el orden de la tabla. Los toques y el texto se enviaron con `adb shell input` (toques sobre los botones reales y texto escrito en los campos). El resultado obtenido se leyó de la pantalla (árbol de accesibilidad con `uiautomator` y captura con `screencap`) y, cuando aplica, de la propia base de datos con `run-as edu.curso.inventario_sqlite sqlite3 databases/inventario.db`. Ninguna prueba se marcó sin ejecutarla.

| ID | Caso | Datos de entrada | Resultado esperado | Resultado obtenido | Estado | Observaciones | Evidencia |
|---|---|---|---|---|---|---|---|
| P01 | Consultar con BD vacía | Primer arranque, app recién instalada | «No hay productos registrados» | Antes de abrir no existía `databases/`; al abrir se creó `inventario.db` y la lista mostró «No hay productos registrados» (20:23). | Aprobada | Confirma también RF1 (creación automática). | E1 |
| P02 | Registrar producto | Cuaderno / Rayado / 3.50 / 25 | SnackBar «Producto guardado» y producto visible | Se mostró el SnackBar «Producto guardado» y la tarjeta «Cuaderno · $3.50 · Rayado · Cantidad: 25» (20:23). | Aprobada | — | E2 |
| P03 | Consultar | — | Se muestran los 4 datos del producto | La tarjeta muestra nombre, descripción, precio con formato monetario y cantidad (20:23). | Aprobada | — | E3 |
| P04 | Registrar 3 productos más | Lápiz 0.50/100 · Borrador 0.75/40 · Regla 1.20/15 | 4 productos ordenados alfabéticamente | Orden mostrado: Borrador, Cuaderno, Lápiz, Regla (20:25). | Aprobada | Lápiz y Borrador sin descripción: se ve «Sin descripción». | E3 |
| P05 | Actualizar Cuaderno | Precio 4.00, cantidad 20 | Cambios reflejados en la lista | SnackBar «Producto actualizado»; la tarjeta quedó «Cuaderno · $4.00 · Rayado · Cantidad: 20» (20:25). | Aprobada | — | E4 |
| P06 | Eliminar y confirmar | Regla → Confirmar | Desaparece + SnackBar | Apareció la alerta Confirmar/Cancelar; al confirmar, Regla desapareció y se mostró «Producto eliminado». Quedaron: Borrador, Cuaderno, Lápiz (20:25). | Aprobada | El SnackBar se verificó en la captura (E5). | E5 |
| P07 | Eliminar y cancelar | Lápiz → Cancelar | El producto permanece | Al cancelar, Lápiz siguió en la lista: Borrador, Cuaderno, Lápiz (20:26). | Aprobada | — | E5 |
| P08 | Nombre vacío | Nombre «» · precio 1.00 · cantidad 5 | «El nombre es obligatorio», no guarda | Se mostró «El nombre es obligatorio» y el formulario no se cerró (20:26). | Aprobada | — | E6 |
| P09 | Precio no numérico | Precio «abc» | «Ingrese un precio numérico», no guarda | Se mostró «Ingrese un precio numérico» y no se guardó (20:26). | Aprobada | — | E6 |
| P10 | Precio negativo | Precio -5 | «El precio no puede ser negativo», no guarda | Se mostró «El precio no puede ser negativo» y no se guardó (20:27). | Aprobada | — | E6 |
| P11 | Cantidad no válida | Cantidad 2.5 y luego -1 | Mensajes de cantidad, no guarda | 2.5 → «Ingrese una cantidad entera válida»; -1 → «La cantidad no puede ser negativa». Tras P08–P11 la tabla seguía con 3 filas (20:28). | Aprobada | Se comprobó con `SELECT COUNT(*)` que P08–P11 no insertaron nada. | E6 |
| P12 | Descripción vacía | Marcador / «» / 1.10 / 8 | Guarda y la lista muestra «Sin descripción» | Se guardó y la tarjeta muestra «Marcador · $1.10 · Sin descripción · Cantidad: 8» (20:28). | Aprobada | En la BD la descripción queda como texto vacío. | E1 |
| P13 | Cerrar la app por completo | Recientes → deslizar la app hacia arriba | App cerrada sin desinstalar ni borrar datos | La app se quitó de recientes y `pidof edu.curso.inventario_sqlite` no devolvió proceso (20:28). | Aprobada | No se desinstaló ni se borraron datos. | E7 |
| P14 | Volver a abrir la app | Abrir desde el lanzador | Se recuperan los productos | Al abrir se listaron: Borrador, Cuaderno, Lápiz, Marcador (20:28). | Aprobada | — | E7 |
| P15 | Comparar antes/después | Lista y tabla antes y después del cierre | Persistencia confirmada | Las 4 tarjetas son idénticas antes y después, y `SELECT * FROM productos` devuelve las mismas filas. | Aprobada | — | E7 |
| P16 | Vaciar la lista y reabrir | Eliminar todos (Confirmar) → cerrar → abrir | «No hay productos registrados» | Tras eliminar todo, cerrar y reabrir se mostró «No hay productos registrados»; la tabla tiene 0 filas (20:29). | Aprobada | — | — |

## Requisitos funcionales cubiertos

| RF | Requisito | Pruebas | Estado |
|---|---|---|---|
| RF1 | BD y tabla se crean solas en el primer arranque | P01 · E1 | Cumple |
| RF2 | Registrar productos | P02, P04, P12 | Cumple |
| RF3 | Validaciones | P08–P12 | Cumple |
| RF4 | Consultar y mostrar todos | P03, P04 | Cumple |
| RF5 | Mensaje cuando no hay productos | P01, P16 | Cumple |
| RF6 | Editar | P05 | Cumple |
| RF7 | Eliminar con confirmación | P06, P07 | Cumple |
| RF8 | SnackBar al guardar, actualizar y eliminar | P02, P05, P06 | Cumple |
| RF9 | Persistencia tras cerrar y reabrir | P13–P15 | Cumple |
| RF10 | Mensaje de error si falla la BD | Prueba automatizada (ver abajo) | Cumple |

**RF10.** Desde la interfaz no se puede provocar un error de la base de datos, porque las validaciones lo impiden. Por eso se verificó con la prueba automatizada `test/database_helper_test.dart`: insertar un precio negativo directamente viola el `CHECK (precio >= 0)` y `DatabaseHelper` responde con `DatabaseHelperException('No se pudo guardar el producto')`, que es el mensaje que la interfaz muestra en un SnackBar.

## Pruebas automatizadas y análisis estático

- `flutter analyze`: **No issues found!**
- `flutter test`: **22 pruebas aprobadas** — modelo (`toMap`/`fromMap`/`copyWith`), CRUD sobre SQLite real (incluye orden alfabético, filas afectadas y el `CHECK` de RF10), los 5 mensajes de validación, formato monetario y el diálogo Confirmar/Cancelar de la tarjeta.
