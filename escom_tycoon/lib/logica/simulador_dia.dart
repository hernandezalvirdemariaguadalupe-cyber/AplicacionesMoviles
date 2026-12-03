import 'dart:math';

import '../modelo/producto.dart';
import 'reglas.dart';

/// Una venta (o intento de venta) durante el día. P5 la usa para animar al
/// cliente y mostrar la burbuja ("1 café").
class Venta {
  const Venta({
    required this.producto,
    required this.minuto,
    required this.atendido,
    required this.precio,
  });

  final Producto producto;
  final int minuto;

  /// `false` si el cliente quería el producto pero ya no había.
  final bool atendido;
  final int precio;
}

/// Simula un día de ventas de 7:00 a 15:00, minuto a minuto.
///
/// P5 llama a [avanzar] con un `Timer` (más minutos por tick = adelantar ⏩)
/// y, cuando [terminado] es `true`, entrega el simulador a
/// `JuegoController.terminarDia`.
class SimuladorDia {
  SimuladorDia({
    required Map<Producto, int> inventario,
    required Map<Producto, int> precios,
    required this.reputacion,
    Random? random,
  }) : _inventario = {for (final p in Producto.values) p: inventario[p] ?? 0},
       _precios = {
         for (final p in Producto.values) p: precios[p] ?? p.precioInicial,
       },
       _random = random ?? Random();

  /// Clientes esperados en un día por producto, con el precio al doble del
  /// costo y la reputación inicial.
  static const demandaBase = {
    Producto.torta: 30,
    Producto.cafe: 40,
    Producto.burrito: 20,
    Producto.agua: 25,
  };

  final Map<Producto, int> _inventario;
  final Map<Producto, int> _precios;

  /// Reputación con la que abrió el puesto.
  final double reputacion;
  final Random _random;

  int _minuto = Reglas.horaApertura;
  final Map<Producto, int> vendidos = {for (final p in Producto.values) p: 0};
  final Map<Producto, int> sinAtender = {for (final p in Producto.values) p: 0};
  final Map<Producto, int> ingresosPorProducto = {
    for (final p in Producto.values) p: 0,
  };

  /// Minuto actual del día (420 = 7:00).
  int get minuto => _minuto;
  bool get terminado => _minuto >= Reglas.horaCierre;

  /// Avance del día de 0.0 a 1.0 (barra de progreso de P5).
  double get progreso =>
      (_minuto - Reglas.horaApertura) /
      (Reglas.horaCierre - Reglas.horaApertura);

  /// Lo que queda en el mostrador.
  Map<Producto, int> get inventario => Map.unmodifiable(_inventario);
  int get ingresos => ingresosPorProducto.values.fold(0, (a, b) => a + b);
  int get totalVendidos => vendidos.values.fold(0, (a, b) => a + b);
  int get totalSinAtender => sinAtender.values.fold(0, (a, b) => a + b);

  /// Avanza [minutos] y regresa los clientes que llegaron en ese lapso.
  List<Venta> avanzar([int minutos = 1]) {
    final eventos = <Venta>[];
    for (var i = 0; i < minutos && !terminado; i++) {
      for (final p in Producto.values) {
        if (_random.nextDouble() >= tasaPorMinuto(p, _minuto)) continue;
        final precio = _precios[p]!;
        final hay = _inventario[p]! > 0;
        if (hay) {
          _inventario[p] = _inventario[p]! - 1;
          vendidos[p] = vendidos[p]! + 1;
          ingresosPorProducto[p] = ingresosPorProducto[p]! + precio;
        } else {
          sinAtender[p] = sinAtender[p]! + 1;
        }
        eventos.add(
          Venta(producto: p, minuto: _minuto, atendido: hay, precio: precio),
        );
      }
      _minuto++;
    }
    return eventos;
  }

  /// Probabilidad de que llegue un cliente de [p] en el minuto dado.
  double tasaPorMinuto(Producto p, int minuto) {
    const duracion = Reglas.horaCierre - Reglas.horaApertura;
    final porPrecio = 2 * Reglas.atractivoPrecio(p, _precios[p]!);
    final porReputacion = 0.5 + 0.25 * reputacion;
    final porHora = _factorHora(minuto) / _promedioFactorHora;
    return demandaBase[p]! / duracion * porPrecio * porReputacion * porHora;
  }

  /// Más clientes en el desayuno y alrededor del receso de las 11:00.
  static double _factorHora(int minuto) {
    if ((minuto - Reglas.horaReceso).abs() <= 30) return 3.0;
    if (minuto < Reglas.horaApertura + 60) return 1.5;
    return 0.8;
  }

  static final double _promedioFactorHora = () {
    var suma = 0.0;
    for (var m = Reglas.horaApertura; m < Reglas.horaCierre; m++) {
      suma += _factorHora(m);
    }
    return suma / (Reglas.horaCierre - Reglas.horaApertura);
  }();
}
