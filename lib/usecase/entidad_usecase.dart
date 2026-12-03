// INICIO DEL ARCHIVO entidad_usecase.dart

// El caso de uso crea y devuelve entidades del dominio.
import '../domain/entidad_fuerza.dart';

/// INICIO DE LA CLASE EntidadUseCase
/// Contiene las reglas necesarias para convertir entradas y calcular el IMC.
/// La pantalla delega aquí la validación para no mezclarla con el diseño.
class EntidadUseCase {
  /// Constructor constante porque esta clase no conserva estado mutable.
  const EntidadUseCase();

  /// Ejecuta el flujo completo: convierte, valida y calcula las medidas.
  ResultadoIMC ejecutar({
    required String masaTexto,
    required String aceleracionTexto,
  }) {
    // Convierte las entradas escritas a números; admite coma o punto decimal.
    final double? masaKg = _convertirNumero(masaTexto);
    final double? aceleracionMS = _convertirNumero(aceleracionTexto);

    // Revisa las reglas del problema antes de construir la entidad.
    final String? mensajeError = _validarMedidas(
      masaKg: masaKg,
      aceleracionMS: aceleracionMS,
    );

    // Una entrada inválida detiene el cálculo y entrega el motivo a la pantalla.
    if (mensajeError != null) {
      throw FormatException(mensajeError);
    }

    // La validación confirmó que los dos valores existen y son mayores que cero.
    final DatosFuerza medidas = DatosFuerza(
      masaKg: masaKg!,
      aceleracionMS: aceleracionMS!,
    );

    // Usa la fórmula de la entidad y devuelve tanto las medidas como el índice.
    return ResultadoIMC(medidas: medidas, indice: medidas.calcularFuerza());
  }

  /// Convierte una entrada escrita a double y rechaza texto o valores infinitos.
  double? _convertirNumero(String texto) {
    // Quita espacios y reemplaza coma decimal para aceptar formatos comunes.
    final String entrada = texto.trim().replaceAll(',', '.');

    // tryParse devuelve null si el texto no representa un número válido.
    final double? valor = double.tryParse(entrada);

    // Rechaza valores ausentes, infinito o no numéricos antes de continuar.
    if (valor == null || !valor.isFinite) {
      return null;
    }

    // Regresa el número válido para las reglas de dominio.
    return valor;
  }

  /// Comprueba que el peso y la estatura existan y sean mayores que cero.
  String? _validarMedidas({
    required double? masaKg,
    required double? aceleracionMS,
  }) {
    // Informa si el peso no se pudo interpretar como un número finito.
    if (masaKg == null) {
      return 'Escribe una masa valida en kilogramos.';
    }

    if (aceleracionMS == null) {
      return 'Escribe una aceleracion válida en metros.';
    }

    if (masaKg <= 0) {
      return 'La masa debe ser mayor que cero.';
    }


    if (aceleracionMS <= 0) {
      return 'La aceleracion debe ser mayor que cero.';
    }

    return null;
  }


  String formatearResultado(double indice) => indice.toStringAsFixed(2);
}

