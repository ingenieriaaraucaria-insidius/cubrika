import '../database/app_database.dart';

class DesglosePU {
  final int materiales;
  final int manoObraConCargas;
  final int equipos;
  final int subcontratos;
  final int? manual;

  const DesglosePU({
    required this.materiales,
    required this.manoObraConCargas,
    required this.equipos,
    required this.subcontratos,
    this.manual,
  });

  int get total =>
      manual ?? (materiales + manoObraConCargas + equipos + subcontratos);
}

class ResumenPresupuesto {
  final int costoDirecto;
  final int gastosGenerales;
  final int utilidad;
  final int subtotalNeto;
  final int iva;
  final int totalBruto;

  const ResumenPresupuesto({
    required this.costoDirecto,
    required this.gastosGenerales,
    required this.utilidad,
    required this.subtotalNeto,
    required this.iva,
    required this.totalBruto,
  });

  double get factorVentaNeto =>
      costoDirecto > 0 ? subtotalNeto / costoDirecto : 1.0;
}

class InsumoConsolidado {
  final String nombre;
  final String tipo;
  final String unidad;
  final int precioUnitarioNeto;
  final double cantidadTotal;
  final int costoTotalNeto;

  const InsumoConsolidado({
    required this.nombre,
    required this.tipo,
    required this.unidad,
    required this.precioUnitarioNeto,
    required this.cantidadTotal,
    required this.costoTotalNeto,
  });
}

class CalculadoraPresupuesto {
  static bool insumoActivoEnProyecto(Proyecto proyecto, String tipo) {
    switch (tipo) {
      case 'MATERIAL':
        return proyecto.incluirMateriales;
      case 'MANO_OBRA':
        return proyecto.incluirManoObra;
      case 'EQUIPO':
        return proyecto.incluirEquipos;
      case 'SUBCONTRATO':
        return proyecto.incluirSubcontratos;
      default:
        return true;
    }
  }

  static String textoAlcance(Proyecto p) {
    final activos = <String>[];
    if (p.incluirMateriales) activos.add('Materiales');
    if (p.incluirManoObra) activos.add('Mano de Obra');
    if (p.incluirEquipos) activos.add('Equipos');
    if (p.incluirSubcontratos) activos.add('Subcontratos');
    if (activos.isEmpty) return 'Sin componentes activos';
    return activos.join(' + ');
  }

  /// Calcula el parcial de una línea de medición (criterio NCh 353)
  static double calcularParcialMedicion(Medicion m) {
    double factor = m.veces;
    if (m.largo != null && m.largo! > 0) factor *= m.largo!;
    if (m.ancho != null && m.ancho! > 0) factor *= m.ancho!;
    if (m.alto != null && m.alto! > 0) factor *= m.alto!;
    return m.esDescuento ? -factor : factor;
  }

  static double calcularCantidadPartida(List<Medicion> mediciones) {
    double total = 0.0;
    for (final m in mediciones) {
      total += calcularParcialMedicion(m);
    }
    return total < 0 ? 0.0 : total;
  }

  /// Calcula el desglose y P.U. Costo Directo respetando el alcance activo de la obra
  static DesglosePU calcularDesglosePU({
    required Proyecto proyecto,
    required ProyectoPartida partida,
    required List<ProyectoApuItem> apuItems,
  }) {
    if (partida.precioUnitarioManual != null) {
      return DesglosePU(
        materiales: 0,
        manoObraConCargas: 0,
        equipos: 0,
        subcontratos: 0,
        manual: partida.precioUnitarioManual,
      );
    }

    double costoMateriales = 0;
    double costoManoObraBase = 0;
    double costoEquipos = 0;
    double costoSubcontratos = 0;

    for (final item in apuItems) {
      if (!insumoActivoEnProyecto(proyecto, item.tipo)) continue;

      final cantConPerdida = item.rendimiento * (1 + item.perdidaPorcentaje);
      final subtotal = cantConPerdida * item.precioNetoCongelado;

      switch (item.tipo) {
        case 'MATERIAL':
          costoMateriales += subtotal;
          break;
        case 'MANO_OBRA':
          costoManoObraBase += subtotal;
          break;
        case 'EQUIPO':
          costoEquipos += subtotal;
          break;
        case 'SUBCONTRATO':
          costoSubcontratos += subtotal;
          break;
      }
    }

    final moConCargas = costoManoObraBase *
        (1 +
            proyecto.leyesSocialesPorcentaje +
            proyecto.desgasteHerramientasPorcentaje);

    return DesglosePU(
      materiales: costoMateriales.round(),
      manoObraConCargas: moConCargas.round(),
      equipos: costoEquipos.round(),
      subcontratos: costoSubcontratos.round(),
    );
  }

