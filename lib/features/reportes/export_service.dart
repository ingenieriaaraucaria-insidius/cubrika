import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/config/perfil_emisor.dart';
import '../../core/database/app_database.dart';
import '../../core/engine/calculadora_presupuesto.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_formatter.dart';

class OpcionesCotizacion {
  final String emisor;
  final String rutORegistro;
  final String contacto;
  final String formaPago;
  final String plazoEjecucion;
  final int validezDias;
  final String exclusiones;
  final bool incluirAnexoCubicacion;

  const OpcionesCotizacion({
    this.emisor = '',
    this.rutORegistro = '',
    this.contacto = '',
    this.formaPago =
    '50% anticipo al inicio, 25% contra avance, 25% contra entrega final.',
    this.plazoEjecucion = 'A convenir según programación de obra.',
    this.validezDias = 15,
    this.exclusiones =
    'No incluye derechos municipales, costos de empalme distribuidora, trámites SEC (TE1) ni ensayos de laboratorio, salvo indicación expresa en itemizado.',
    this.incluirAnexoCubicacion = true,
  });

  factory OpcionesCotizacion.desdePerfil(PerfilEmisor p) {
    return OpcionesCotizacion(
      emisor: p.nombreEmpresa,
      rutORegistro: p.rutORegistro,
      contacto: p.contacto,
      formaPago: p.formaPagoDefault,
      plazoEjecucion: p.plazoDefault,
      validezDias: p.validezDiasDefault,
      exclusiones: p.exclusionesDefault,
      incluirAnexoCubicacion: p.incluirAnexoDefault,
    );
  }
}

class ExportService {
  static String _pdfSafe(String text) {
    return text
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('’', "'")
        .replaceAll('•', '-')
        .replaceAll(RegExp(r'[^\x00-\xFF]'), '');
  }

