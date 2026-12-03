import 'package:escom_tycoon/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:escom_tycoon/datos/repositorio_partida.dart';
import 'package:escom_tycoon/estado/juego_controller.dart';
import 'package:escom_tycoon/modelo/partida.dart';
import 'package:escom_tycoon/widgets/comunes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
  });

  testWidgets('sin partida guardada, Cargar partida está deshabilitado', (
    tester,
  ) async {
    final juego = JuegoController(repositorio: RepositorioEnMemoria());
    await tester.pumpWidget(EscomTycoonApp(controller: juego));
    await tester.pumpAndSettle();

    expect(find.text('CAFETERÍA ESCOM TYCOON'), findsOneWidget);
    final cargar = tester.widget<BotonJuego>(
      find.byKey(const Key('cargar_partida')),
    );
    expect(cargar.onPressed, isNull);
    expect(find.text('Aún no hay una partida guardada'), findsOneWidget);
  });

  testWidgets('Nueva partida crea la partida y abre P2', (tester) async {
    final juego = JuegoController(repositorio: RepositorioEnMemoria());
    await tester.pumpWidget(EscomTycoonApp(controller: juego));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nueva_partida')));
    await tester.pumpAndSettle();

    expect(juego.partida, isNotNull);
    expect(juego.actual.saldo, 2000);
    expect(find.text('P2. Mi puesto'), findsOneWidget);
  });

  testWidgets('Cargar partida pasa por la pantalla de carga', (tester) async {
    final repo = RepositorioEnMemoria(inicial: Partida.nueva()..dia = 4);
    final juego = JuegoController(repositorio: repo);
    await tester.pumpWidget(EscomTycoonApp(controller: juego));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cargar_partida')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Cargando partida…'), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(juego.actual.dia, 4);
    expect(find.text('P2. Mi puesto'), findsOneWidget);
  });
}
