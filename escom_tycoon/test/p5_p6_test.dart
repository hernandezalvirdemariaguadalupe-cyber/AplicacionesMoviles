import 'package:escom_tycoon/app.dart';
import 'package:escom_tycoon/datos/repositorio_partida.dart';
import 'package:escom_tycoon/estado/juego_controller.dart';
import 'package:escom_tycoon/modelo/producto.dart';
import 'package:escom_tycoon/pantallas/p5_dia_en_curso.dart';
import 'package:escom_tycoon/pantallas/rutas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  void pantalla(Size tamano) {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first
      ..physicalSize = tamano
      ..devicePixelRatio = 1;
  }

  setUp(() => pantalla(const Size(1280, 800)));

  Future<void> abrirPuesto(WidgetTester tester, JuegoController juego) async {
    await tester.pumpWidget(EscomTycoonApp(controller: juego));
    await tester.pumpAndSettle();
    juego.nuevaPartida();
    juego.comprar({Producto.cafe: 20, Producto.agua: 20});
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(Rutas.dia);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> cerrarDesdePausa(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cerrar_puesto')));
    await tester.pumpAndSettle();
  }

  testWidgets('el reloj avanza y se detiene en pausa', (tester) async {
    final juego = JuegoController(repositorio: RepositorioEnMemoria());
    await abrirPuesto(tester, juego);
    expect(find.text('7:00'), findsWidgets);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('7:00'), findsOneWidget); // solo la marca de la barra

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    final antes = tester
        .widgetList<Text>(find.textContaining('Ventas:'))
        .first
        .data;
    await tester.pump(const Duration(seconds: 30));
    expect(find.text(antes!), findsOneWidget);
    expect(juego.actual.dia, 1);

    // Con el reloj corriendo no se usa pumpAndSettle: acabaría el día.
    await tester.tap(find.byKey(const Key('continuar')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pausa'), findsNothing);
    await cerrarDesdePausa(tester);
  });

  testWidgets('al llegar a las 15:00 se abre el resumen', (tester) async {
    final juego = JuegoController(repositorio: RepositorioEnMemoria());
    await abrirPuesto(tester, juego);

    await tester.tap(find.byKey(const Key('adelantar')));
    for (var i = 0; i < 60; i++) {
      await tester.pump(PantallaDiaEnCurso.tic);
    }
    await tester.pumpAndSettle();

    expect(find.text('Resumen del día'), findsOneWidget);
    expect(find.text('Día 1'), findsOneWidget);
    expect(juego.actual.dia, 2);
    expect(find.byKey(const Key('balance')), findsOneWidget);

    await tester.tap(find.byKey(const Key('siguiente_dia')));
    await tester.pumpAndSettle();
    expect(find.text('Resumen del día'), findsNothing);
  });

  testWidgets('si no se puede guardar, avisa antes del resumen', (
    tester,
  ) async {
    final repo = RepositorioEnMemoria(fallarAlGuardar: true);
    final juego = JuegoController(repositorio: repo);
    await abrirPuesto(tester, juego);
    await cerrarDesdePausa(tester);

    expect(find.text('No se pudo guardar la partida'), findsOneWidget);
    repo.fallarAlGuardar = false;
    await tester.tap(find.text('REINTENTAR'));
    await tester.pumpAndSettle();
    expect(find.text('Resumen del día'), findsOneWidget);
    expect(await repo.existe(), isTrue);
  });

  testWidgets('P5 y P6 caben en un celular chico', (tester) async {
    pantalla(const Size(800, 360));
    final juego = JuegoController(repositorio: RepositorioEnMemoria());
    await abrirPuesto(tester, juego);
    await tester.pump(const Duration(seconds: 10));
    expect(tester.takeException(), isNull);
    await cerrarDesdePausa(tester);
    expect(tester.takeException(), isNull);
  });
}
