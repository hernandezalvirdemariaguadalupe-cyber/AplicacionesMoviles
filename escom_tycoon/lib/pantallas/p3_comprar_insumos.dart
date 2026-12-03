import 'package:material_ui/material_ui.dart';

import '../widgets/pantalla_pendiente.dart';

/// P3. Comprar insumos.
/// Responsable: Integrante 3 — TODO: reemplazar este marcador.
///
/// Qué debe hacer (ver maqueta P3 y estado DATO INVÁLIDO):
/// - `PanelJuego(titulo: 'Comprar insumos', onCerrar: ...)` sobre el fondo.
/// - Tabla Producto | Costo | Cantidad | Subtotal, una fila por
///   `Producto.values`, con `SelectorCantidad` (paso sugerido: 5).
/// - Pie: "Total: $965 · Saldo: $2,000 · Después: $1,035" usando
///   `Reglas.validarCompra(carrito, saldo)` y `Reglas.dinero`.
/// - Botón COMPRAR $965 → `juego.comprar(carrito)` y regresar a P2.
/// - Estado DATO INVÁLIDO (`CompraSinSaldo`): etiqueta "DATO INVÁLIDO",
///   "Después" en rojo con ✕, botón deshabilitado y mensaje
///   "Te faltan $460. Reduce alguna cantidad."
class PantallaComprarInsumos extends StatelessWidget {
  const PantallaComprarInsumos({super.key});

  @override
  Widget build(BuildContext context) {
    return PantallaPendiente(
      titulo: 'P3. Comprar insumos',
      responsable: 'Integrante 3',
      requisitos: const [
        'Tabla de productos con cantidades − / +',
        'Total, saldo y saldo después',
        'Botón COMPRAR que descuenta el saldo',
        'Estado DATO INVÁLIDO cuando no alcanza el saldo',
      ],
      atajos: [('Regresar', () => Navigator.pop(context))],
    );
  }
}
