import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../engine/calculadora_presupuesto.dart';

final dbProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final modoClienteProvider = StateProvider<bool>((ref) => false);

final proyectosProvider = StreamProvider<List<Proyecto>>((ref) {
  return ref.watch(dbProvider).watchProyectos();
});

final proyectoDetalleProvider =
StreamProvider.family<Proyecto, int>((ref, proyectoId) {
  return ref.watch(dbProvider).watchProyecto(proyectoId);
});

final partidasProyectoProvider =
StreamProvider.family<List<ProyectoPartida>, int>((ref, proyectoId) {
  return ref.watch(dbProvider).watchPartidasDeProyecto(proyectoId);
});

final medicionesProyectoProvider =
StreamProvider.family<List<Medicion>, int>((ref, proyectoId) {
  return ref.watch(dbProvider).watchMedicionesDeProyecto(proyectoId);
});

final apuProyectoProvider =
StreamProvider.family<List<ProyectoApuItem>, int>((ref, proyectoId) {
  return ref.watch(dbProvider).watchApuDeProyecto(proyectoId);
});

final medicionesPartidaProvider =
StreamProvider.family<List<Medicion>, int>((ref, proyectoPartidaId) {
  return ref.watch(dbProvider).watchMedicionesDePartida(proyectoPartidaId);
});

final apuPartidaProvider =
StreamProvider.family<List<ProyectoApuItem>, int>((ref, proyectoPartidaId) {
  return ref.watch(dbProvider).watchApuDePartida(proyectoPartidaId);
});

final insumosMaestroProvider = StreamProvider<List<Insumo>>((ref) {
  return ref.watch(dbProvider).watchInsumos();
});

class PartidaCalculada {
  final ProyectoPartida partida;
  final double cantidad;
  final int cantidadMediciones;
  final DesglosePU desglose;
  final int subtotalCostoDirecto;

  const PartidaCalculada({
    required this.partida,
    required this.cantidad,
    required this.cantidadMediciones,
    required this.desglose,
    required this.subtotalCostoDirecto,
  });

  int get puCostoDirecto => desglose.total;

  int puVentaNeto(double factorVenta) => (puCostoDirecto * factorVenta).round();

  int subtotalVentaNeto(double factorVenta) =>
      (subtotalCostoDirecto * factorVenta).round();
}

List<PartidaCalculada> calcularPartidasProyecto({
  required Proyecto proyecto,
  required List<ProyectoPartida> partidas,
  required List<Medicion> todasMediciones,
  required List<ProyectoApuItem> todosApu,
}) {
  return partidas.map((p) {
    final meds =
    todasMediciones.where((m) => m.proyectoPartidaId == p.id).toList();
    final apus = todosApu.where((a) => a.proyectoPartidaId == p.id).toList();

    final cant = CalculadoraPresupuesto.calcularCantidadPartida(meds);
    final desglose = CalculadoraPresupuesto.calcularDesglosePU(
      proyecto: proyecto,
      partida: p,
      apuItems: apus,
    );

    return PartidaCalculada(
      partida: p,
      cantidad: cant,
      cantidadMediciones: meds.length,
      desglose: desglose,
      subtotalCostoDirecto: (cant * desglose.total).round(),
    );
  }).toList();
}