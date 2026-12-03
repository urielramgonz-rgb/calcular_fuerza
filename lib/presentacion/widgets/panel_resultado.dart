// INICIO DEL ARCHIVO panel_resultado.dart

// Flutter aporta el contenedor y los estilos que presenta el resultado.
import 'package:flutter/material.dart';

/// INICIO DE LA CLASE PanelResultado
/// Presenta el índice calculado en una tarjeta visual destacada.
class PanelResultado extends StatelessWidget {
  /// Texto ya formateado que la tarjeta debe mostrar.
  final String resultado;

  /// Constructor que recibe el resultado numérico convertido a texto.
  const PanelResultado({super.key, required this.resultado});

  /// Construye la tarjeta que hace visible el valor calculado.
  @override
  Widget build(BuildContext context) {
    // Container aporta fondo, espacio interno y esquinas redondeadas.
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FB),
        borderRadius: BorderRadius.circular(14),
      ),

      // Text muestra el valor alineado al centro y con énfasis visual.
      child: Text(
        'Resultado: $resultado',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: const Color(0xFF0D47A1),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// FIN DE LA CLASE PanelResultado

// FIN DEL ARCHIVO panel_resultado.dart
