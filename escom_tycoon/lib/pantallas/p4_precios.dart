import 'package:material_ui/material_ui.dart';

import '../widgets/pantalla_pendiente.dart';

/// P4. Precios de venta.
/// Responsable: Integrante 3 — TODO: reemplazar este marcador.
///
/// Qué debe hacer (ver maqueta P4):
/// - `PanelJuego(titulo: 'Precios de venta', onCerrar: ...)`.
/// - Tabla Producto | Costo | Precio | Ganas, con `SelectorCantidad(
///   prefijo: r'$', minimo: p.precioMinimo, maximo: p.precioMaximo)`.
///   "Ganas" = precio − costo en verde (`Colores.verde`).
/// - Leyenda: "Precio permitido: entre el costo y 3 veces el costo.
///   Más caro = menos clientes."
/// - GUARDAR PRECIOS → `juego.fijarPrecios(precios)` y regresar a P2.
class PantallaPrecios extends StatelessWidget {
  const PantallaPrecios({super.key});

  @override
  Widget build(BuildContext context) {
    return PantallaPendiente(
      titulo: 'P4. Precios',
      responsable: 'Integrante 3',
      requisitos: const [
        'Tabla de precios con − / + dentro del rango permitido',
        'Columna "Ganas" (precio − costo)',
        'Botón GUARDAR PRECIOS',
      ],
      atajos: [('Regresar', () => Navigator.pop(context))],
    );
  }
}