  static Future<void> generarYCompartirPdf({
    required Proyecto proyecto,
    required List<PartidaCalculada> partidasCalculadas,
    required List<Medicion> todasMediciones,
    required ResumenPresupuesto resumen,
    required bool modoCliente,
    OpcionesCotizacion opciones = const OpcionesCotizacion(),
  }) async {
    final doc = pw.Document();
    final fechaStr = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final factor = resumen.factorVentaNeto;

    final headers = [
      'Ítem',
      'Partida',
      'Un.',
      'Cant.',
      modoCliente ? 'P.U. Neto' : 'P.U. C.D.',
      modoCliente ? 'Total Neto' : 'Total C.D.',
    ];

    final rows = partidasCalculadas.map((pc) {
      final pu = modoCliente ? pc.puVentaNeto(factor) : pc.puCostoDirecto;
      final sub =
      modoCliente ? pc.subtotalVentaNeto(factor) : pc.subtotalCostoDirecto;
      return [
        pc.partida.item,
        _pdfSafe(pc.partida.nombre),
        _pdfSafe(pc.partida.unidad),
        formatoCantidad(pc.cantidad),
        formatoClp(pu),
        formatoClp(sub),
      ];
    }).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      modoCliente
                          ? 'COTIZACIÓN DE OBRA'
                          : 'PRESUPUESTO DETALLADO (INTERNO)',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blueGrey900,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      _pdfSafe('Proyecto: ${proyecto.nombre}'),
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    if (proyecto.cliente != null &&
                        proyecto.cliente!.trim().isNotEmpty)
                      pw.Text(
                        _pdfSafe('Cliente: ${proyecto.cliente}'),
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    if (proyecto.ubicacion != null &&
                        proyecto.ubicacion!.trim().isNotEmpty)
                      pw.Text(
                        _pdfSafe('Ubicación: ${proyecto.ubicacion}'),
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    if (proyecto.latitud != null && proyecto.longitud != null)
                      pw.Text(
                        'Coordenadas GPS: ${proyecto.latitud!.toStringAsFixed(5)}, ${proyecto.longitud!.toStringAsFixed(5)}',
                        style: const pw.TextStyle(
                            fontSize: 8.5, color: PdfColors.grey700),
                      ),
                    pw.Text(
                      _pdfSafe(
                          'Alcance: ${CalculadoraPresupuesto.textoAlcance(proyecto)}'),
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                flex: 2,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      opciones.emisor.trim().isNotEmpty
                          ? _pdfSafe(opciones.emisor.trim())
                          : 'CUBRIKA',
                      textAlign: pw.TextAlign.right,
                      style: pw.TextStyle(
                        fontSize: 12.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.amber800,
                      ),
                    ),
                    if (opciones.rutORegistro.trim().isNotEmpty)
                      pw.Text(
                        _pdfSafe(opciones.rutORegistro.trim()),
                        textAlign: pw.TextAlign.right,
                        style: const pw.TextStyle(fontSize: 8.5),
                      ),
                    if (opciones.contacto.trim().isNotEmpty)
                      pw.Text(
                        _pdfSafe(opciones.contacto.trim()),
                        textAlign: pw.TextAlign.right,
                        style: const pw.TextStyle(
                            fontSize: 8, color: PdfColors.grey700),
                      ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Fecha: $fechaStr',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.Text(
                      'Validez: ${opciones.validezDias} días corridos',
                      style: const pw.TextStyle(
                          fontSize: 8.5, color: PdfColors.grey700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: rows,
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
              fontSize: 9,
            ),
            headerDecoration:
            const pw.BoxDecoration(color: PdfColors.blueGrey800),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignments: {
              0: pw.Alignment.center,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.center,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.centerRight,
            },
            columnWidths: {
              0: const pw.FlexColumnWidth(0.7),
              1: const pw.FlexColumnWidth(3.8),
              2: const pw.FlexColumnWidth(0.7),
              3: const pw.FlexColumnWidth(1.0),
              4: const pw.FlexColumnWidth(1.3),
              5: const pw.FlexColumnWidth(1.4),
            },
          ),
          pw.SizedBox(height: 16),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 245,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.blueGrey300),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Column(
                children: [
                  if (!modoCliente) ...[
                    _filaResumenPdf(
                      'Costo Directo',
                      formatoClp(resumen.costoDirecto),
                    ),
                    _filaResumenPdf(
                      'Gastos Generales (${formatoPorcentaje(proyecto.gastosGeneralesPorcentaje)})',
                      formatoClp(resumen.gastosGenerales),
                    ),
                    _filaResumenPdf(
                      'Utilidad (${formatoPorcentaje(proyecto.utilidadPorcentaje)})',
                      formatoClp(resumen.utilidad),
                    ),
                    pw.Divider(color: PdfColors.grey400),
                  ],
                  _filaResumenPdf(
                    'Subtotal Neto',
                    formatoClp(resumen.subtotalNeto),
                    bold: true,
                  ),
                  _filaResumenPdf(
                    'IVA (${formatoPorcentaje(proyecto.ivaPorcentaje)})',
                    formatoClp(resumen.iva),
                  ),
                  pw.Divider(color: PdfColors.blueGrey800, thickness: 1.2),
                  _filaResumenPdf(
                    'TOTAL BRUTO',
                    formatoClp(resumen.totalBruto),
                    bold: true,
                    fontSize: 11,
                  ),
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'CONDICIONES COMERCIALES Y EXCLUSIONES',
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blueGrey900,
                  ),
                ),
                pw.SizedBox(height: 4),
                if (opciones.formaPago.trim().isNotEmpty)
                  pw.Text(
                    _pdfSafe('Forma de pago: ${opciones.formaPago.trim()}'),
                    style: const pw.TextStyle(fontSize: 8.5),
                  ),
                if (opciones.plazoEjecucion.trim().isNotEmpty)
                  pw.Text(
                    _pdfSafe(
                        'Plazo de ejecución: ${opciones.plazoEjecucion.trim()}'),
                    style: const pw.TextStyle(fontSize: 8.5),
                  ),
                if (opciones.exclusiones.trim().isNotEmpty)
                  pw.Text(
                    _pdfSafe('Exclusiones: ${opciones.exclusiones.trim()}'),
                    style: const pw.TextStyle(fontSize: 8.5),
                  ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Valores expresados en CLP. Cubicación levantada en terreno según criterio NCh 353.',
                  style: const pw.TextStyle(
                      fontSize: 8, color: PdfColors.grey700),
                ),
              ],
            ),
          ),
          if (opciones.incluirAnexoCubicacion &&
              todasMediciones.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              'ANEXO: RESUMEN DE CUBICACIÓN POR PARTES (NCh 353)',
              style: pw.TextStyle(
                fontSize: 10.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blueGrey800,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: ['Partida', 'Sector', 'Detalle', 'Parcial'],
              data: [
                for (final pc in partidasCalculadas)
                  for (final m in todasMediciones
                      .where((x) => x.proyectoPartidaId == pc.partida.id))
                    [
                      '${pc.partida.item}. ${_pdfSafe(pc.partida.nombre)}',
                      _pdfSafe(m.sector),
                      _resumenDimensiones(m),
                      '${formatoCantidad(CalculadoraPresupuesto.calcularParcialMedicion(m))} ${_pdfSafe(pc.partida.unidad)}',
                    ],
              ],
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 8,
              ),
              headerDecoration:
              const pw.BoxDecoration(color: PdfColors.blueGrey700),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellAlignments: {
                3: pw.Alignment.centerRight,
              },
            ),
          ],
        ],
      ),
    );

    final bytes = await doc.save();
    final safeName =
    proyecto.nombre.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Cubrika_$safeName.pdf',
    );
  }

  static pw.Widget _filaResumenPdf(
      String label,
      String value, {
        bool bold = false,
        double fontSize = 9.5,
      }) {
    final style = pw.TextStyle(
      fontSize: fontSize,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text(value, style: style),
        ],
      ),
    );
  }

  static String _resumenDimensiones(Medicion m) {
    final partes = <String>[];
    if (m.veces != 1) partes.add('${formatoCantidad(m.veces)}x');
    if (m.largo != null) partes.add('L:${formatoCantidad(m.largo!)}');
    if (m.ancho != null) partes.add('A:${formatoCantidad(m.ancho!)}');
    if (m.alto != null) partes.add('H:${formatoCantidad(m.alto!)}');
    if (partes.isEmpty) partes.add('${formatoCantidad(m.veces)} un');
    return '${m.esDescuento ? '(-) ' : ''}${partes.join(' ')}';
  }

  static Future<void> exportarYCompartirExcel({
    required Proyecto proyecto,
    required List<PartidaCalculada> partidasCalculadas,
    required List<Medicion> todasMediciones,
    required List<ProyectoApuItem> todosApu,
    required ResumenPresupuesto resumen,
  }) async {
    final excel = Excel.createExcel();

    final sPres = excel['Presupuesto'];
    excel.delete('Sheet1');

    sPres.appendRow([
      TextCellValue('PROYECTO'),
      TextCellValue(proyecto.nombre),
    ]);
    sPres.appendRow([
      TextCellValue('CLIENTE'),
      TextCellValue(proyecto.cliente ?? ''),
    ]);
    sPres.appendRow([
      TextCellValue('ALCANCE'),
      TextCellValue(CalculadoraPresupuesto.textoAlcance(proyecto)),
    ]);
    sPres.appendRow([TextCellValue('')]);
    sPres.appendRow([
      TextCellValue('Ítem'),
      TextCellValue('Partida'),
      TextCellValue('Unidad'),
      TextCellValue('Cantidad'),
      TextCellValue('P.U. Costo Directo'),
      TextCellValue('Total Costo Directo'),
      TextCellValue('P.U. Venta Neto'),
      TextCellValue('Total Venta Neto'),
    ]);

    final factor = resumen.factorVentaNeto;
    for (final pc in partidasCalculadas) {
      sPres.appendRow([
        TextCellValue(pc.partida.item),
        TextCellValue(pc.partida.nombre),
        TextCellValue(pc.partida.unidad),
        DoubleCellValue(pc.cantidad),
        IntCellValue(pc.puCostoDirecto),
        IntCellValue(pc.subtotalCostoDirecto),
        IntCellValue(pc.puVentaNeto(factor)),
        IntCellValue(pc.subtotalVentaNeto(factor)),
      ]);
    }

    sPres.appendRow([TextCellValue('')]);
    sPres.appendRow([
      TextCellValue(''),
      TextCellValue('Costo Directo'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(resumen.costoDirecto),
    ]);
    sPres.appendRow([
      TextCellValue(''),
      TextCellValue(
          'Gastos Generales (${formatoPorcentaje(proyecto.gastosGeneralesPorcentaje)})'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(resumen.gastosGenerales),
    ]);
    sPres.appendRow([
      TextCellValue(''),
      TextCellValue(
          'Utilidad (${formatoPorcentaje(proyecto.utilidadPorcentaje)})'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(resumen.utilidad),
    ]);
    sPres.appendRow([
      TextCellValue(''),
      TextCellValue('Subtotal Neto'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(resumen.subtotalNeto),
    ]);
    sPres.appendRow([
      TextCellValue(''),
      TextCellValue('IVA (${formatoPorcentaje(proyecto.ivaPorcentaje)})'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(resumen.iva),
    ]);
    sPres.appendRow([
      TextCellValue(''),
      TextCellValue('TOTAL BRUTO'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      IntCellValue(resumen.totalBruto),
    ]);

    final sCub = excel['Cubicacion'];
    sCub.appendRow([
      TextCellValue('Ítem'),
      TextCellValue('Partida'),
      TextCellValue('Sector'),
      TextCellValue('Veces'),
      TextCellValue('Largo'),
      TextCellValue('Ancho'),
      TextCellValue('Alto'),
      TextCellValue('Descuento'),
      TextCellValue('Parcial'),
      TextCellValue('Unidad'),
    ]);

    for (final pc in partidasCalculadas) {
      final meds =
      todasMediciones.where((m) => m.proyectoPartidaId == pc.partida.id);
      for (final m in meds) {
        sCub.appendRow([
          TextCellValue(pc.partida.item),
          TextCellValue(pc.partida.nombre),
          TextCellValue(m.sector),
          DoubleCellValue(m.veces),
          m.largo != null ? DoubleCellValue(m.largo!) : TextCellValue(''),
          m.ancho != null ? DoubleCellValue(m.ancho!) : TextCellValue(''),
          m.alto != null ? DoubleCellValue(m.alto!) : TextCellValue(''),
          TextCellValue(m.esDescuento ? 'SI' : 'NO'),
          DoubleCellValue(CalculadoraPresupuesto.calcularParcialMedicion(m)),
          TextCellValue(pc.partida.unidad),
        ]);
      }
    }

    final sExp = excel['Explosion_Insumos'];
    sExp.appendRow([
      TextCellValue('Tipo'),
      TextCellValue('Insumo'),
      TextCellValue('Unidad'),
      TextCellValue('Cantidad Total (c/pérdida)'),
      TextCellValue('Precio Unit. Neto'),
      TextCellValue('Costo Total Neto'),
    ]);

    final explosion = CalculadoraPresupuesto.calcularExplosionInsumos(
      proyecto: proyecto,
      partidas: partidasCalculadas.map((e) => e.partida).toList(),
      todasMediciones: todasMediciones,
      todosApu: todosApu,
    );

    for (final ins in explosion) {
      sExp.appendRow([
        TextCellValue(ins.tipo),
        TextCellValue(ins.nombre),
        TextCellValue(ins.unidad),
        DoubleCellValue(ins.cantidadTotal),
        IntCellValue(ins.precioUnitarioNeto),
        IntCellValue(ins.costoTotalNeto),
      ]);
    }

    final bytes = excel.encode();
    if (bytes == null) return;

    final dir = await getTemporaryDirectory();
    final safeName =
    proyecto.nombre.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File(p.join(dir.path, 'Cubrika_$safeName.xlsx'));
    await file.writeAsBytes(bytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Presupuesto y cubicación Cubrika: ${proyecto.nombre}',
    );
  }
}