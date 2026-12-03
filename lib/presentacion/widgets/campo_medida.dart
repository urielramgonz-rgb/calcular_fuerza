// INICIO DEL ARCHIVO campo_medida.dart

// Flutter aporta los controles de texto, iconos y estilos visuales usados aquí.
import 'package:flutter/material.dart';

/// INICIO DE LA CLASE CampoMedida
/// Widget reutilizable para capturar una medida con su unidad e icono.
class CampoMedida extends StatelessWidget {
  /// Controlador que conecta el campo con el estado de la pantalla.
  final TextEditingController controller;

  /// Texto que identifica la medida, por ejemplo «Peso» o «Estatura».
  final String etiqueta;

  /// Unidad que se muestra al final del campo, como «kg» o «m».
  final String unidad;

  /// Icono que ayuda a reconocer visualmente la medida.
  final IconData icono;

  /// Indica si el usuario puede editar el campo mientras cargan preferencias.
  final bool habilitado;

  /// Constructor que exige los datos necesarios para pintar el campo.
  const CampoMedida({
    super.key,
    required this.controller,
    required this.etiqueta,
    required this.unidad,
    required this.icono,
    required this.habilitado,
  });

  /// Construye el campo numérico que recibe una de las medidas del cálculo.
  @override
  Widget build(BuildContext context) {
    // TextField muestra el editor y el controlador conserva el texto ingresado.
    return TextField(
      controller: controller,
      enabled: habilitado,

      // Activa un teclado numérico que también permite escribir decimales.
      keyboardType: const TextInputType.numberWithOptions(decimal: true),

      // InputDecoration muestra nombre, unidad, icono y fondo del campo.
      decoration: InputDecoration(
        labelText: etiqueta,
        suffixText: unidad,
        prefixIcon: Icon(icono),
        filled: true,
        fillColor: const Color(0xFFF8FAFD),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

/// FIN DE LA CLASE CampoMedida

// FIN DEL ARCHIVO campo_medida.dart
