import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../estado/juego_controller.dart';
import '../estado/juego_scope.dart';
import '../logica/reglas.dart';
import '../logica/simulador_dia.dart';
import '../modelo/partida.dart';
import '../modelo/producto.dart';
import '../tema.dart';
import '../widgets/comunes.dart';
import '../widgets/dialogo_error_guardado.dart';
import '../widgets/escenario.dart';
import 'rutas.dart';

/// P5. Día en curso (pantalla de juego).
/// Responsable: Integrante 4.
///
/// El reloj avanza solo, los clientes llegan al puesto y piden con una
/// burbuja. Al llegar a las 15:00 (o al cerrar antes desde la pausa) se
/// aplica el resultado y se abre P6.
class PantallaDiaEnCurso extends StatefulWidget {
  const PantallaDiaEnCurso({super.key});

  /// Cada cuánto avanza el reloj.
  static const tic = Duration(milliseconds: 250);

  /// Minutos de juego por tic: el día dura un minuto, o 12 s adelantando.
  static const minutosNormal = 2;
  static const minutosRapido = 10;

  @override
  State<PantallaDiaEnCurso> createState() => _PantallaDiaEnCursoState();
}

class _PantallaDiaEnCursoState extends State<PantallaDiaEnCurso>
    with WidgetsBindingObserver {
  static const _lugares = 5;
  static const _vidaCliente = 9;

  late final JuegoController _juego;
  SimuladorDia? _dia;
  Timer? _reloj;

  // Datos con los que se abrió el puesto. La partida no cambia hasta cerrar.
  late final int _saldoAlAbrir;
  late final int _numeroDia;
  late final double _reputacion;

  final List<_Cliente> _clientes = [];
  int _siguienteId = 0;
  bool _rapido = false;
  bool _enPausa = false;
  bool _cerrando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dia != null) return;
    // `leer` y no `of`: al cerrar el día la partida cambia y esta pantalla
    // no debe sumar los ingresos dos veces.
    _juego = JuegoScope.leer(context);
    final partida = _juego.actual;
    _saldoAlAbrir = partida.saldo;
    _numeroDia = partida.dia;
    _reputacion = partida.reputacion;
    _dia = _juego.iniciarDia();
    _arrancarReloj();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Con la app en segundo plano el día se detiene.
    if (state == AppLifecycleState.resumed) {
      if (!_enPausa) _arrancarReloj();
    } else {
      _detenerReloj();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _detenerReloj();
    super.dispose();
  }

  void _arrancarReloj() {
    if (_cerrando) return;
    _reloj?.cancel();
    _reloj = Timer.periodic(PantallaDiaEnCurso.tic, (_) => _avanzar());
  }

  void _detenerReloj() {
    _reloj?.cancel();
    _reloj = null;
  }

  void _avanzar() {
    final dia = _dia!;
    final ventas = dia.avanzar(
      _rapido
          ? PantallaDiaEnCurso.minutosRapido
          : PantallaDiaEnCurso.minutosNormal,
    );
    setState(() {
      for (final cliente in _clientes) {
        cliente.edad++;
      }
      _clientes.removeWhere((c) => c.edad > _vidaCliente);
      for (final venta in ventas) {
        final lugar = _lugarLibre();
        if (lugar == null) break;
        _clientes.add(_Cliente(_siguienteId++, lugar, venta));
      }
    });
    if (dia.terminado) _cerrarDia();
  }

  int? _lugarLibre() {
    for (var i = 0; i < _lugares; i++) {
      if (_clientes.every((c) => c.lugar != i)) return i;
    }
    return null;
  }

  Future<void> _cerrarDia() async {
    if (_cerrando) return;
    _cerrando = true;
    _detenerReloj();
    final resultado = await _juego.terminarDia(_dia!);
    if (!mounted) return;
    if (!resultado.guardado) {
      await DialogoErrorGuardado.mostrar(
        context,
        dia: _numeroDia,
        onReintentar: _juego.guardar,
      );
      if (!mounted) return;
    }
    Navigator.pushReplacementNamed(context, Rutas.resumen);
  }

  Future<void> _pausar() async {
    if (_enPausa || _cerrando) return;
    _enPausa = true;
    _detenerReloj();
    final cerrar = await showDialog<bool>(
      context: context,
      builder: (context) => const _DialogoPausa(),
    );
    _enPausa = false;
    if (!mounted) return;
    if (cerrar == true) {
      await _cerrarDia();
    } else {
      _arrancarReloj();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dia = _dia!;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _pausar();
      },
      child: Scaffold(
        body: Column(
          children: [
            BarraEstado(
              partida: Partida(
                saldo: _saldoAlAbrir + dia.ingresos,
                dia: _numeroDia,
                reputacion: _reputacion,
              ),
              minuto: dia.minuto,
              extra: 'Ventas: ${dia.totalVendidos}',
              onMenu: _pausar,
            ),
            Expanded(
              child: FondoEscom(
                child: SafeArea(
                  top: false,
                  child: LayoutBuilder(builder: _escena),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _escena(BuildContext context, BoxConstraints c) {
    final dia = _dia!;
    final anchoPuesto = (c.maxHeight * 0.7).clamp(150.0, 280.0);
    final inicioFila = c.maxWidth - anchoPuesto - 80;
    final separacion = ((inicioFila - 20) / _lugares).clamp(40.0, 90.0);
    return Stack(
      children: [
        Positioned(
          right: 24,
          bottom: 58,
          child: PuestoCafeteria(ancho: anchoPuesto),
        ),
        for (final cliente in _clientes)
          AnimatedPositioned(
            key: ValueKey(cliente.id),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            // Entra por la izquierda, llega a su lugar y al final se va.
            left: cliente.edad == 0 || cliente.edad >= _vidaCliente
                ? -90
                : inicioFila - cliente.lugar * separacion,
            bottom: cliente.lugar.isOdd ? 104.0 : 92.0,
            child: _VistaCliente(cliente: cliente),
          ),
        Positioned(
          left: 16,
          right: 16,
          top: 10,
          child: _BarraDia(progreso: dia.progreso, minuto: dia.minuto),
        ),
        Positioned(left: 16, bottom: 12, child: _Mostrador(dia.inventario)),
        Positioned(
          right: 16,
          bottom: 8,
          child: IconButton.filled(
            key: const Key('adelantar'),
            tooltip: _rapido ? 'Velocidad normal' : 'Adelantar',
            isSelected: _rapido,
            style: IconButton.styleFrom(
              backgroundColor: _rapido ? Colores.dorado : Colores.guinda,
              foregroundColor: _rapido ? Colores.guindaOscuro : Colors.white,
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => setState(() => _rapido = !_rapido),
            icon: const Icon(Icons.fast_forward),
          ),
        ),
      ],
    );
  }
}

class _Cliente {
  _Cliente(this.id, this.lugar, this.venta);

  final int id;
  final int lugar;
  final Venta venta;

  /// Tics desde que llegó.
  int edad = 0;
}

/// Burbuja con el pedido y un monito. Si no alcanzó producto, la burbuja es
/// roja y dice "Sin café".
class _VistaCliente extends StatelessWidget {
  const _VistaCliente({required this.cliente});

  final _Cliente cliente;

  static const _camisas = [
    Color(0xFFE0A92E),
    Color(0xFF3E8E5A),
    Color(0xFF8A4B6E),
    Color(0xFF2C5F8D),
    Color(0xFFC4572E),
  ];

  @override
  Widget build(BuildContext context) {
    final venta = cliente.venta;
    final nombre = venta.producto.nombre.toLowerCase();
    final texto = venta.atendido ? '1 $nombre' : 'Sin $nombre';
    return SizedBox(
      width: 86,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: venta.atendido ? Colors.white : Colores.rojo,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 3),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                texto,
                maxLines: 1,
                style: TextStyle(
                  color: venta.atendido ? Colores.texto : Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          CustomPaint(
            size: const Size(26, 46),
            painter: _MonitoPainter(_camisas[cliente.id % _camisas.length]),
          ),
        ],
      ),
    );
  }
}

class _MonitoPainter extends CustomPainter {
  const _MonitoPainter(this.camisa);

  final Color camisa;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(
      Offset(w / 2, h * 0.16),
      h * 0.16,
      Paint()..color = const Color(0xFFD9A47A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.34, w * 0.76, h * 0.38),
        const Radius.circular(6),
      ),
      Paint()..color = camisa,
    );
    final piernas = Paint()..color = const Color(0xFF3A3F55);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.22, h * 0.72, w * 0.22, h * 0.28),
      piernas,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.56, h * 0.72, w * 0.22, h * 0.28),
      piernas,
    );
  }

  @override
  bool shouldRepaint(covariant _MonitoPainter oldDelegate) =>
      oldDelegate.camisa != camisa;
}

