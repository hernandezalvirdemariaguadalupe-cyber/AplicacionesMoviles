import 'dart:math';

import 'package:escom_tycoon/datos/repositorio_partida.dart';
import 'package:escom_tycoon/estado/juego_controller.dart';
import 'package:escom_tycoon/logica/reglas.dart';
import 'package:escom_tycoon/logica/simulador_dia.dart';
import 'package:escom_tycoon/modelo/partida.dart';
import 'package:escom_tycoon/modelo/producto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Reglas', () {
    test('formato de dinero y hora', () {
      expect(Reglas.dinero(2000), r'$2,000');
      expect(Reglas.dinero(965), r'$965');
      expect(Reglas.dinero(-460), r'-$460');
      expect(Reglas.dinero(1234567), r'$1,234,567');
      expect(Reglas.hora(420), '7:00');
      expect(Reglas.hora(680), '11:20');
    });

    test('compra de la maqueta P3: total 965, quedan 1,035', () {
      final r = Reglas.validarCompra({
        Producto.torta: 20,
        Producto.cafe: 30,
        Producto.burrito: 15,
        Producto.agua: 20,
      }, 2000);
      expect(r, isA<CompraValida>());
      expect((r as CompraValida).total, 965);
      expect(r.saldoDespues, 1035);
    });

    test('estado DATO INVÁLIDO: faltan 460', () {
      final r = Reglas.validarCompra({
        Producto.torta: 60,
        Producto.cafe: 80,
        Producto.burrito: 40,
        Producto.agua: 20,
      }, 2000);
      expect(r, isA<CompraSinSaldo>());
      expect((r as CompraSinSaldo).faltante, 460);
    });

    test('carrito vacío o cantidades negativas', () {
      expect(Reglas.validarCompra({}, 2000), isA<CompraVacia>());
      expect(
        Reglas.validarCompra({Producto.torta: -1}, 2000),
        isA<CompraCantidadInvalida>(),
      );
    });

    test('precio permitido entre costo y 3 veces el costo', () {
      expect(Reglas.precioValido(Producto.torta, 18), isTrue);
      expect(Reglas.precioValido(Producto.torta, 54), isTrue);
      expect(Reglas.precioValido(Producto.torta, 17), isFalse);
      expect(Reglas.precioValido(Producto.torta, 55), isFalse);
      expect(Reglas.atractivoPrecio(Producto.torta, 36), closeTo(0.5, 1e-9));
    });

    test('reputación sube si se atiende a casi todos y baja si no', () {
      expect(
        Reglas.nuevaReputacion(actual: 2, vendidos: 95, sinAtender: 5),
        2.25,
      );
      expect(
        Reglas.nuevaReputacion(actual: 2, vendidos: 50, sinAtender: 50),
        1.75,
      );
      expect(Reglas.nuevaReputacion(actual: 3, vendidos: 10, sinAtender: 0), 3);
    });
  });

  group('Partida', () {
    test('JSON ida y vuelta', () {
      final p = Partida.nueva()
        ..saldo = 1035
        ..inventario[Producto.agua] = 6;
      final copia = Partida.fromJson(p.toJson());
      expect(copia.saldo, 1035);
      expect(copia.dia, 1);
      expect(copia.inventario[Producto.agua], 6);
      expect(copia.precios[Producto.torta], 35);
    });
  });

  group('SimuladorDia', () {
    test('vende solo lo que hay y termina a las 15:00', () {
      final dia = SimuladorDia(
        inventario: {Producto.torta: 5},
        precios: {for (final p in Producto.values) p: p.precioInicial},
        reputacion: 2,
        random: Random(1),
      );
      dia.avanzar(10000);
      expect(dia.terminado, isTrue);
      expect(dia.minuto, Reglas.horaCierre);
      expect(dia.vendidos[Producto.torta], lessThanOrEqualTo(5));
      expect(dia.vendidos[Producto.cafe], 0);
      expect(dia.totalSinAtender, greaterThan(0));
      expect(dia.inventario[Producto.torta], 5 - dia.vendidos[Producto.torta]!);
    });

    test('más caro = menos clientes', () {
      SimuladorDia crear(int precioCafe) => SimuladorDia(
        inventario: {Producto.cafe: 1000},
        precios: {
          for (final p in Producto.values) p: p.precioInicial,
          Producto.cafe: precioCafe,
        },
        reputacion: 2,
        random: Random(7),
      )..avanzar(10000);
      expect(
        crear(10).vendidos[Producto.cafe]!,
        greaterThan(crear(22).vendidos[Producto.cafe]!),
      );
    });
  });

  group('JuegoController', () {
    test('comprar, terminar día y guardar', () async {
      final repo = RepositorioEnMemoria();
      final juego = JuegoController(repositorio: repo)..nuevaPartida();

      final compra = juego.comprar({Producto.torta: 10, Producto.agua: 10});
      expect(compra, isA<CompraValida>());
      expect(juego.actual.saldo, 2000 - 180 - 70);

      final dia = juego.iniciarDia()..avanzar(10000);
      final r = await juego.terminarDia(dia);

      expect(r.guardado, isTrue);
      expect(r.resumen.gastoInsumos, 250);
      expect(juego.actual.dia, 2);
      expect(juego.actual.inventario[Producto.torta], 0); // perecedero
      expect(
        juego.actual.inventario[Producto.agua],
        r.resumen.sobrantes[Producto.agua],
      );
      expect(juego.actual.saldo, 2000 - 250 + r.resumen.ingresos);
      expect(await repo.existe(), isTrue);
    });

    test('estado ERROR: guardar regresa false si falla', () async {
      final juego = JuegoController(
        repositorio: RepositorioEnMemoria(fallarAlGuardar: true),
      )..nuevaPartida();
      expect(await juego.guardar(), isFalse);
    });

    test('precios fuera de rango no se guardan', () {
      final juego = JuegoController(repositorio: RepositorioEnMemoria())
        ..nuevaPartida();
      expect(juego.fijarPrecios({Producto.cafe: 100}), [Producto.cafe]);
      expect(juego.actual.precios[Producto.cafe], 20);
      expect(juego.fijarPrecios({Producto.cafe: 24}), isEmpty);
      expect(juego.actual.precios[Producto.cafe], 24);
    });
  });
}
