import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/perfil_emisor.dart';
import '../../core/database/app_database.dart';
import '../../core/engine/calculadora_presupuesto.dart';
import '../../core/providers/app_providers.dart';
import '../../core/sync/supabase_sync_service.dart';
import '../../core/sync/uf_service.dart';
import '../../core/utils/currency_formatter.dart';
import '../reportes/export_service.dart';
import '../reportes/whatsapp_service.dart';
import 'cubicacion_partida_screen.dart';
import 'explosion_insumos_screen.dart';
import 'selector_mapa_screen.dart';
import 'selector_partida_screen.dart';

class PresupuestoProyectoScreen extends ConsumerWidget {
  final int proyectoId;

  const PresupuestoProyectoScreen({super.key, required this.proyectoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proyectoAsync = ref.watch(proyectoDetalleProvider(proyectoId));
    final partidasAsync = ref.watch(partidasProyectoProvider(proyectoId));
    final medicionesAsync = ref.watch(medicionesProyectoProvider(proyectoId));
    final apuAsync = ref.watch(apuProyectoProvider(proyectoId));
    final modoCliente = ref.watch(modoClienteProvider);
    final cfgNube = ref.watch(configNubeProvider);
    final ufHoy = cfgNube.ultimaUfValor;

    String fechaUfStr = '';
    if (cfgNube.ultimaUfFecha != null && cfgNube.ultimaUfFecha!.isNotEmpty) {
      final dt = DateTime.tryParse(cfgNube.ultimaUfFecha!);
      fechaUfStr = dt != null
          ? DateFormat('dd/MM/yyyy').format(dt)
          : cfgNube.ultimaUfFecha!;
    }

    return proyectoAsync.when(
      loading: () =>
      const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (proyecto) {
        final partidas = partidasAsync.valueOrNull ?? [];
        final mediciones = medicionesAsync.valueOrNull ?? [];
        final apus = apuAsync.valueOrNull ?? [];

        final calculadas = calcularPartidasProyecto(
          proyecto: proyecto,
          partidas: partidas,
          todasMediciones: mediciones,
          todosApu: apus,
        );

        final costoDirectoTotal =
        calculadas.fold<int>(0, (s, e) => s + e.subtotalCostoDirecto);

        final resumen = CalculadoraPresupuesto.calcularPiePresupuesto(
          costoDirecto: costoDirectoTotal,
          proyecto: proyecto,
        );

        final factorVenta = resumen.factorVentaNeto;
        final tieneMapa =
            proyecto.latitud != null && proyecto.longitud != null;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(proyecto.nombre, style: const TextStyle(fontSize: 16)),
                Text(
                  modoCliente
                      ? 'MODO CLIENTE ACTIVO'
                      : 'Vista Interna (Costos)',
                  style: TextStyle(
                    fontSize: 11,
                    color: modoCliente ? Colors.green.shade700 : Colors.grey,
                    fontWeight:
                    modoCliente ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: tieneMapa
                    ? 'Ver / Editar ubicación en mapa'
                    : 'Fijar ubicación en mapa',
                icon: Icon(
                  tieneMapa ? Icons.location_on : Icons.add_location_alt,
                  color: tieneMapa ? Colors.teal : null,
                ),
                onPressed: () => _menuUbicacionMapa(context, ref, proyecto),
              ),
              IconButton(
                tooltip: modoCliente
                    ? 'Salir de Modo Cliente'
                    : 'Activar Modo Cliente (oculta márgenes)',
                icon: Icon(
                  modoCliente ? Icons.visibility_off : Icons.visibility,
                  color: modoCliente ? Colors.green : null,
                ),
                onPressed: () {
                  ref.read(modoClienteProvider.notifier).state = !modoCliente;
                },
              ),
              if (!modoCliente)
                IconButton(
                  tooltip: 'Explosión de Insumos (Compras)',
                  icon: const Icon(Icons.shopping_cart_checkout),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExplosionInsumosScreen(
                          proyectoId: proyecto.id,
                          nombreProyecto: proyecto.nombre,
                        ),
                      ),
                    );
                  },
                ),
              PopupMenuButton<String>(
                onSelected: (accion) async {
                  if (accion == 'datos') {
                    await _editarDatosObra(context, ref, proyecto);
                  } else if (accion == 'params') {
                    await _editarParametros(context, ref, proyecto);
                  } else if (accion == 'whatsapp') {
                    final perfil = ref.read(perfilEmisorProvider);
                    await WhatsappService.compartirResumenPresupuesto(
                      proyecto: proyecto,
                      partidasCalculadas: calculadas,
                      resumen: resumen,
                      modoCliente: modoCliente,
                      perfil: perfil,
                    );
                  } else if (accion == 'pdf') {
                    final perfil = ref.read(perfilEmisorProvider);
                    final opciones =
                    await _dialogOpcionesPdf(context, modoCliente, perfil);
                    if (opciones == null) return;
                    await ExportService.generarYCompartirPdf(
                      proyecto: proyecto,
                      partidasCalculadas: calculadas,
                      todasMediciones: mediciones,
                      resumen: resumen,
                      modoCliente: modoCliente,
                      opciones: opciones,
                    );
                  } else if (accion == 'excel') {
                    await ExportService.exportarYCompartirExcel(
                      proyecto: proyecto,
                      partidasCalculadas: calculadas,
                      todasMediciones: mediciones,
                      todosApu: apus,
                      resumen: resumen,
                    );
                  } else if (accion == 'sync_precios') {
                    await _confirmarActualizarPrecios(context, ref, proyecto);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'whatsapp',
                    child: ListTile(
                      leading: Icon(Icons.share, color: Colors.teal),
                      title: Text('Enviar resumen por WhatsApp'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'pdf',
                    child: ListTile(
                      leading: Icon(Icons.picture_as_pdf, color: Colors.red),
                      title: Text('Exportar PDF Cotización'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'excel',
                    child: ListTile(
                      leading: Icon(Icons.table_view, color: Colors.green),
                      title: Text('Exportar Excel (3 hojas)'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'datos',
                    child: ListTile(
                      leading: Icon(Icons.edit_note),
                      title: Text('Editar datos de obra'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  if (!modoCliente) ...[
                    const PopupMenuItem(
                      value: 'params',
                      child: ListTile(
                        leading: Icon(Icons.tune),
                        title: Text('Parámetros (GG / Util. / LL.SS.)'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'sync_precios',
                      child: ListTile(
                        leading: Icon(Icons.sync),
                        title: Text('Actualizar precios desde Catálogo'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              if (!modoCliente)
                Container(
                  width: double.infinity,
                  color: Colors.grey.shade100,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        const Text(
                          'Incluye: ',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.blueGrey),
                        ),
                        const SizedBox(width: 4),
                        FilterChip(
                          label: const Text('Materiales',
                              style: TextStyle(fontSize: 12)),
                          visualDensity: VisualDensity.compact,
                          selected: proyecto.incluirMateriales,
                          onSelected: (v) => ref
                              .read(dbProvider)
                              .actualizarAlcanceProyecto(
                            proyectoId: proyecto.id,
                            incluirMateriales: v,
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: const Text('Mano de Obra',
                              style: TextStyle(fontSize: 12)),
                          visualDensity: VisualDensity.compact,
                          selected: proyecto.incluirManoObra,
                          onSelected: (v) => ref
                              .read(dbProvider)
                              .actualizarAlcanceProyecto(
                            proyectoId: proyecto.id,
                            incluirManoObra: v,
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: const Text('Equipos',
                              style: TextStyle(fontSize: 12)),
                          visualDensity: VisualDensity.compact,
                          selected: proyecto.incluirEquipos,
                          onSelected: (v) => ref
                              .read(dbProvider)
                              .actualizarAlcanceProyecto(
                            proyectoId: proyecto.id,
                            incluirEquipos: v,
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: const Text('Subcontratos',
                              style: TextStyle(fontSize: 12)),
                          visualDensity: VisualDensity.compact,
                          selected: proyecto.incluirSubcontratos,
                          onSelected: (v) => ref
                              .read(dbProvider)
                              .actualizarAlcanceProyecto(
                            proyectoId: proyecto.id,
                            incluirSubcontratos: v,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: calculadas.isEmpty
                    ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt,
                            size: 56, color: Colors.amber.shade700),
                        const SizedBox(height: 12),
                        const Text(
                          'Sin partidas en esta obra.\nToca "+ Partida" para elegir especialidades o crear una partida rápida.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 90),
                  itemCount: calculadas.length,
                  itemBuilder: (context, index) {
                    final pc = calculadas[index];
                    final pu = modoCliente
                        ? pc.puVentaNeto(factorVenta)
                        : pc.puCostoDirecto;
                    final sub = modoCliente
                        ? pc.subtotalVentaNeto(factorVenta)
                        : pc.subtotalCostoDirecto;

                    return Card(
                      child: ListTile(
                        title: Text(
                          '${pc.partida.item}. ${pc.partida.nombre}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${formatoCantidad(pc.cantidad)} ${pc.partida.unidad} (${pc.cantidadMediciones} tramos) · PU ${formatoClp(pu)}',
                            ),
                            if (!modoCliente &&
                                pc.desglose.manual == null)
                              Text(
                                [
                                  if (pc.desglose.materiales > 0)
                                    'Mat: ${formatoClp(pc.desglose.materiales)}',
                                  if (pc.desglose.manoObraConCargas > 0)
                                    'MO: ${formatoClp(pc.desglose.manoObraConCargas)}',
                                  if (pc.desglose.equipos > 0)
                                    'Eq: ${formatoClp(pc.desglose.equipos)}',
                                  if (pc.desglose.subcontratos > 0)
                                    'Subc: ${formatoClp(pc.desglose.subcontratos)}',
                                ].join(' · '),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.blueGrey.shade600,
                                ),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatoClp(sub),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            if (!modoCliente)
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 20, color: Colors.red),
                                onPressed: () => ref
                                    .read(dbProvider)
                                    .eliminarPartidaDeProyecto(
                                    pc.partida.id),
                              ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CubicacionPartidaScreen(
                                proyecto: proyecto,
                                partida: pc.partida,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.blueGrey.shade900,
                  boxShadow: const [
                    BoxShadow(blurRadius: 8, color: Colors.black26)
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!modoCliente) ...[
                        _filaPie('Costo Directo', resumen.costoDirecto),
                        if (proyecto.gastosGeneralesPorcentaje > 0 ||
                            proyecto.utilidadPorcentaje > 0)
                          _filaPie(
                            'GG (${formatoPorcentaje(proyecto.gastosGeneralesPorcentaje)}) + Util (${formatoPorcentaje(proyecto.utilidadPorcentaje)})',
                            resumen.gastosGenerales + resumen.utilidad,
                          ),
                      ],
                      _filaPie(
                        'Subtotal Neto',
                        resumen.subtotalNeto,
                        extraTexto: (ufHoy != null && ufHoy > 0)
                            ? ' (${UfService.formatoMontoEnUf(resumen.subtotalNeto, ufHoy)})'
                            : '',
                      ),
                      _filaPie(
                          'IVA (${formatoPorcentaje(proyecto.ivaPorcentaje)})',
                          resumen.iva),
                      const Divider(color: Colors.white24, height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TOTAL BRUTO',
                                style: TextStyle(
                                  color: Colors.amber,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              if (ufHoy != null && ufHoy > 0)
                                Text(
                                  'UF ${UfService.formatoValorUf(ufHoy)}${fechaUfStr.isNotEmpty ? ' ($fechaUfStr)' : ''}',
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 10.5,
                                  ),
                                ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatoClp(resumen.totalBruto),
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              if (ufHoy != null && ufHoy > 0)
                                Text(
                                  UfService.formatoMontoEnUf(
                                      resumen.totalBruto, ufHoy),
                                  style: const TextStyle(
                                    color: Colors.amberAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 126),
            child: FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SelectorPartidaScreen(proyecto: proyecto),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Partida'),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmarActualizarPrecios(
      BuildContext context,
      WidgetRef ref,
      Proyecto proyecto,
      ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Actualizar precios de esta obra'),
        content: const Text(
          'Reemplazará los precios congelados de los insumos de esta obra por los precios vigentes de tu Catálogo Maestro (ya reajustados por UF). No cambia tus rendimientos ni tus cubicaciones.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );

    if (ok == true) {
      final cant = await ref
          .read(dbProvider)
          .actualizarPreciosObraDesdeCatalogo(proyecto.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              cant > 0
                  ? 'Se actualizaron $cant insumos con precios vigentes.'
                  : 'Todos los precios de esta obra ya estaban al día.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _menuUbicacionMapa(
      BuildContext context,
      WidgetRef ref,
      Proyecto proyecto,
      ) async {
    final tieneMapa = proyecto.latitud != null && proyecto.longitud != null;

    if (!tieneMapa) {
      final res = await Navigator.push<UbicacionSeleccionada>(
        context,
        MaterialPageRoute(builder: (_) => const SelectorMapaScreen()),
      );
      if (res != null) {
        await ref.read(dbProvider).actualizarUbicacionMapa(
          proyectoId: proyecto.id,
          latitud: res.latitud,
          longitud: res.longitud,
          ubicacionTexto: (proyecto.ubicacion == null ||
              proyecto.ubicacion!.trim().isEmpty)
              ? 'GPS: ${res.textoCoordenadas}'
              : null,
        );
      }
      return;
    }

    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.directions, color: Colors.teal),
              title: const Text('Abrir en Google Maps'),
              subtitle: Text(
                '${proyecto.latitud!.toStringAsFixed(5)}, ${proyecto.longitud!.toStringAsFixed(5)}',
              ),
              onTap: () async {
                Navigator.pop(ctx);
                final uri = Uri.parse(
                  'https://www.google.com/maps/search/?api=1&query=${proyecto.latitud},${proyecto.longitud}',
                );
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_location_alt),
              title: const Text('Cambiar ubicación en el mapa'),
              onTap: () async {
                Navigator.pop(ctx);
                final res = await Navigator.push<UbicacionSeleccionada>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SelectorMapaScreen(
                      latitudInicial: proyecto.latitud,
                      longitudInicial: proyecto.longitud,
                    ),
                  ),
                );
                if (res != null) {
                  await ref.read(dbProvider).actualizarUbicacionMapa(
                    proyectoId: proyecto.id,
                    latitud: res.latitud,
                    longitud: res.longitud,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaPie(String label, int monto, {String extraTexto = ''}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text('${formatoClp(monto)}$extraTexto',
              style: const TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }

  Future<OpcionesCotizacion?> _dialogOpcionesPdf(
      BuildContext context,
      bool modoCliente,
      PerfilEmisor perfil,
      ) async {
    final def = OpcionesCotizacion.desdePerfil(perfil);
    final emisorCtrl = TextEditingController(text: def.emisor);
    final rutCtrl = TextEditingController(text: def.rutORegistro);
    final contactoCtrl = TextEditingController(text: def.contacto);
    final pagoCtrl = TextEditingController(text: def.formaPago);
    final plazoCtrl = TextEditingController(text: def.plazoEjecucion);
    final validezCtrl = TextEditingController(text: def.validezDias.toString());
    final exclCtrl = TextEditingController(text: def.exclusiones);
    bool incluirAnexo = def.incluirAnexoCubicacion;

    return showDialog<OpcionesCotizacion>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(
            modoCliente
                ? 'Generar PDF (Modo Cliente)'
                : 'Generar PDF (Vista Interna)',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emisorCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Empresa / Profesional emisor',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: rutCtrl,
                  decoration: const InputDecoration(
                    labelText: 'RUT / Registro profesional',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: contactoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono / Correo',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: pagoCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Forma de pago',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: plazoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Plazo de ejecución',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: validezCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Validez de la oferta (días)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: exclCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Exclusiones',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  value: incluirAnexo,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Incluir anexo de cubicación por partes',
                    style: TextStyle(fontSize: 13),
                  ),
                  onChanged: (v) =>
                      setStateDialog(() => incluirAnexo = v ?? true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(
                  ctx,
                  OpcionesCotizacion(
                    emisor: emisorCtrl.text.trim(),
                    rutORegistro: rutCtrl.text.trim(),
                    contacto: contactoCtrl.text.trim(),
                    formaPago: pagoCtrl.text.trim(),
                    plazoEjecucion: plazoCtrl.text.trim(),
                    validezDias: int.tryParse(validezCtrl.text.trim()) ?? 15,
                    exclusiones: exclCtrl.text.trim(),
                    incluirAnexoCubicacion: incluirAnexo,
                  ),
                );
              },
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Generar PDF'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editarDatosObra(
      BuildContext context,
      WidgetRef ref,
      Proyecto proyecto,
      ) async {
    final nombreCtrl = TextEditingController(text: proyecto.nombre);
    final clienteCtrl = TextEditingController(text: proyecto.cliente ?? '');
    final ubicacionCtrl = TextEditingController(text: proyecto.ubicacion ?? '');
    double? lat = proyecto.latitud;
    double? lng = proyecto.longitud;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Editar datos de obra'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Proyecto *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: clienteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Cliente',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ubicacionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación / Sector',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      icon: Icon(
                        lat != null ? Icons.location_on : Icons.map_outlined,
                        color: lat != null ? Colors.teal : null,
                      ),
                      onPressed: () async {
                        final res = await Navigator.push<UbicacionSeleccionada>(
                          ctx,
                          MaterialPageRoute(
                            builder: (_) => SelectorMapaScreen(
                              latitudInicial: lat,
                              longitudInicial: lng,
                            ),
                          ),
                        );
                        if (res != null) {
                          setStateDialog(() {
                            lat = res.latitud;
                            lng = res.longitud;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () {
                  if (nombreCtrl.text.trim().isNotEmpty) {
                    Navigator.pop(ctx, true);
                  }
                },
                child: const Text('Guardar')),
          ],
        ),
      ),
    );

    if (ok == true) {
      await ref.read(dbProvider).actualizarDatosProyecto(
        proyectoId: proyecto.id,
        nombre: nombreCtrl.text.trim(),
        cliente: clienteCtrl.text.trim().isEmpty
            ? null
            : clienteCtrl.text.trim(),
        ubicacion: ubicacionCtrl.text.trim().isEmpty
            ? null
            : ubicacionCtrl.text.trim(),
        latitud: lat,
        longitud: lng,
      );
    }
  }

  Future<void> _editarParametros(
      BuildContext context,
      WidgetRef ref,
      Proyecto proyecto,
      ) async {
    final llssCtrl = TextEditingController(
        text: (proyecto.leyesSocialesPorcentaje * 100).toStringAsFixed(0));
    final herrCtrl = TextEditingController(
        text:
        (proyecto.desgasteHerramientasPorcentaje * 100).toStringAsFixed(0));
    final ggCtrl = TextEditingController(
        text: (proyecto.gastosGeneralesPorcentaje * 100).toStringAsFixed(0));
    final utilCtrl = TextEditingController(
        text: (proyecto.utilidadPorcentaje * 100).toStringAsFixed(0));
    final ivaCtrl = TextEditingController(
        text: (proyecto.ivaPorcentaje * 100).toStringAsFixed(0));

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Parámetros de Obra'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _campoPct(llssCtrl, 'Leyes Sociales sobre MO (%)'),
              const SizedBox(height: 8),
              _campoPct(herrCtrl, 'Desgaste Herramientas sobre MO (%)'),
              const SizedBox(height: 8),
              _campoPct(ggCtrl, 'Gastos Generales (%)'),
              const SizedBox(height: 8),
              _campoPct(utilCtrl, 'Utilidad (%)'),
              const SizedBox(height: 8),
              _campoPct(ivaCtrl, 'IVA (%)'),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar')),
        ],
      ),
    );

    if (ok == true) {
      double parsePct(TextEditingController c, double fallback) {
        final v = double.tryParse(c.text.replaceAll(',', '.').trim());
        return v != null ? v / 100.0 : fallback;
      }

      await ref.read(dbProvider).actualizarParametrosProyecto(
        proyectoId: proyecto.id,
        leyesSociales:
        parsePct(llssCtrl, proyecto.leyesSocialesPorcentaje),
        desgasteHerramientas:
        parsePct(herrCtrl, proyecto.desgasteHerramientasPorcentaje),
        gastosGenerales:
        parsePct(ggCtrl, proyecto.gastosGeneralesPorcentaje),
        utilidad: parsePct(utilCtrl, proyecto.utilidadPorcentaje),
        iva: parsePct(ivaCtrl, proyecto.ivaPorcentaje),
      );
    }
  }

  Widget _campoPct(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: '%',
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }
}