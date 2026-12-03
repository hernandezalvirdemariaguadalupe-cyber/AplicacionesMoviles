import 'package:material_ui/material_ui.dart';

import '../tema.dart';
import 'comunes.dart';

/// Estado ERROR: "No se pudo guardar la partida".
///
/// Uso (por ejemplo en el menú de pausa de P2):
/// ```dart
/// if (!await juego.guardar() && context.mounted) {
///   await DialogoErrorGuardado.mostrar(
///     context,
///     dia: juego.actual.dia,
///     onReintentar: juego.guardar,
///   );
/// }
/// ```
/// Regresa `true` si al final sí se guardó.
class DialogoErrorGuardado extends StatefulWidget {
  const DialogoErrorGuardado({
    super.key,
    required this.dia,
    required this.onReintentar,
  });

  final int dia;
  final Future<bool> Function() onReintentar;

  static Future<bool> mostrar(
    BuildContext context, {
    required int dia,
    required Future<bool> Function() onReintentar,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          DialogoErrorGuardado(dia: dia, onReintentar: onReintentar),
    );
    return ok ?? false;
  }

  @override
  State<DialogoErrorGuardado> createState() => _DialogoErrorGuardadoState();
}

class _DialogoErrorGuardadoState extends State<DialogoErrorGuardado> {
  bool _intentando = false;

  Future<void> _reintentar() async {
    setState(() => _intentando = true);
    final ok = await widget.onReintentar();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _intentando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          decoration: BoxDecoration(
            color: Colores.papel,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colores.rojo, width: 2),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colores.rojo),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'No se pudo guardar la partida',
                      style: TextStyle(
                        color: Colores.rojo,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(),
              Text(
                'Tu progreso del día ${widget.dia} sigue en pantalla.\n'
                'Intenta de nuevo antes de salir.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: BotonJuego(
                      texto: _intentando ? 'Guardando…' : 'Reintentar',
                      onPressed: _intentando ? null : _reintentar,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BotonJuego(
                      texto: 'Cerrar',
                      estilo: EstiloBoton.azul,
                      onPressed: _intentando
                          ? null
                          : () => Navigator.of(context).pop(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
