import 'package:material_ui/material_ui.dart';

import 'estado/juego_controller.dart';
import 'estado/juego_scope.dart';
import 'pantallas/carga.dart';
import 'pantallas/p1_inicio.dart';
import 'pantallas/p2_mi_puesto.dart';
import 'pantallas/p3_comprar_insumos.dart';
import 'pantallas/p4_precios.dart';
import 'pantallas/p5_dia_en_curso.dart';
import 'pantallas/p6_resumen_dia.dart';
import 'pantallas/rutas.dart';
import 'tema.dart';

class EscomTycoonApp extends StatefulWidget {
  const EscomTycoonApp({super.key, this.controller});

  /// Permite inyectar un controlador en pruebas.
  final JuegoController? controller;

  @override
  State<EscomTycoonApp> createState() => _EscomTycoonAppState();
}

class _EscomTycoonAppState extends State<EscomTycoonApp> {
  late final JuegoController _controller =
      widget.controller ?? JuegoController();

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return JuegoScope(
      controller: _controller,
      child: MaterialApp(
        title: 'Cafetería ESCOM Tycoon',
        debugShowCheckedModeBanner: false,
        theme: temaJuego(),
        initialRoute: Rutas.inicio,
        routes: {
          Rutas.inicio: (_) => const PantallaInicio(),
          Rutas.carga: (_) => const PantallaCarga(),
          Rutas.puesto: (_) => const PantallaMiPuesto(),
          Rutas.comprar: (_) => const PantallaComprarInsumos(),
          Rutas.precios: (_) => const PantallaPrecios(),
          Rutas.dia: (_) => const PantallaDiaEnCurso(),
          Rutas.resumen: (_) => const PantallaResumenDia(),
        },
      ),
    );
  }
}
