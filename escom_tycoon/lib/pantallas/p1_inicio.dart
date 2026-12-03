import 'package:material_ui/material_ui.dart';

import '../estado/juego_scope.dart';
import '../tema.dart';
import '../widgets/comunes.dart';
import '../widgets/escenario.dart';
import 'rutas.dart';

/// P1. Inicio y selección de partida.
/// Responsable: Integrante 1 (Hernández Alvirde María Guadalupe).
class PantallaInicio extends StatefulWidget {
  const PantallaInicio({super.key});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  bool? _hayGuardada;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hayGuardada == null) _revisarGuardada();
  }

  Future<void> _revisarGuardada() async {
    final hay = await JuegoScope.leer(context).hayPartidaGuardada();
    if (mounted) setState(() => _hayGuardada = hay);
  }

  Future<void> _nuevaPartida() async {
    if (_hayGuardada == true) {
      final seguir = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Empezar una partida nueva?'),
          content: const Text(
            'La partida guardada se reemplazará la próxima vez que guardes.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Empezar'),
            ),
          ],
        ),
      );
      if (seguir != true || !mounted) return;
    }
    JuegoScope.leer(context).nuevaPartida();
    Navigator.pushReplacementNamed(context, Rutas.puesto);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FondoEscom(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final anchoBoton = (c.maxWidth * 0.4).clamp(220.0, 380.0);
              return Column(
                children: [
                  SizedBox(height: c.maxHeight * 0.06),
                  const _Letrero(),
                  const Spacer(),
                  SizedBox(
                    width: anchoBoton,
                    child: BotonJuego(
                      key: const Key('nueva_partida'),
                      texto: 'Nueva partida',
                      onPressed: _nuevaPartida,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: anchoBoton,
                    child: BotonJuego(
                      key: const Key('cargar_partida'),
                      texto: 'Cargar partida',
                      estilo: EstiloBoton.azul,
                      onPressed: _hayGuardada == true
                          ? () => Navigator.pushReplacementNamed(
                              context,
                              Rutas.carga,
                            )
                          : null,
                    ),
                  ),
                  if (_hayGuardada == false)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Aún no hay una partida guardada',
                        style: TextStyle(
                          color: Colores.guindaOscuro,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const Spacer(flex: 2),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Letrero extends StatelessWidget {
  const _Letrero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: Colores.papel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colores.guinda, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 3)),
        ],
      ),
      child: const Text(
        'CAFETERÍA ESCOM TYCOON',
        style: TextStyle(
          color: Colores.guinda,
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
