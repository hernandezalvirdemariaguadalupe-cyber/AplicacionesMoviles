/// Productos que vende la Cafetería ESCOM.
///
/// El costo es lo que paga el jugador por cada pieza de insumo; el precio de
/// venta lo decide el jugador en P4 dentro de [precioMinimo]..[precioMaximo].
enum Producto {
  torta('Torta', emoji: '🥪', costo: 18, precioInicial: 35, perecedero: true),
  cafe('Café', emoji: '☕', costo: 8, precioInicial: 20, perecedero: true),
  burrito(
    'Burrito',
    emoji: '🌯',
    costo: 15,
    precioInicial: 30,
    perecedero: true,
  ),
  agua('Agua', emoji: '💧', costo: 7, precioInicial: 15, perecedero: false);

  const Producto(
    this.nombre, {
    required this.emoji,
    required this.costo,
    required this.precioInicial,
    required this.perecedero,
  });

  final String nombre;
  final String emoji;

  /// Costo del insumo en pesos.
  final int costo;

  /// Precio de venta con el que empieza una partida nueva.
  final int precioInicial;

  /// Si es `true`, lo que sobra al cerrar el día se pierde (P6: "se pierden").
  /// Si es `false`, se guarda para el día siguiente (P6: "se guardan").
  final bool perecedero;

  /// Regla de P4: el precio va del costo a 3 veces el costo.
  int get precioMinimo => costo;
  int get precioMaximo => costo * 3;
}
