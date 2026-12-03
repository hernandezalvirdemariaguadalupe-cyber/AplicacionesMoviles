import 'package:material_ui/material_ui.dart';

import 'juego_controller.dart';

/// Hace disponible el [JuegoController] a todas las pantallas.
///
/// ```dart
/// final juego = JuegoScope.of(context);      // se redibuja al cambiar
/// final partida = juego.actual;
/// ```
class JuegoScope extends InheritedNotifier<JuegoController> {
  const JuegoScope({
    super.key,
    required JuegoController controller,
    required super.child,
  }) : super(notifier: controller);

  static JuegoController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<JuegoScope>();
    assert(scope != null, 'No hay JuegoScope arriba en el árbol');
    return scope!.notifier!;
  }

  /// Igual que [of] pero sin redibujar (para usar dentro de `onPressed`).
  static JuegoController leer(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<JuegoScope>();
    assert(scope != null, 'No hay JuegoScope arriba en el árbol');
    return scope!.notifier!;
  }
}
