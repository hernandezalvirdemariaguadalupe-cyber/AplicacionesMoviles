import 'package:material_ui/material_ui.dart';

import '../widgets/pantalla_pendiente.dart';
import 'rutas.dart';

/// P6. Resumen del día.
/// Responsable: Integrante 4 — TODO: reemplazar este marcador.
///
/// Qué debe hacer (ver maqueta P6):
/// - Leer `juego.ultimoResumen` (un `ResumenDia`).
/// - `PanelJuego(titulo: 'Resumen del día', accion: 'Día ${r.dia}')`.
/// - Tabla Producto | Vendidos | Sobrantes | Ingreso. Sobrantes:
///   "2 (se pierden)" en rojo si `producto.perecedero`, "6 (se guardan)" en
///   verde si no, y "0" normal.
/// - "Ingresos $1,800 − Insumos $965 = Ganancia $835" (ganancia en verde, o
///   "Pérdida" en rojo si es negativa).
/// - Opcional: cambio de reputación (`reputacionAntes` → `reputacionDespues`).
/// - SIGUIENTE DÍA ▶ → regresar a P2.
class PantallaResumenDia extends StatelessWidget {
  const PantallaResumenDia({super.key});

  @override
  Widget build(BuildContext context) {
    return PantallaPendiente(
      titulo: 'P6. Resumen del día',
      responsable: 'Integrante 4',
      requisitos: const [
        'Tabla de vendidos, sobrantes e ingresos',
        'Sobrantes que se pierden / se guardan',
        'Ingresos − insumos = ganancia',
        'Botón SIGUIENTE DÍA',
      ],
      atajos: [
        (
          'Siguiente día',
          () => Navigator.pushNamedAndRemoveUntil(
            context,
            Rutas.puesto,
            (_) => false,
          ),
        ),
      ],
    );
  }
}
