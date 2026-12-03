import 'package:material_ui/material_ui.dart';

import '../estado/juego_scope.dart';
import '../widgets/pantalla_pendiente.dart';
import 'rutas.dart';

/// P5. Día en curso (pantalla de juego).
/// Responsable: Integrante 4 — TODO: reemplazar este marcador.
///
/// Qué debe hacer (ver maqueta P5):
/// - Al entrar: `final dia = juego.iniciarDia();` y un `Timer.periodic` que
///   llame `dia.avanzar(n)` (n mayor con el botón ⏩ para adelantar).
/// - `BarraEstado(partida: ..., minuto: dia.minuto,
///   extra: 'Ventas: ${dia.totalVendidos}')`; el saldo mostrado debe sumar
///   `dia.ingresos`.
/// - Barra de progreso 7:00 — receso 11:00 — 15:00 con `dia.progreso`.
/// - `FondoEscom` + `PuestoCafeteria` y clientes animados que llegan al
///   puesto; burbuja "1 café" por cada `Venta` (si `!venta.atendido`,
///   mostrar que se fue sin comprar).
/// - Recuadro "Mostrador" con `dia.inventario`.
/// - Al terminar (`dia.terminado`): `await juego.terminarDia(dia)` →
///   `Rutas.resumen` (si `guardado` es false, `DialogoErrorGuardado`).
class PantallaDiaEnCurso extends StatelessWidget {
  const PantallaDiaEnCurso({super.key});

  @override
  Widget build(BuildContext context) {
    return PantallaPendiente(
      titulo: 'P5. Día en curso',
      responsable: 'Integrante 4',
      requisitos: const [
        'Reloj del día con Timer y botón para adelantar',
        'Barra de progreso con el receso',
        'Clientes animados y burbujas de pedido',
        'Mostrador con el inventario restante',
      ],
      atajos: [
        (
          'Simular día completo',
          () async {
            final juego = JuegoScope.leer(context);
            final dia = juego.iniciarDia()..avanzar(24 * 60);
            await juego.terminarDia(dia);
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, Rutas.resumen);
            }
          },
        ),
      ],
    );
  }
}
