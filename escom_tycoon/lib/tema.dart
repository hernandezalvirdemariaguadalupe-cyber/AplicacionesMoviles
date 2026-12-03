import 'package:material_ui/material_ui.dart';

/// Paleta de las maquetas (guinda IPN, azul, crema).
abstract final class Colores {
  static const guinda = Color(0xFF7A1F3D);
  static const guindaOscuro = Color(0xFF581530);
  static const azul = Color(0xFF2C5F8D);
  static const azulOscuro = Color(0xFF1F4568);
  static const crema = Color(0xFFF3E9D8);
  static const papel = Color(0xFFFFF9EE);
  static const texto = Color(0xFF2B2B2B);
  static const textoSuave = Color(0xFF6B6B6B);
  static const verde = Color(0xFF2E8B3E);
  static const rojo = Color(0xFFD32F2F);
  static const dorado = Color(0xFFF2B33D);
  static const deshabilitado = Color(0xFFD6D0C6);

  // Escenario
  static const cielo = Color(0xFFBFD9EE);
  static const edificio = Color(0xFFC9B9A6);
  static const ventana = Color(0xFF6E9FCC);
  static const piso = Color(0xFFE2D5C3);
  static const madera = Color(0xFFC28A5A);
}

ThemeData temaJuego() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colores.guinda,
      primary: Colores.guinda,
      secondary: Colores.azul,
      surface: Colores.papel,
    ),
    scaffoldBackgroundColor: Colores.crema,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Colores.texto,
      displayColor: Colores.texto,
    ),
  );
}
