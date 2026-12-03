import 'package:material_ui/material_ui.dart';

import '../estado/juego_scope.dart';
import '../widgets/comunes.dart';
import '../widgets/escenario.dart';
import 'rutas.dart';

/// Estado CARGA: "Cargando partida…" mientras se lee el guardado.
/// Responsable: Integrante 1.
class PantallaCarga extends StatefulWidget {
  const PantallaCarga({super.key});

  @override
  State<PantallaCarga> createState() => _PantallaCargaState();
}

class _PantallaCargaState extends State<PantallaCarga> {
  String? _error;
  bool _iniciado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_iniciado) {
      _iniciado = true;
      _cargar();
    }
  }

  Future<void> _cargar() async {
    setState(() => _error = null);
    final juego = JuegoScope.leer(context);
    try {
      // Pequeña espera para que el estado de carga no parpadee.
      final espera = Future<void>.delayed(const Duration(milliseconds: 700));
      final hay = await juego.cargarPartida();
      await espera;
      if (!mounted) return;
      if (hay) {
        Navigator.pushReplacementNamed(context, Rutas.puesto);
      } else {
        setState(() => _error = 'No hay una partida guardada.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'El archivo de la partida está dañado.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const BarraEstado(partida: null),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned(
                  left: 24,
                  top: 16,
                  child: PuestoCafeteria(atenuado: true),
                ),
                const Positioned(
                  left: 12,
                  top: 8,
                  child: EtiquetaEstado(texto: 'Carga'),
                ),
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.45),
                  ),
                ),
                if (_error == null)
                  const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 16),
                      Text(
                        'Cargando partida…',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: PanelJuego(
                      titulo: 'No se pudo cargar',
                      etiqueta: 'Error',
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: BotonJuego(
                                  texto: 'Reintentar',
                                  onPressed: _cargar,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: BotonJuego(
                                  texto: 'Volver',
                                  estilo: EstiloBoton.azul,
                                  onPressed: () =>
                                      Navigator.pushReplacementNamed(
                                        context,
                                        Rutas.inicio,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
