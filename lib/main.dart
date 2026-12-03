// ignore: deprecated_member_use
import 'package:flutter/material.dart'; // material_ui exige Flutter >= 3.47; así compila con 3.44.8 y 3.50.
import 'package:flutter/services.dart';

import 'screens/lista_productos_screen.dart';
import 'widgets/vidrio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await cargarVidrioLiquido();
  runApp(const InventarioApp());
}

class InventarioApp extends StatelessWidget {
  const InventarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    const blanco = Colors.white;
    final esquema = ColorScheme.fromSeed(seedColor: Utec.vino, brightness: Brightness.dark).copyWith(
      primary: blanco,
      onPrimary: Utec.vinoProfundo,
      error: blanco,
      surface: Utec.fondoBajo,
      onSurface: blanco,
      onSurfaceVariant: blanco.withValues(alpha: 0.72),
    );

    return MaterialApp(
      title: 'Inventario',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        // Comportamiento de iPhone: transición con gesto de volver, rebote al desplazar, flecha de iOS.
        platform: TargetPlatform.iOS,
        colorScheme: esquema,
        scaffoldBackgroundColor: Colors.transparent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: blanco,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(color: blanco, fontSize: 17, fontWeight: FontWeight.w600),
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: blanco,
            textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.transparent,
          foregroundColor: blanco,
          elevation: 0,
          focusElevation: 0,
          hoverElevation: 0,
          highlightElevation: 0,
          shape: CircleBorder(),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          hintStyle: TextStyle(color: TextoVidrio.placeholder, fontSize: 17),
          errorStyle: const TextStyle(color: blanco, fontSize: 13, fontWeight: FontWeight.w600),
          errorMaxLines: 2,
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: blanco,
          selectionColor: blanco.withValues(alpha: 0.3),
          selectionHandleColor: blanco,
        ),
      ),
      home: const ListaProductosScreen(),
    );
  }
}