  static ResumenPresupuesto calcularPiePresupuesto({
    required int costoDirecto,
    required Proyecto proyecto,
  }) {
    final gg = (costoDirecto * proyecto.gastosGeneralesPorcentaje).round();
    final util = (costoDirecto * proyecto.utilidadPorcentaje).round();
    final neto = costoDirecto + gg + util;
    final iva = (neto * proyecto.ivaPorcentaje).round();
    final totalBruto = neto + iva;

    return ResumenPresupuesto(
      costoDirecto: costoDirecto,
      gastosGenerales: gg,
      utilidad: util,
      subtotalNeto: neto,
      iva: iva,
      totalBruto: totalBruto,
    );
  }

  /// Explosión de insumos filtrada por los componentes activos de la obra
  static List<InsumoConsolidado> calcularExplosionInsumos({
    required Proyecto proyecto,
    required List<ProyectoPartida> partidas,
    required List<Medicion> todasMediciones,
    required List<ProyectoApuItem> todosApu,
  }) {
    final Map<String, _AcumuladorInsumo> acumulado = {};

    for (final partida in partidas) {
      final medPartida = todasMediciones
          .where((m) => m.proyectoPartidaId == partida.id)
          .toList();
      final cantPartida = calcularCantidadPartida(medPartida);
      if (cantPartida <= 0) continue;

      final apuPartida =
      todosApu.where((a) => a.proyectoPartidaId == partida.id);

      for (final item in apuPartida) {
        if (!insumoActivoEnProyecto(proyecto, item.tipo)) continue;

        final key =
            '${item.tipo}|${item.nombreInsumo}|${item.unidad}|${item.precioNetoCongelado}';
        final cantInsumo =
            cantPartida * item.rendimiento * (1 + item.perdidaPorcentaje);

        final actual = acumulado[key];
        if (actual == null) {
          acumulado[key] = _AcumuladorInsumo(
            nombre: item.nombreInsumo,
            tipo: item.tipo,
            unidad: item.unidad,
            precioUnitarioNeto: item.precioNetoCongelado,
            cantidad: cantInsumo,
          );
        } else {
          actual.cantidad += cantInsumo;
        }
      }
    }

    final resultado = acumulado.values
        .map(
          (a) => InsumoConsolidado(
        nombre: a.nombre,
        tipo: a.tipo,
        unidad: a.unidad,
        precioUnitarioNeto: a.precioUnitarioNeto,
        cantidadTotal: a.cantidad,
        costoTotalNeto: (a.cantidad * a.precioUnitarioNeto).round(),
      ),
    )
        .toList();

    resultado.sort((a, b) {
      final cmpTipo = a.tipo.compareTo(b.tipo);
      if (cmpTipo != 0) return cmpTipo;
      return a.nombre.compareTo(b.nombre);
    });

    return resultado;
  }
}

class _AcumuladorInsumo {
  final String nombre;
  final String tipo;
  final String unidad;
  final int precioUnitarioNeto;
  double cantidad;

  _AcumuladorInsumo({
    required this.nombre,
    required this.tipo,
    required this.unidad,
    required this.precioUnitarioNeto,
    required this.cantidad,
  });
}