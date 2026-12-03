import 'producto.dart';

/// Datos que muestra P6 (Resumen del día).
class ResumenDia {
  const ResumenDia({
    required this.dia,
    required this.vendidos,
    required this.sobrantes,
    required this.ingresosPorProducto,
    required this.gastoInsumos,
    required this.clientesSinAtender,
    required this.reputacionAntes,
    required this.reputacionDespues,
  });

  final int dia;
  final Map<Producto, int> vendidos;

  /// Lo que quedó al cerrar. Usa [Producto.perecedero] para saber si
  /// "se pierden" (rojo) o "se guardan" (verde).
  final Map<Producto, int> sobrantes;
  final Map<Producto, int> ingresosPorProducto;
  final int gastoInsumos;

  /// Clientes que pidieron algo que ya no había.
  final int clientesSinAtender;
  final double reputacionAntes;
  final double reputacionDespues;

  int get ingresos => ingresosPorProducto.values.fold(0, (a, b) => a + b);
  int get ganancia => ingresos - gastoInsumos;
  int get totalVendidos => vendidos.values.fold(0, (a, b) => a + b);
}
