import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/config/perfil_emisor.dart';
import '../../core/database/app_database.dart';
import '../../core/engine/calculadora_presupuesto.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_formatter.dart';

class WhatsappService {
  static Future<void> compartirResumenPresupuesto({
    required Proyecto proyecto,
    required List<PartidaCalculada> partidasCalculadas,
    required ResumenPresupuesto resumen,
    required bool modoCliente,
    required PerfilEmisor perfil,
  }) async {
    final fecha = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final factor = resumen.factorVentaNeto;
    final buf = StringBuffer();

    buf.writeln(
      modoCliente
          ? '*COTIZACIÓN DE OBRA*'
          : '*RESUMEN PRESUPUESTO (INTERNO)*',
    );
    buf.writeln('*Proyecto:* ${proyecto.nombre}');
    if (proyecto.cliente != null && proyecto.cliente!.trim().isNotEmpty) {
      buf.writeln('*Cliente:* ${proyecto.cliente}');
    }
    if (proyecto.ubicacion != null && proyecto.ubicacion!.trim().isNotEmpty) {
      buf.writeln('*Ubicación:* ${proyecto.ubicacion}');
    }
    if (proyecto.latitud != null && proyecto.longitud != null) {
      buf.writeln(
        '*Mapa:* https://www.google.com/maps/search/?api=1&query=${proyecto.latitud},${proyecto.longitud}',
      );
    }
    buf.writeln('*Alcance:* ${CalculadoraPresupuesto.textoAlcance(proyecto)}');
    buf.writeln('*Fecha:* $fecha');
    buf.writeln('');
    buf.writeln('*ITEMIZADO:*');

    for (final pc in partidasCalculadas) {
      final sub =
      modoCliente ? pc.subtotalVentaNeto(factor) : pc.subtotalCostoDirecto;
      buf.writeln(
        '${pc.partida.item}. ${pc.partida.nombre} (${formatoCantidad(pc.cantidad)} ${pc.partida.unidad}) -> *${formatoClp(sub)}*',
      );
    }

    buf.writeln('');
    if (!modoCliente) {
      buf.writeln('Costo Directo: ${formatoClp(resumen.costoDirecto)}');
      if (resumen.gastosGenerales > 0 || resumen.utilidad > 0) {
        buf.writeln(
          'GG + Utilidad: ${formatoClp(resumen.gastosGenerales + resumen.utilidad)}',
        );
      }
    }
    buf.writeln('Subtotal Neto: ${formatoClp(resumen.subtotalNeto)}');
    buf.writeln(
      'IVA (${formatoPorcentaje(proyecto.ivaPorcentaje)}): ${formatoClp(resumen.iva)}',
    );
    buf.writeln('*TOTAL BRUTO: ${formatoClp(resumen.totalBruto)}*');

    if (perfil.nombreEmpresa.trim().isNotEmpty) {
      buf.writeln('');
      buf.writeln('— ${perfil.nombreEmpresa.trim()}');
      if (perfil.contacto.trim().isNotEmpty) {
        buf.writeln(perfil.contacto.trim());
      }
    }

    await Share.share(buf.toString());
  }

  static Future<void> compartirListaCompras({
    required Proyecto proyecto,
    required List<InsumoConsolidado> insumos,
  }) async {
    final materiales = insumos.where((e) => e.tipo == 'MATERIAL').toList();
    final manoObra = insumos.where((e) => e.tipo == 'MANO_OBRA').toList();
    final otros = insumos
        .where((e) => e.tipo != 'MATERIAL' && e.tipo != 'MANO_OBRA')
        .toList();

    final buf = StringBuffer();
    buf.writeln('*LISTA DE INSUMOS / COMPRAS*');
    buf.writeln('*Obra:* ${proyecto.nombre}');
    buf.writeln('*Alcance:* ${CalculadoraPresupuesto.textoAlcance(proyecto)}');
    buf.writeln('');

    if (materiales.isNotEmpty) {
      final totalMat = materiales.fold<int>(0, (s, e) => s + e.costoTotalNeto);
      buf.writeln('*MATERIALES (incluye pérdida):*');
      for (final m in materiales) {
        buf.writeln(
          '- ${m.nombre}: *${m.cantidadTotal.ceil()} ${m.unidad}* (exacto ${formatoCantidad(m.cantidadTotal)}) ~ ${formatoClp(m.costoTotalNeto)}',
        );
      }
      buf.writeln('Subtotal Materiales Neto: *${formatoClp(totalMat)}*');
      buf.writeln('');
    }

    if (manoObra.isNotEmpty) {
      final totalMo = manoObra.fold<int>(0, (s, e) => s + e.costoTotalNeto);
      buf.writeln('*MANO DE OBRA ESTIMADA:*');
      for (final mo in manoObra) {
        buf.writeln(
          '- ${mo.nombre}: *${formatoCantidad(mo.cantidadTotal)} ${mo.unidad}* (${formatoClp(mo.costoTotalNeto)})',
        );
      }
      buf.writeln('Subtotal MO Base (sin LL.SS.): *${formatoClp(totalMo)}*');
      buf.writeln('');
    }

    if (otros.isNotEmpty) {
      buf.writeln('*EQUIPOS / SUBCONTRATOS:*');
      for (final o in otros) {
        buf.writeln(
          '- ${o.nombre}: ${formatoCantidad(o.cantidadTotal)} ${o.unidad} (${formatoClp(o.costoTotalNeto)})',
        );
      }
    }

    await Share.share(buf.toString());
  }

  static Future<void> respaldarBaseDatos(AppDatabase db) async {
    await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    final rutaOriginal = await db.obtenerRutaBaseDatos();
    final archivoOriginal = File(rutaOriginal);
    if (!await archivoOriginal.exists()) return;

    final dirTemp = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final copia = File(p.join(dirTemp.path, 'Cubrika_Respaldo_$stamp.sqlite'));
    await archivoOriginal.copy(copia.path);

    await Share.shareXFiles(
      [XFile(copia.path)],
      text: 'Respaldo base de datos Cubrika ($stamp)',
    );
  }
}