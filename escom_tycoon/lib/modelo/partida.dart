import '../logica/reglas.dart';
import 'producto.dart';

/// Estado completo de una partida. Es lo que se guarda en el teléfono.
class Partida {
  Partida({
    required this.saldo,
    required this.dia,
    required this.reputacion,
    Map<Producto, int> inventario = const {},
    Map<Producto, int> precios = const {},
    this.gastoDelDia = 0,
  }) : inventario = {for (final p in Producto.values) p: inventario[p] ?? 0},
       precios = {
         for (final p in Producto.values) p: precios[p] ?? p.precioInicial,
       };

  factory Partida.nueva() => Partida(
    saldo: Reglas.saldoInicial,
    dia: 1,
    reputacion: Reglas.reputacionInicial,
  );

  /// Dinero disponible en pesos.
  int saldo;

  /// Día actual (empieza en 1).
  int dia;

  /// De 0 a [Reglas.reputacionMaxima] (se dibuja como estrellas).
  double reputacion;

  /// Piezas en bodega por producto.
  final Map<Producto, int> inventario;

  /// Precio de venta por producto.
  final Map<Producto, int> precios;

  /// Lo gastado en insumos durante el día actual (para el resumen de P6).
  int gastoDelDia;

  bool get inventarioVacio => inventario.values.every((c) => c == 0);

  Map<String, dynamic> toJson() => {
    'version': 1,
    'saldo': saldo,
    'dia': dia,
    'reputacion': reputacion,
    'gastoDelDia': gastoDelDia,
    'inventario': {for (final e in inventario.entries) e.key.name: e.value},
    'precios': {for (final e in precios.entries) e.key.name: e.value},
  };

  factory Partida.fromJson(Map<String, dynamic> json) {
    Map<Producto, int> leerMapa(Object? valor) {
      final mapa = (valor as Map?)?.cast<String, dynamic>() ?? const {};
      return {
        for (final p in Producto.values)
          if (mapa[p.name] is num) p: (mapa[p.name] as num).toInt(),
      };
    }

    return Partida(
      saldo: (json['saldo'] as num).toInt(),
      dia: (json['dia'] as num).toInt(),
      reputacion: (json['reputacion'] as num).toDouble(),
      gastoDelDia: (json['gastoDelDia'] as num?)?.toInt() ?? 0,
      inventario: leerMapa(json['inventario']),
      precios: leerMapa(json['precios']),
    );
  }
}
