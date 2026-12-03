
class DatosFuerza {
  final double masaKg;
  final double aceleracionMS;

  const DatosFuerza({required this.masaKg, required this.aceleracionMS});
  double calcularFuerza() => masaKg * aceleracionMS;
}


class ResultadoIMC {
  final DatosFuerza medidas;
  final double indice;
  const ResultadoIMC({required this.medidas, required this.indice});
}
