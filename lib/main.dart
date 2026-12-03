
import 'package:flutter/material.dart';


import 'presentacion/screens/pantalla_fuerza.dart';


void main() {
  runApp(const AplicacionIMC());
}


class AplicacionIMC extends StatelessWidget {
  
  const AplicacionIMC({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Calcular de Fuerza',

      // Define la paleta y el fondo compartidos por las pantallas.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF1F6FC),
      ),

      // Abre directamente la calculadora como primera pantalla.
      home: const PantallaFuerza(),
    );
  }
}

/// FIN DE LA CLASE AplicacionIMC

// FIN DEL ARCHIVO main.dart
