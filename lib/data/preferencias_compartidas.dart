// INICIO DEL ARCHIVO preferencias_compartidas.dart

// Este paquete permite guardar y leer valores sencillos en el dispositivo.
import 'package:shared_preferences/shared_preferences.dart';

// La capa de datos necesita la entidad para devolver las medidas guardadas.
import '../domain/entidad_fuerza.dart';

/// INICIO DE LA CLASE PreferenciasCompartidas
/// Encapsula el acceso al almacenamiento local de preferencias.
/// La pantalla no necesita conocer las claves ni los detalles del paquete.
class PreferenciasCompartidas {
  /// API asíncrona recomendada por shared_preferences para leer y escribir.
  final SharedPreferencesAsync _almacen = SharedPreferencesAsync();

  /// Clave local que identifica el peso guardado en kilogramos.
  static const String _clavePeso = 'imc_peso_kg';

  /// Clave local que identifica la estatura guardada en metros.
  static const String _claveEstatura = 'imc_estatura_metros';

  /// Lee ambas medidas; devuelve null si todavía no se habían guardado.
  Future<DatosFuerza?> cargarMedidas() async {
    // Cada lectura espera la respuesta del almacenamiento del dispositivo.
    final double? masaKg = await _almacen.getDouble(_clavePeso);
    final double? estaturaMetros = await _almacen.getDouble(_claveEstatura);

    // Si falta una de las dos medidas, no hay un conjunto completo que cargar.
    if (masaKg == null || estaturaMetros == null) {
      return null;
    }

    // Convierte los dos valores persistidos nuevamente en una entidad dominio.
    return DatosFuerza(masaKg: masaKg, aceleracionMS: estaturaMetros);
  }

  /// Guarda el peso y la estatura después de un cálculo válido.
  Future<void> guardarMedidas(DatosFuerza medidas) async {
    // Escribe el peso usando la clave que se usará para recuperarlo.
    await _almacen.setDouble(_clavePeso, medidas.masaKg);

    // Escribe la estatura por separado para poder leerla como número decimal.
    await _almacen.setDouble(_claveEstatura, medidas.aceleracionMS);
  }

  /// Elimina las medidas persistidas cuando se solicita limpiar el formulario.
  Future<void> eliminarMedidas() async {
    // Quita el peso guardado para que no vuelva a aparecer al abrir la app.
    await _almacen.remove(_clavePeso);

    // Quita la estatura guardada de la misma forma.
    await _almacen.remove(_claveEstatura);
  }
}

/// FIN DE LA CLASE PreferenciasCompartidas

// FIN DEL ARCHIVO preferencias_compartidas.dart
