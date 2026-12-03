import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../modelo/partida.dart';

/// Dónde se guarda la partida. Hay una versión real (teléfono) y una en
/// memoria para pruebas.
abstract interface class RepositorioPartida {
  Future<bool> existe();

  /// Regresa `null` si no hay partida guardada.
  Future<Partida?> cargar();

  /// Lanza una excepción si no se pudo guardar.
  Future<void> guardar(Partida partida);
}

class RepositorioPreferencias implements RepositorioPartida {
  static const _clave = 'partida_v1';

  @override
  Future<bool> existe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_clave);
  }

  @override
  Future<Partida?> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_clave);
    if (texto == null) return null;
    return Partida.fromJson(jsonDecode(texto) as Map<String, dynamic>);
  }

  @override
  Future<void> guardar(Partida partida) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(_clave, jsonEncode(partida.toJson()));
    if (!ok) throw StateError('No se pudo escribir la partida');
  }
}

/// Para pruebas: guarda en memoria y puede simular fallos
/// (estado ERROR de la pantalla de pausa).
class RepositorioEnMemoria implements RepositorioPartida {
  RepositorioEnMemoria({Partida? inicial, this.fallarAlGuardar = false})
    : _json = inicial == null ? null : jsonEncode(inicial.toJson());

  String? _json;
  bool fallarAlGuardar;

  @override
  Future<bool> existe() async => _json != null;

  @override
  Future<Partida?> cargar() async => _json == null
      ? null
      : Partida.fromJson(jsonDecode(_json!) as Map<String, dynamic>);

  @override
  Future<void> guardar(Partida partida) async {
    if (fallarAlGuardar) throw StateError('Fallo simulado');
    _json = jsonEncode(partida.toJson());
  }
}
