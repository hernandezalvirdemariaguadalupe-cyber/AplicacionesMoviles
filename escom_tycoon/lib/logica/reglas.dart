import '../modelo/producto.dart';

/// Reglas del juego en un solo lugar. Son funciones puras para poder
/// probarlas sin interfaz (ver `test/reglas_test.dart`).
abstract final class Reglas {
  static const saldoInicial = 2000;
  static const reputacionInicial = 2.0;
  static const reputacionMaxima = 3.0;

  /// Horario del puesto en minutos desde la medianoche.
  static const horaApertura = 7 * 60; // 7:00
  static const horaReceso = 11 * 60; // 11:00 (pico de clientes)
  static const horaCierre = 15 * 60; // 15:00

  /// Máximo de piezas que se pueden comprar de un producto en una sola compra.
  static const maximoPorCompra = 200;

  static int totalCompra(Map<Producto, int> carrito) =>
      carrito.entries.fold(0, (suma, e) => suma + e.key.costo * e.value);

  /// Valida el carrito de P3 contra el saldo disponible.
  static ResultadoCompra validarCompra(Map<Producto, int> carrito, int saldo) {
    if (carrito.values.any((c) => c < 0 || c > maximoPorCompra)) {
      return const CompraCantidadInvalida();
    }
    final total = totalCompra(carrito);
    if (total == 0) return const CompraVacia();
    if (total > saldo) {
      return CompraSinSaldo(total: total, faltante: total - saldo);
    }
    return CompraValida(total: total, saldoDespues: saldo - total);
  }

  /// Regla de P4: entre el costo y 3 veces el costo.
  static bool precioValido(Producto p, int precio) =>
      precio >= p.precioMinimo && precio <= p.precioMaximo;

  /// 1.0 si se vende al costo, 0.5 al doble y 0.0 al triple.
  /// "Más caro = menos clientes".
  static double atractivoPrecio(Producto p, int precio) =>
      (1 - (precio - p.costo) / (2 * p.costo)).clamp(0.0, 1.0);

  /// Sube la reputación si casi todos fueron atendidos y baja si muchos se
  /// fueron sin comprar porque se acabó el producto.
  static double nuevaReputacion({
    required double actual,
    required int vendidos,
    required int sinAtender,
  }) {
    final clientes = vendidos + sinAtender;
    if (clientes == 0) return (actual - 0.25).clamp(0.0, reputacionMaxima);
    final proporcion = sinAtender / clientes;
    final cambio = proporcion <= 0.1
        ? 0.25
        : proporcion > 0.3
        ? -0.25
        : 0.0;
    return (actual + cambio).clamp(0.0, reputacionMaxima);
  }

  /// `2000` → `$2,000`; `-460` → `-$460`.
  static String dinero(int pesos) {
    final digitos = pesos.abs().toString();
    final grupos = <String>[];
    for (var fin = digitos.length; fin > 0; fin -= 3) {
      grupos.insert(0, digitos.substring(fin - 3 < 0 ? 0 : fin - 3, fin));
    }
    final signo = pesos < 0 ? '-' : '';
    return '$signo\$${grupos.join(',')}';
  }

  /// `420` → `7:00`.
  static String hora(int minutoDelDia) {
    final minutos = (minutoDelDia % 60).toString().padLeft(2, '0');
    return '${minutoDelDia ~/ 60}:$minutos';
  }
}

/// Resultado de [Reglas.validarCompra].
sealed class ResultadoCompra {
  const ResultadoCompra();
}

class CompraValida extends ResultadoCompra {
  const CompraValida({required this.total, required this.saldoDespues});
  final int total;
  final int saldoDespues;
}

class CompraVacia extends ResultadoCompra {
  const CompraVacia();
}

/// Estado "DATO INVÁLIDO" de P3: "Te faltan $460. Reduce alguna cantidad."
class CompraSinSaldo extends ResultadoCompra {
  const CompraSinSaldo({required this.total, required this.faltante});
  final int total;
  final int faltante;
}

class CompraCantidadInvalida extends ResultadoCompra {
  const CompraCantidadInvalida();
}