/// Barra del día con las marcas 7:00, receso 11:00 y 15:00.
class _BarraDia extends StatelessWidget {
  const _BarraDia({required this.progreso, required this.minuto});

  final double progreso;
  final int minuto;

  @override
  Widget build(BuildContext context) {
    final enReceso = (minuto - Reglas.horaReceso).abs() <= 30;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: 'Avance del día',
          value: Reglas.hora(minuto),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progreso,
              minHeight: 14,
              backgroundColor: Colors.white,
              color: enReceso ? Colores.dorado : Colores.verde,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _marca(Reglas.hora(Reglas.horaApertura)),
            _marca(
              'receso ${Reglas.hora(Reglas.horaReceso)}',
              resaltada: enReceso,
            ),
            _marca(Reglas.hora(Reglas.horaCierre)),
          ],
        ),
      ],
    );
  }

  Widget _marca(String texto, {bool resaltada = false}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: resaltada ? Colores.dorado : Colores.guindaOscuro,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      texto,
      style: TextStyle(
        color: resaltada ? Colores.guindaOscuro : Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    ),
  );
}

/// Recuadro con lo que queda por vender.
class _Mostrador extends StatelessWidget {
  const _Mostrador(this.inventario);

  final Map<Producto, int> inventario;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colores.guindaOscuro,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colores.dorado, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Mostrador',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          _fila(Producto.torta, Producto.cafe),
          _fila(Producto.burrito, Producto.agua),
        ],
      ),
    );
  }

  Widget _fila(Producto a, Producto b) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [_pieza(a), const SizedBox(width: 12), _pieza(b)],
  );

  Widget _pieza(Producto p) {
    final quedan = inventario[p]!;
    return Text(
      '${p.nombre} $quedan',
      style: TextStyle(
        color: quedan == 0 ? Colores.dorado : Colors.white,
        fontSize: 13,
      ),
    );
  }
}

/// Pausa del día. Regresa `true` si se decide cerrar el puesto antes.
class _DialogoPausa extends StatelessWidget {
  const _DialogoPausa();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          child: PanelJuego(
            titulo: 'Pausa',
            onCerrar: () => Navigator.pop(context, false),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BotonJuego(
                  key: const Key('continuar'),
                  texto: 'Continuar',
                  onPressed: () => Navigator.pop(context, false),
                ),
                const SizedBox(height: 14),
                BotonJuego(
                  key: const Key('cerrar_puesto'),
                  texto: 'Cerrar el puesto',
                  estilo: EstiloBoton.azul,
                  onPressed: () => Navigator.pop(context, true),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Si cierras ahora, el día termina con lo vendido hasta aquí.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
