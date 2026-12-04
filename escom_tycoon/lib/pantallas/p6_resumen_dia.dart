import 'package:material_ui/material_ui.dart';

import '../estado/juego_scope.dart';
import '../logica/reglas.dart';
import '../modelo/producto.dart';
import '../modelo/resumen_dia.dart';
import '../tema.dart';
import '../widgets/comunes.dart';
import '../widgets/escenario.dart';
import 'rutas.dart';

/// P6. Resumen del día.
/// Responsable: Integrante 4.
class PantallaResumenDia extends StatelessWidget {
  const PantallaResumenDia({super.key});

  void _siguienteDia(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, Rutas.puesto, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final resumen = JuegoScope.of(context).ultimoResumen;
    return Scaffold(
      body: FondoEscom(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: PanelJuego(
                  titulo: 'Resumen del día',
                  accion: resumen == null ? null : 'Día ${resumen.dia}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (resumen == null)
                        const Text('Todavía no hay un día terminado.')
                      else ...[
                        _Tabla(resumen),
                        const SizedBox(height: 10),
                        _Balance(resumen),
                        const SizedBox(height: 6),
                        _Clientes(resumen),
                      ],
                      const SizedBox(height: 14),
                      BotonJuego(
                        key: const Key('siguiente_dia'),
                        texto: 'Siguiente día',
                        icono: Icons.play_arrow,
                        onPressed: () => _siguienteDia(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tabla extends StatelessWidget {
  const _Tabla(this.resumen);

  final ResumenDia resumen;

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.2),
        1: FlexColumnWidth(),
        2: FlexColumnWidth(1.6),
        3: FlexColumnWidth(),
      },
      children: [
        TableRow(
          children: [
            for (final t in ['Producto', 'Vendidos', 'Sobrantes', 'Ingreso'])
              _celda(t, color: Colores.textoSuave, negrita: true),
          ],
        ),
        for (final p in Producto.values) _fila(p),
      ],
    );
  }

  TableRow _fila(Producto p) {
    final sobran = resumen.sobrantes[p] ?? 0;
    final (texto, color) = sobran == 0
        ? ('0', Colores.texto)
        : p.perecedero
        ? ('$sobran (se pierden)', Colores.rojo)
        : ('$sobran (se guardan)', Colores.verde);
    return TableRow(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colores.deshabilitado)),
      ),
      children: [
        _celda(p.nombre, negrita: true),
        _celda('${resumen.vendidos[p] ?? 0}'),
        _celda(texto, color: color, negrita: sobran > 0),
        _celda(Reglas.dinero(resumen.ingresosPorProducto[p] ?? 0)),
      ],
    );
  }

  Widget _celda(String texto, {Color? color, bool negrita = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
    child: Text(
      texto,
      style: TextStyle(
        color: color ?? Colores.texto,
        fontWeight: negrita ? FontWeight.w700 : FontWeight.w400,
      ),
    ),
  );
}

/// "Ingresos $1,800 − Insumos $965 = Ganancia $835".
class _Balance extends StatelessWidget {
  const _Balance(this.resumen);

  final ResumenDia resumen;

  @override
  Widget build(BuildContext context) {
    final ganancia = resumen.ganancia;
    final hayPerdida = ganancia < 0;
    return Text.rich(
      key: const Key('balance'),
      TextSpan(
        text:
            'Ingresos ${Reglas.dinero(resumen.ingresos)} − '
            'Insumos ${Reglas.dinero(resumen.gastoInsumos)} = ',
        children: [
          TextSpan(
            text:
                '${hayPerdida ? 'Pérdida' : 'Ganancia'} '
                '${Reglas.dinero(ganancia.abs())}',
            style: TextStyle(
              color: hayPerdida ? Colores.rojo : Colores.verde,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Clientes que se quedaron sin comprar y cambio de reputación.
class _Clientes extends StatelessWidget {
  const _Clientes(this.resumen);

  final ResumenDia resumen;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Clientes sin atender: ${resumen.clientesSinAtender}'),
        const Text('· Reputación'),
        _estrellas(resumen.reputacionAntes),
        const Icon(Icons.arrow_forward, size: 16),
        _estrellas(resumen.reputacionDespues),
      ],
    );
  }

  Widget _estrellas(double valor) => Semantics(
    label: '$valor estrellas',
    child: Estrellas(reputacion: valor),
  );
}
