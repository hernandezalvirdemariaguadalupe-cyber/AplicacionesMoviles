import 'package:material_ui/material_ui.dart';

import '../datos/repositorio_partida.dart';
import '../logica/reglas.dart';
import '../logica/simulador_dia.dart';
import '../modelo/partida.dart';
import '../modelo/producto.dart';
import '../modelo/resumen_dia.dart';

/// Único punto para leer y cambiar la partida. Las pantallas lo obtienen con
/// `JuegoScope.of(context)` y se redibujan solas cuando llama a
/// `notifyListeners()`.
class JuegoController extends ChangeNotifier {
  JuegoController({RepositorioPartida? repositorio})
    : _repo = repositorio ?? RepositorioPreferencias();

  final RepositorioPartida _repo;

  Partida? _partida;

  /// La partida en curso. Es `null` antes de "Nueva partida"/"Cargar partida".
  Partida? get partida => _partida;

  /// Partida en curso; lanza error si no hay (úsalo dentro de P2–P6).
  Partida get actual =>
      _partida ?? (throw StateError('No hay una partida en curso'));

  /// Último resumen generado por [terminarDia] (lo lee P6).
  ResumenDia? ultimoResumen;

  // ---------------------------------------------------------------- P1

  Future<bool> hayPartidaGuardada() async {
    try {
      return await _repo.existe();
    } catch (_) {
      return false;
    }
  }

  void nuevaPartida() {
    _partida = Partida.nueva();
    ultimoResumen = null;
    notifyListeners();
  }

  /// Regresa `false` si no hay partida guardada. Lanza si el archivo está
  /// dañado (la pantalla de carga muestra el error).
  Future<bool> cargarPartida() async {
    final cargada = await _repo.cargar();
    if (cargada == null) return false;
    _partida = cargada;
    ultimoResumen = null;
    notifyListeners();
    return true;
  }

  /// Regresa `false` si falló (estado ERROR: mostrar `DialogoErrorGuardado`).
  Future<bool> guardar() async {
    try {
      await _repo.guardar(actual);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------- P3

  /// Valida y, si se puede, cobra el carrito y lo suma al inventario.
  ResultadoCompra comprar(Map<Producto, int> carrito) {
    final p = actual;
    final resultado = Reglas.validarCompra(carrito, p.saldo);
    if (resultado is CompraValida) {
      p.saldo = resultado.saldoDespues;
      p.gastoDelDia += resultado.total;
      for (final e in carrito.entries) {
        p.inventario[e.key] = p.inventario[e.key]! + e.value;
      }
      notifyListeners();
    }
    return resultado;
  }

  // ---------------------------------------------------------------- P4

  /// Guarda los precios. Regresa los productos con precio fuera de rango
  /// (lista vacía = todo bien) y en ese caso no cambia nada.
  List<Producto> fijarPrecios(Map<Producto, int> precios) {
    final invalidos = [
      for (final e in precios.entries)
        if (!Reglas.precioValido(e.key, e.value)) e.key,
    ];
    if (invalidos.isEmpty) {
      actual.precios.addAll(precios);
      notifyListeners();
    }
    return invalidos;
  }

  // ---------------------------------------------------------------- P5

  /// "Abrir puesto": crea el simulador con el inventario y precios actuales.
  SimuladorDia iniciarDia() {
    final p = actual;
    return SimuladorDia(
      inventario: p.inventario,
      precios: p.precios,
      reputacion: p.reputacion,
    );
  }

  /// Aplica el resultado del día: suma ingresos, tira perecederos, ajusta
  /// reputación, pasa al día siguiente y guarda. Regresa el resumen para P6
  /// (también queda en [ultimoResumen]).
  Future<({ResumenDia resumen, bool guardado})> terminarDia(
    SimuladorDia dia,
  ) async {
    final p = actual;
    final sobrantes = dia.inventario;
    final resumen = ResumenDia(
      dia: p.dia,
      vendidos: Map.of(dia.vendidos),
      sobrantes: sobrantes,
      ingresosPorProducto: Map.of(dia.ingresosPorProducto),
      gastoInsumos: p.gastoDelDia,
      clientesSinAtender: dia.totalSinAtender,
      reputacionAntes: p.reputacion,
      reputacionDespues: Reglas.nuevaReputacion(
        actual: p.reputacion,
        vendidos: dia.totalVendidos,
        sinAtender: dia.totalSinAtender,
      ),
    );

    p.saldo += resumen.ingresos;
    for (final prod in Producto.values) {
      p.inventario[prod] = prod.perecedero ? 0 : sobrantes[prod]!;
    }
    p.reputacion = resumen.reputacionDespues;
    p.dia++;
    p.gastoDelDia = 0;
    ultimoResumen = resumen;
    notifyListeners();

    return (resumen: resumen, guardado: await guardar());
  }
}
