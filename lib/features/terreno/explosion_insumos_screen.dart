import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/engine/calculadora_presupuesto.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_formatter.dart';
import '../reportes/whatsapp_service.dart';

class ExplosionInsumosScreen extends ConsumerWidget {
  final int proyectoId;
  final String nombreProyecto;

  const ExplosionInsumosScreen({
    super.key,
    required this.proyectoId,
    required this.nombreProyecto,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proyectoAsync = ref.watch(proyectoDetalleProvider(proyectoId));
    final partidasAsync = ref.watch(partidasProyectoProvider(proyectoId));
    final medicionesAsync = ref.watch(medicionesProyectoProvider(proyectoId));
    final apuAsync = ref.watch(apuProyectoProvider(proyectoId));

    return proyectoAsync.when(
      loading: () =>
      const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (proyecto) {
        final partidas = partidasAsync.valueOrNull ?? [];
        final mediciones = medicionesAsync.valueOrNull ?? [];
        final apus = apuAsync.valueOrNull ?? [];

        final lista = CalculadoraPresupuesto.calcularExplosionInsumos(
          proyecto: proyecto,
          partidas: partidas,
          todasMediciones: mediciones,
          todosApu: apus,
        );

        final materiales = lista.where((e) => e.tipo == 'MATERIAL').toList();
        final manoObra = lista.where((e) => e.tipo == 'MANO_OBRA').toList();
        final otros = lista
            .where((e) => e.tipo != 'MATERIAL' && e.tipo != 'MANO_OBRA')
            .toList();

        final totalMat =
        materiales.fold<int>(0, (s, e) => s + e.costoTotalNeto);
        final totalMo = manoObra.fold<int>(0, (s, e) => s + e.costoTotalNeto);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Explosión de Insumos'),
            actions: [
              if (lista.isNotEmpty)
                IconButton(
                  tooltip: 'Enviar lista de compras por WhatsApp',
                  icon: const Icon(Icons.share),
                  onPressed: () => WhatsappService.compartirListaCompras(
                    proyecto: proyecto,
                    insumos: lista,
                  ),
                ),
            ],
          ),
          body: lista.isEmpty
              ? const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Aún no hay mediciones cubicadas para el alcance activo de esta obra.\nAgrega partidas y mete metros/puntos para ver la lista de compras.',
                textAlign: TextAlign.center,
              ),
            ),
          )
              : ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Text(
                nombreProyecto,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'Alcance activo: ${CalculadoraPresupuesto.textoAlcance(proyecto)}',
                style:
                const TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
              const SizedBox(height: 8),
              if (materiales.isNotEmpty) ...[
                _encabezadoSeccion(
                  'MATERIALES A COMPRAR (c/ pérdida)',
                  formatoClp(totalMat),
                  Colors.amber.shade800,
                ),
                ...materiales.map((ins) => Card(
                  child: ListTile(
                    title: Text(ins.nombre),
                    subtitle: Text(
                      'Exacto: ${formatoCantidad(ins.cantidadTotal)} ${ins.unidad}  ·  Sugerido compra: ${ins.cantidadTotal.ceil()} ${ins.unidad}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatoClp(ins.costoTotalNeto),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${formatoClp(ins.precioUnitarioNeto)}/${ins.unidad}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
              if (manoObra.isNotEmpty) ...[
                const SizedBox(height: 14),
                _encabezadoSeccion(
                  'MANO DE OBRA BASE (sin LL.SS.)',
                  formatoClp(totalMo),
                  Colors.indigo.shade700,
                ),
                ...manoObra.map((ins) => Card(
                  child: ListTile(
                    title: Text(ins.nombre),
                    subtitle: Text(
                      'Total estimado: ${formatoCantidad(ins.cantidadTotal)} ${ins.unidad}',
                    ),
                    trailing: Text(
                      formatoClp(ins.costoTotalNeto),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                )),
              ],
              if (otros.isNotEmpty) ...[
                const SizedBox(height: 14),
                _encabezadoSeccion(
                    'EQUIPOS / SUBCONTRATOS', '', Colors.teal),
                ...otros.map((ins) => Card(
                  child: ListTile(
                    title: Text(ins.nombre),
                    subtitle: Text(
                        '${formatoCantidad(ins.cantidadTotal)} ${ins.unidad}'),
                    trailing: Text(
                      formatoClp(ins.costoTotalNeto),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                )),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _encabezadoSeccion(String titulo, String total, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titulo,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: color,
            ),
          ),
          if (total.isNotEmpty)
            Text(
              total,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: color,
              ),
            ),
        ],
      ),
    );
  }
}