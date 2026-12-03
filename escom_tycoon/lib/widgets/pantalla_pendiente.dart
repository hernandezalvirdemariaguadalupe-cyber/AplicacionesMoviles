import 'package:material_ui/material_ui.dart';

import '../tema.dart';
import 'comunes.dart';

/// Marcador temporal para las pantallas que aún no se implementan.
/// Cada integrante reemplaza el `build` de su pantalla y borra este uso.
class PantallaPendiente extends StatelessWidget {
  const PantallaPendiente({
    super.key,
    required this.titulo,
    required this.responsable,
    required this.requisitos,
    this.atajos = const [],
  });

  final String titulo;
  final String responsable;
  final List<String> requisitos;

  /// Botones para seguir el flujo mientras la pantalla no existe.
  final List<(String, VoidCallback)> atajos;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colores.guinda,
        foregroundColor: Colors.white,
        title: Text(titulo),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: PanelJuego(
              titulo: 'Pendiente · $responsable',
              etiqueta: 'Por hacer',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final r in requisitos)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text('• $r'),
                    ),
                  if (atajos.isNotEmpty) const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final (texto, accion) in atajos)
                        BotonJuego(
                          texto: texto,
                          estilo: EstiloBoton.azul,
                          onPressed: accion,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
