
import 'package:shared_preferences/shared_preferences.dart';


import '../domain/entidad_fuerza.dart';


class PreferenciasCompartidas {

  final SharedPreferencesAsync _almacen = SharedPreferencesAsync();


  static const String _clavePeso = 'imc_peso_kg';


  static const String _claveEstatura = 'imc_estatura_metros';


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


  Future<void> guardarMedidas(DatosFuerza medidas) async {

    await _almacen.setDouble(_clavePeso, medidas.masaKg);


    await _almacen.setDouble(_claveEstatura, medidas.aceleracionMS);
  }


  Future<void> eliminarMedidas() async {

    await _almacen.remove(_clavePeso);


    await _almacen.remove(_claveEstatura);
  }
}

