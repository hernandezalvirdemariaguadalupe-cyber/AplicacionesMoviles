import 'package:material_ui/material_ui.dart';

import '../widgets/pantalla_pendiente.dart';
import 'rutas.dart';

/// P2. Mi puesto (pantalla principal).
/// Responsable: Integrante 2 — TODO: reemplazar este marcador.
///
/// Qué debe hacer (ver maqueta P2 y estados LISTA VACÍA / ERROR):
/// - `BarraEstado(partida: juego.actual, onMenu: ...)` arriba.
/// - `PuestoCafeteria()` a la izquierda y panel "Inventario" a la derecha
///   (`PanelJuego`) con las piezas de `juego.actual.inventario`; los ceros en
///   rojo (`Colores.rojo`).
/// - Botones: COMPRAR INSUMOS → `Rutas.comprar`, PRECIOS → `Rutas.precios`,
///   ABRIR PUESTO ▶ → `Rutas.dia`.
/// - Estado LISTA VACÍA (`juego.actual.inventarioVacio`): etiqueta "VACÍO",
///   puesto atenuado, mensaje "Tu inventario está vacío. Compra insumos para
///   abrir el puesto.", COMPRAR INSUMOS con `resaltado: true` y ABRIR PUESTO
///   deshabilitado (`onPressed: null`).
/// - Menú ☰ (Pausa): "Guardar partida" y "Menú principal". Si
///   `await juego.guardar()` es `false` → estado ERROR: botón "Error al
///   guardar" en rojo y `DialogoErrorGuardado.mostrar(...)`.
class PantallaMiPuesto extends StatelessWidget {
  const PantallaMiPuesto({super.key});

  @override
  Widget build(BuildContext context) {
    return PantallaPendiente(
      titulo: 'P2. Mi puesto',
      responsable: 'Integrante 2',
      requisitos: const [
        'Barra de estado, puesto e inventario',
        'Botones Comprar insumos, Precios y Abrir puesto',
        'Estado LISTA VACÍA',
        'Menú de pausa con guardar y estado ERROR',
      ],
      atajos: [
        ('Comprar insumos', () => Navigator.pushNamed(context, Rutas.comprar)),
        ('Precios', () => Navigator.pushNamed(context, Rutas.precios)),
        ('Abrir puesto', () => Navigator.pushNamed(context, Rutas.dia)),
        (
          'Menú principal',
          () => Navigator.pushNamedAndRemoveUntil(
            context,
            Rutas.inicio,
            (_) => false,
          ),
        ),
      ],
    );
  }
}
