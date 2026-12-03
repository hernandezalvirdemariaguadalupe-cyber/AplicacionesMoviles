import 'package:material_ui/material_ui.dart';

import '../logica/reglas.dart';
import '../modelo/partida.dart';
import '../tema.dart';

/// Barra guinda superior: "Saldo $2,000  Día 1  7:00  Reputación ★★☆  ☰".
///
/// Si [partida] es `null` muestra guiones (estado CARGA).
/// [extra] sustituye a la reputación (P5 muestra "Ventas: 48").
class BarraEstado extends StatelessWidget {
  const BarraEstado({
    super.key,
    required this.partida,
    this.minuto = Reglas.horaApertura,
    this.extra,
    this.onMenu,
  });

  final Partida? partida;
  final int minuto;
  final String? extra;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final p = partida;
    const estilo = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      fontSize: 16,
    );
    return Container(
      color: p == null ? Colores.guindaOscuro : Colores.guinda,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Text(
              p == null ? 'Saldo —' : 'Saldo ${Reglas.dinero(p.saldo)}',
              style: estilo,
            ),
            const SizedBox(width: 20),
            Text(p == null ? 'Día —' : 'Día ${p.dia}', style: estilo),
            if (p != null) ...[
              const SizedBox(width: 20),
              Text(Reglas.hora(minuto), style: estilo),
            ],
            const SizedBox(width: 20),
            if (extra != null)
              Text(extra!, style: estilo)
            else ...[
              const Text('Reputación ', style: estilo),
              if (p == null)
                const Text('—', style: estilo)
              else
                Estrellas(reputacion: p.reputacion),
            ],
            const Spacer(),
            if (onMenu != null)
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: onMenu,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.menu, color: Colores.guinda),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Reputación como estrellas (llenas, medias y vacías).
class Estrellas extends StatelessWidget {
  const Estrellas({super.key, required this.reputacion, this.tamano = 18});

  final double reputacion;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final total = Reglas.reputacionMaxima.round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Icon(
            reputacion >= i + 1
                ? Icons.star
                : reputacion >= i + 0.5
                ? Icons.star_half
                : Icons.star_border,
            color: Colores.dorado,
            size: tamano,
          ),
      ],
    );
  }
}

enum EstiloBoton { guinda, azul }

/// Botón grande de las maquetas. Con `onPressed: null` se ve deshabilitado
/// (gris), como "ABRIR PUESTO" con el inventario vacío.
class BotonJuego extends StatelessWidget {
  const BotonJuego({
    super.key,
    required this.texto,
    required this.onPressed,
    this.estilo = EstiloBoton.guinda,
    this.icono,
    this.resaltado = false,
  });

  final String texto;
  final VoidCallback? onPressed;
  final EstiloBoton estilo;
  final IconData? icono;

  /// Borde dorado para guiar al jugador (estado LISTA VACÍA).
  final bool resaltado;

  @override
  Widget build(BuildContext context) {
    final activo = onPressed != null;
    final (fondo, sombra) = switch (estilo) {
      EstiloBoton.guinda => (Colores.guinda, Colores.guindaOscuro),
      EstiloBoton.azul => (Colores.azul, Colores.azulOscuro),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: resaltado ? Border.all(color: Colores.dorado, width: 3) : null,
        boxShadow: activo
            ? [BoxShadow(color: sombra, offset: const Offset(0, 4))]
            : null,
      ),
      child: Material(
        color: activo ? fondo : Colores.deshabilitado,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    texto.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: activo ? Colors.white : Colores.textoSuave,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                if (icono != null) ...[
                  const SizedBox(width: 6),
                  Icon(
                    icono,
                    color: activo ? Colors.white : Colores.textoSuave,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta crema con borde guinda (Inventario, P3, P4, P6, Pausa).
class PanelJuego extends StatelessWidget {
  const PanelJuego({
    super.key,
    required this.titulo,
    required this.child,
    this.onCerrar,
    this.accion,
    this.etiqueta,
  });

  final String titulo;
  final Widget child;
  final VoidCallback? onCerrar;

  /// Texto a la derecha del título (P6: "Día 1").
  final String? accion;

  /// Etiqueta roja de estado (p. ej. "DATO INVÁLIDO").
  final String? etiqueta;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colores.papel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colores.guinda, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: Colores.guinda,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              if (accion != null)
                Text(
                  accion!,
                  style: const TextStyle(
                    color: Colores.guinda,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              if (etiqueta != null) EtiquetaEstado(texto: etiqueta!),
              if (onCerrar != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onCerrar,
                  icon: const Icon(Icons.close),
                  tooltip: 'Cerrar',
                ),
            ],
          ),
          const Divider(color: Colores.deshabilitado),
          child,
        ],
      ),
    );
  }
}

/// Etiqueta roja: CARGA, VACÍO, ERROR, DATO INVÁLIDO.
class EtiquetaEstado extends StatelessWidget {
  const EtiquetaEstado({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colores.rojo,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        texto.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// Botones redondos − / + de P3 y P4.
class SelectorCantidad extends StatelessWidget {
  const SelectorCantidad({
    super.key,
    required this.valor,
    required this.onCambio,
    this.minimo = 0,
    this.maximo = 999,
    this.paso = 1,
    this.prefijo = '',
  });

  final int valor;
  final ValueChanged<int> onCambio;
  final int minimo;
  final int maximo;
  final int paso;

  /// `'$'` en P4 para mostrar "$35".
  final String prefijo;

  @override
  Widget build(BuildContext context) {
    Widget boton(IconData icono, Color color, int? nuevo, String etiqueta) =>
        SizedBox(
          width: 30,
          height: 30,
          child: IconButton.filled(
            tooltip: etiqueta,
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              backgroundColor: color,
              disabledBackgroundColor: Colores.deshabilitado,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onPressed: nuevo == null ? null : () => onCambio(nuevo),
            icon: Icon(icono, size: 18, color: Colors.white),
          ),
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        boton(
          Icons.remove,
          Colores.azul,
          valor - paso >= minimo ? valor - paso : null,
          'Menos',
        ),
        SizedBox(
          width: 52,
          child: Text(
            '$prefijo$valor',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        boton(
          Icons.add,
          Colores.guinda,
          valor + paso <= maximo ? valor + paso : null,
          'Más',
        ),
      ],
    );
  }
}
