import 'package:material_ui/material_ui.dart';

import '../modelo/producto.dart';
import '../tema.dart';

/// Fondo con el edificio de ESCOM (P1, P5 y el menú de pausa).
class FondoEscom extends StatelessWidget {
  const FondoEscom({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _EdificioPainter(),
      child: child ?? const SizedBox.expand(),
    );
  }
}

class _EdificioPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pisoY = h * 0.72;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, pisoY),
      Paint()..color = Colores.cielo,
    );

    // Edificio
    final edificio = Rect.fromLTWH(0, h * 0.18, w, pisoY - h * 0.18);
    canvas.drawRect(edificio, Paint()..color = Colores.edificio);
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.18, w * 0.42, h * 0.035),
      Paint()..color = Colores.guinda,
    );

    // Ventanas
    final ventana = Paint()..color = Colores.ventana;
    final anchoV = w * 0.04;
    final altoV = h * 0.055;
    for (var fila = 0; fila < 4; fila++) {
      for (var x = w * 0.03; x < w - anchoV; x += anchoV * 1.8) {
        canvas.drawRect(
          Rect.fromLTWH(x, h * 0.27 + fila * altoV * 1.7, anchoV, altoV),
          ventana,
        );
      }
    }

    // Puerta
    canvas.drawRect(
      Rect.fromLTWH(w * 0.12, pisoY - h * 0.13, w * 0.07, h * 0.13),
      Paint()..color = const Color(0xFF5B3A26),
    );

    // Piso con perspectiva
    canvas.drawRect(
      Rect.fromLTWH(0, pisoY, w, h - pisoY),
      Paint()..color = Colores.piso,
    );
    final linea = Paint()
      ..color = const Color(0xFFCDBEA9)
      ..strokeWidth = 1.5;
    for (var i = -4; i <= 8; i++) {
      canvas.drawLine(
        Offset(w * 0.5 + i * w * 0.04, pisoY),
        Offset(w * 0.5 + i * w * 0.16, h),
        linea,
      );
    }
    canvas.drawLine(Offset(0, h * 0.85), Offset(w, h * 0.85), linea);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Puesto con toldo de rayas guinda/blanco, letrero y repisa con productos.
///
/// [atenuado] lo dibuja deslavado (estados CARGA y VACÍO).
class PuestoCafeteria extends StatelessWidget {
  const PuestoCafeteria({super.key, this.atenuado = false, this.ancho = 260});

  final bool atenuado;
  final double ancho;

  @override
  Widget build(BuildContext context) {
    final guinda = atenuado ? const Color(0xFFB07A8A) : Colores.guinda;
    final franjas = 7;
    return Opacity(
      opacity: atenuado ? 0.75 : 1,
      child: SizedBox(
        width: ancho,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: guinda,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Text(
                'CAFETERÍA ESCOM',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                for (var i = 0; i < franjas; i++)
                  Expanded(
                    child: Container(
                      height: ancho * 0.16,
                      decoration: BoxDecoration(
                        color: i.isEven ? guinda : Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(14),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Container(
              height: ancho * 0.28,
              margin: EdgeInsets.symmetric(horizontal: ancho * 0.05),
              decoration: const BoxDecoration(
                border: Border.symmetric(
                  vertical: BorderSide(color: Color(0xFF6B4A33), width: 4),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final p in [
                        Producto.torta,
                        Producto.burrito,
                        Producto.torta,
                      ])
                        Text(p.emoji, style: TextStyle(fontSize: ancho * 0.07)),
                    ],
                  ),
                  Container(height: 4, color: const Color(0xFF6B4A33)),
                  SizedBox(height: ancho * 0.04),
                ],
              ),
            ),
            Container(
              height: ancho * 0.05,
              decoration: BoxDecoration(
                color: Colores.madera,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              height: ancho * 0.16,
              margin: EdgeInsets.symmetric(horizontal: ancho * 0.02),
              color: const Color(0xFF7B4E33),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Container(height: 8, color: guinda)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
