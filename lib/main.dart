// ignore: deprecated_member_use
import 'package:flutter/material.dart'; // material_ui exige Flutter >= 3.47; así compila con 3.44.8 y 3.50.

import 'screens/lista_productos_screen.dart';

void main() => runApp(const InventarioApp());

class InventarioApp extends StatelessWidget {
  const InventarioApp({super.key});

  static const Color teal = Color(0xFF0F766E);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        appBarTheme: const AppBarTheme(backgroundColor: teal, foregroundColor: Colors.white),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: teal,
          foregroundColor: Colors.white,
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF134E4A),
        ),
      ),
      home: const ListaProductosScreen(),
    );
  }
}
