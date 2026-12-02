import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/database/app_database.dart';
import '../../core/engine/calculadora_presupuesto.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_formatter.dart';

class CubicacionPartidaScreen extends ConsumerStatefulWidget {
  final Proyecto proyecto;
  final ProyectoPartida partida;

  const CubicacionPartidaScreen({
    super.key,
    required this.proyecto,
    required this.partida,
  });

  @override
  ConsumerState<CubicacionPartidaScreen> createState() =>
      _CubicacionPartidaScreenState();
}

class _CubicacionPartidaScreenState
    extends ConsumerState<CubicacionPartidaScreen> {
  final _sectorCtrl = TextEditingController();
  final _vecesCtrl = TextEditingController(text: '1');
  final _largoCtrl = TextEditingController();
  final _anchoCtrl = TextEditingController();
  final _altoCtrl = TextEditingController();

  bool _esDescuento = false;
  bool _mostrarTodasDimensiones = false;
  String? _fotoTempPath;

  static const _sectoresRapidos = [
    'Living',
    'Cocina',
    'Dormitorio',
    'Baño',
    'Pasillo',
    'Tablero',
    'Exterior',
  ];

  @override
  void dispose() {
    _sectorCtrl.dispose();
    _vecesCtrl.dispose();
    _largoCtrl.dispose();
    _anchoCtrl.dispose();
    _altoCtrl.dispose();
    super.dispose();
  }

  /// Permite decimales con coma o punto y sumas rápidas (ej: 4,2+1,8)
  double? _parseNumero(String raw) {
    final limpio = raw.trim().replaceAll(',', '.');
    if (limpio.isEmpty) return null;
    if (limpio.contains('+')) {
      final partes = limpio.split('+');
      double suma = 0;
      for (final p in partes) {
        final v = double.tryParse(p.trim());
        if (v == null) return null;
        suma += v;
      }
      return suma;
    }
    return double.tryParse(limpio);
  }

  Future<void> _tomarFoto() async {
    final picker = ImagePicker();
    final foto = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (foto != null) {
      setState(() => _fotoTempPath = foto.path);
    }
  }

  Future<void> _guardarMedicion(ProyectoPartida partidaActual) async {
    final sector = _sectorCtrl.text.trim().isEmpty
        ? 'Tramo / Sector'
        : _sectorCtrl.text.trim();
    final veces = _parseNumero(_vecesCtrl.text) ?? 1.0;
    final largo = _parseNumero(_largoCtrl.text);
    final ancho = _parseNumero(_anchoCtrl.text);
    final alto = _parseNumero(_altoCtrl.text);

    if (veces <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa una cantidad válida.')),
      );
      return;
    }

    final unidad = partidaActual.unidad.toLowerCase();
    if (unidad == 'ml' && (largo == null || largo <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa los metros de largo.')),
      );
      return;
    }

    await ref.read(dbProvider).agregarMedicion(
      proyectoPartidaId: partidaActual.id,
      sector: sector,
      veces: veces,
      largo: largo,
      ancho: ancho,
      alto: alto,
      esDescuento: _esDescuento,
      fotoPath: _fotoTempPath,
    );

    _sectorCtrl.clear();
    _vecesCtrl.text = '1';
    _largoCtrl.clear();
    _anchoCtrl.clear();
    _altoCtrl.clear();
    setState(() {
      _esDescuento = false;
      _fotoTempPath = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final modoCliente = ref.watch(modoClienteProvider);
    final proyectoActual =
        ref.watch(proyectoDetalleProvider(widget.proyecto.id)).valueOrNull ??
            widget.proyecto;
    final partidasLista =
        ref.watch(partidasProyectoProvider(widget.proyecto.id)).valueOrNull ??
            [];
    final partidaActual = partidasLista.firstWhere(
          (p) => p.id == widget.partida.id,
      orElse: () => widget.partida,
    );

    final medicionesAsync =
    ref.watch(medicionesPartidaProvider(partidaActual.id));
    final apuAsync = ref.watch(apuPartidaProvider(partidaActual.id));

    final mediciones = medicionesAsync.valueOrNull ?? [];
    final apus = apuAsync.valueOrNull ?? [];

    final cantidadTotal =
    CalculadoraPresupuesto.calcularCantidadPartida(mediciones);
    final desglose = CalculadoraPresupuesto.calcularDesglosePU(
      proyecto: proyectoActual,
      partida: partidaActual,
      apuItems: apus,
    );
    final puCd = desglose.total;

    final factorVenta = 1 +
        proyectoActual.gastosGeneralesPorcentaje +
        proyectoActual.utilidadPorcentaje;
    final puMostrar = modoCliente ? (puCd * factorVenta).round() : puCd;
    final subtotalMostrar = (cantidadTotal * puMostrar).round();

    return DefaultTabController(
      length: modoCliente ? 1 : 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${partidaActual.item}. ${partidaActual.nombre}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          bottom: modoCliente
              ? null
              : const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.straighten), text: 'Cubicación'),
              Tab(icon: Icon(Icons.receipt_long), text: 'APU Partida'),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.blueGrey.shade900,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL CUBICADO',
                        style: TextStyle(
                            color: Colors.grey.shade400, fontSize: 11),
                      ),
                      Text(
                        '${formatoCantidad(cantidadTotal)} ${partidaActual.unidad}',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'P.U. ${modoCliente ? 'Venta' : (partidaActual.precioUnitarioManual != null ? 'Manual' : 'C.D.')}: ${formatoClp(puMostrar)}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        formatoClp(subtotalMostrar),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildTabCubicacion(partidaActual, mediciones),
                  if (!modoCliente)
                    _buildTabApu(proyectoActual, partidaActual, apus, desglose),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabCubicacion(
      ProyectoPartida partidaActual, List<Medicion> mediciones) {
    final unidad = partidaActual.unidad.toLowerCase();
    final pideLargo = _mostrarTodasDimensiones ||
        unidad == 'ml' ||
        unidad == 'm2' ||
        unidad == 'm3';
    final pideAncho =
        _mostrarTodasDimensiones || unidad == 'm2' || unidad == 'm3';
    final pideAlto = _mostrarTodasDimensiones || unidad == 'm3';

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nueva línea de cubicación (NCh 353)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _sectoresRapidos
                      .map((s) => ActionChip(
                    label: Text(s, style: const TextStyle(fontSize: 12)),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      _sectorCtrl.text = s;
                    },
                  ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _sectorCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Sector / Tramo (ej: Living muro norte)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _vecesCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: (unidad == 'un' ||
                              unidad == 'pto' ||
                              unidad == 'gl')
                              ? 'Cantidad (${partidaActual.unidad})'
                              : 'Veces',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    if (pideLargo) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _largoCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Largo (m)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (pideAncho || pideAlto) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (pideAncho)
                        Expanded(
                          child: TextField(
                            controller: _anchoCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Ancho (m)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      if (pideAncho && pideAlto) const SizedBox(width: 8),
                      if (pideAlto)
                        Expanded(
                          child: TextField(
                            controller: _altoCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Alto (m)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('Descuento (-)'),
                      selected: _esDescuento,
                      selectedColor: Colors.red.shade100,
                      onSelected: (v) => setState(() => _esDescuento = v),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('L×A×H'),
                      selected: _mostrarTodasDimensiones,
                      onSelected: (v) =>
                          setState(() => _mostrarTodasDimensiones = v),
                    ),
                    const Spacer(),
                    IconButton.filledTonal(
                      onPressed: _tomarFoto,
                      icon: Icon(
                        _fotoTempPath != null
                            ? Icons.check_circle
                            : Icons.camera_alt,
                        color: _fotoTempPath != null ? Colors.green : null,
                      ),
                      tooltip: 'Foto de respaldo en terreno',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: () => _guardarMedicion(partidaActual),
                    icon: const Icon(Icons.add),
                    label: const Text('AGREGAR A CUBICACIÓN'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Partes cubicadas (${mediciones.length})',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 6),
        if (mediciones.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Sin mediciones aún. Ingresa los tramos o puntos arriba.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          ...mediciones.map((m) {
            final parcial = CalculadoraPresupuesto.calcularParcialMedicion(m);
            final detalle = <String>[];
            detalle.add('${formatoCantidad(m.veces)} veces');
            if (m.largo != null) detalle.add('L ${formatoCantidad(m.largo!)}m');
            if (m.ancho != null) detalle.add('A ${formatoCantidad(m.ancho!)}m');
            if (m.alto != null) detalle.add('H ${formatoCantidad(m.alto!)}m');

            return Card(
              child: ListTile(
                leading: (m.fotoPath != null && File(m.fotoPath!).existsSync())
                    ? GestureDetector(
                  onTap: () => _verFoto(m.fotoPath!),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.file(
                      File(m.fotoPath!),
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                )
                    : CircleAvatar(
                  backgroundColor: m.esDescuento
                      ? Colors.red.shade100
                      : Colors.blueGrey.shade100,
                  child: Icon(
                    m.esDescuento ? Icons.remove : Icons.straighten,
                    color: m.esDescuento
                        ? Colors.red.shade900
                        : Colors.blueGrey.shade900,
                  ),
                ),
                title: Text(m.sector),
                subtitle: Text(detalle.join(' × ')),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${formatoCantidad(parcial)} ${partidaActual.unidad}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: m.esDescuento ? Colors.red : Colors.black87,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () =>
                          ref.read(dbProvider).eliminarMedicion(m.id),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  void _verFoto(String path) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: InteractiveViewer(child: Image.file(File(path))),
      ),
    );
  }

  Widget _buildTabApu(
      Proyecto proyectoActual,
      ProyectoPartida partidaActual,
      List<ProyectoApuItem> apus,
      DesglosePU desglose,
      ) {
    final esManual = partidaActual.precioUnitarioManual != null;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (esManual)
          Card(
            color: Colors.amber.shade50,
            child: ListTile(
              leading: Icon(Icons.lock, color: Colors.amber.shade900),
              title: Text(
                'P.U. Manual fijado: ${formatoClp(partidaActual.precioUnitarioManual!)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'El cálculo automático por insumos está pausado para esta partida.',
              ),
              trailing: TextButton(
                onPressed: () => ref
                    .read(dbProvider)
                    .actualizarPrecioUnitarioManualPartida(
                    partidaActual.id, null),
                child: const Text('Usar APU'),
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    _fijarPuManualDialog(partidaActual, desglose.total),
                icon: const Icon(Icons.edit),
                label: Text(esManual ? 'Cambiar P.U.' : 'Fijar P.U. manual'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => _agregarInsumoApuDialog(partidaActual),
                icon: const Icon(Icons.add),
                label: const Text('Agregar insumo'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () =>
                _guardarEnCatalogoMaestroDialog(partidaActual, apus),
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Guardar esta partida en Catálogo Maestro'),
          ),
        ),
        const SizedBox(height: 10),
        if (apus.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Esta partida no tiene insumos APU cargados.\nUsa "Agregar insumo" o fija un P.U. manual arriba.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          )
        else ...[
          const Text(
            'Toca un insumo para ajustar rendimiento, pérdida o precio solo en esta obra:',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 6),
          ...apus.map((item) {
            final sub = (item.rendimiento *
                (1 + item.perdidaPorcentaje) *
                item.precioNetoCongelado)
                .round();
            final activo = CalculadoraPresupuesto.insumoActivoEnProyecto(
              proyectoActual,
              item.tipo,
            );
            return Card(
              color: activo ? null : Colors.grey.shade200,
              child: ListTile(
                title: Text(
                  item.nombreInsumo,
                  style: TextStyle(
                    color: activo ? null : Colors.grey,
                    decoration: activo ? null : TextDecoration.lineThrough,
                  ),
                ),
                subtitle: Text(
                  activo
                      ? '${item.tipo} · Rend: ${formatoCantidad(item.rendimiento, decimales: 4)} ${item.unidad} · Pérd: ${formatoPorcentaje(item.perdidaPorcentaje)} · PU: ${formatoClp(item.precioNetoCongelado)}'
                      : '${item.tipo} · EXCLUIDO DEL ALCANCE DEL PROYECTO',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activo ? formatoClp(sub) : '\$0',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: activo ? null : Colors.grey,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 20, color: Colors.red),
                      onPressed: () => ref
                          .read(dbProvider)
                          .eliminarApuItemProyecto(item.id),
                    ),
                  ],
                ),
                onTap: () => _editarApuItem(item, partidaActual.unidad),
              ),
            );
          }),
        ],
        const SizedBox(height: 8),
        Card(
          color: Colors.grey.shade100,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alcance activo: ${CalculadoraPresupuesto.textoAlcance(proyectoActual)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 12.5),
                ),
                const SizedBox(height: 4),
                Text('Materiales: ${formatoClp(desglose.materiales)}'),
                Text(
                  'Mano de Obra (incl. ${formatoPorcentaje(proyectoActual.leyesSocialesPorcentaje)} LL.SS. + ${formatoPorcentaje(proyectoActual.desgasteHerramientasPorcentaje)} Herr.): ${formatoClp(desglose.manoObraConCargas)}',
                ),
                if (desglose.equipos > 0)
                  Text('Equipos: ${formatoClp(desglose.equipos)}'),
                if (desglose.subcontratos > 0)
                  Text('Subcontratos: ${formatoClp(desglose.subcontratos)}'),
                const Divider(),
                Text(
                  'P.U. Costo Directo Final: ${formatoClp(desglose.total)} / ${partidaActual.unidad}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _guardarEnCatalogoMaestroDialog(
      ProyectoPartida partidaActual,
      List<ProyectoApuItem> apus,
      ) async {
    final db = ref.read(dbProvider);
    final subcats = await db.obtenerSubcategorias();
    if (!mounted || subcats.isEmpty) return;

    final nombreCtrl = TextEditingController(text: partidaActual.nombre);
    int categoriaId = subcats.first.id;
    String tipoManual = 'SUBCONTRATO';
    const tipos = ['MATERIAL', 'MANO_OBRA', 'EQUIPO', 'SUBCONTRATO'];
    final usaPuManual = partidaActual.precioUnitarioManual != null;

    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Guardar en Catálogo Maestro'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  usaPuManual
                      ? 'Se guardará con su P.U. manual (${formatoClp(partidaActual.precioUnitarioManual!)} / ${partidaActual.unidad}) para reutilizar en futuras obras.'
                      : 'Se guardará con sus ${apus.length} insumos y rendimientos APU actuales para reutilizar en futuras obras.',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nombreCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre en el catálogo *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: categoriaId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Especialidad > Categoría',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: subcats
                      .map((s) => DropdownMenuItem<int>(
                    value: s.id,
                    child: Text(
                      s.etiqueta,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setStateDialog(() => categoriaId = v);
                  },
                ),
                if (usaPuManual) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Clasificación del P.U. manual:',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: tipos
                        .map((t) => ChoiceChip(
                      label: Text(t,
                          style: const TextStyle(fontSize: 10.5)),
                      visualDensity: VisualDensity.compact,
                      selected: tipoManual == t,
                      onSelected: (_) =>
                          setStateDialog(() => tipoManual = t),
                    ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              onPressed: () {
                if (nombreCtrl.text.trim().isNotEmpty) {
                  Navigator.pop(ctx, true);
                }
              },
              icon: const Icon(Icons.save),
              label: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (guardar == true) {
      await db.guardarPartidaEnCatalogoMaestro(
        categoriaId: categoriaId,
        nombre: nombreCtrl.text.trim(),
        unidad: partidaActual.unidad,
        apuItems: apus,
        precioUnitarioManual: partidaActual.precioUnitarioManual,
        tipoManual: tipoManual,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Partida guardada en tu Catálogo Maestro.'),
        ),
      );
    }
  }

  Future<void> _fijarPuManualDialog(
      ProyectoPartida partidaActual, int puActual) async {
    final ctrl = TextEditingController(text: puActual.toString());
    final nuevoPu = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Fijar P.U. Costo Directo'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'P.U. Neto por ${partidaActual.unidad}',
            prefixText: '\$ ',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final val = int.tryParse(ctrl.text.replaceAll('.', '').trim());
              if (val != null && val >= 0) Navigator.pop(ctx, val);
            },
            child: const Text('Fijar'),
          ),
        ],
      ),
    );

    if (nuevoPu != null) {
      await ref
          .read(dbProvider)
          .actualizarPrecioUnitarioManualPartida(partidaActual.id, nuevoPu);
    }
  }

  Future<void> _agregarInsumoApuDialog(ProyectoPartida partidaActual) async {
    final insumosCatalogo = await ref.read(dbProvider).watchInsumos().first;
    if (!mounted) return;

    final seleccionado = await showModalBottomSheet<Insumo?>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (ctx, scrollCtrl) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Elige un insumo del Catálogo Maestro',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                itemCount: insumosCatalogo.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final ins = insumosCatalogo[i];
                  return ListTile(
                    title: Text(ins.nombre),
                    subtitle: Text('${ins.tipo} · ${ins.unidad}'),
                    trailing: Text(
                      formatoClp(ins.precioNeto),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () => Navigator.pop(ctx, ins),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (seleccionado == null || !mounted) return;

    final rendCtrl = TextEditingController(text: '1.0');
    final perdCtrl = TextEditingController(text: '5');

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(seleccionado.nombre),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: rendCtrl,
              autofocus: true,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText:
                'Rendimiento (${seleccionado.unidad} por ${partidaActual.unidad})',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: perdCtrl,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Pérdida (%)',
                suffixText: '%',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Agregar')),
        ],
      ),
    );

    if (confirmar == true) {
      final rend =
          double.tryParse(rendCtrl.text.replaceAll(',', '.').trim()) ?? 1.0;
      final perd =
          double.tryParse(perdCtrl.text.replaceAll(',', '.').trim()) ?? 0.0;

      await ref.read(dbProvider).agregarInsumoAProyectoPartida(
        proyectoPartidaId: partidaActual.id,
        insumoOriginalId: seleccionado.id,
        nombreInsumo: seleccionado.nombre,
        tipo: seleccionado.tipo,
        unidad: seleccionado.unidad,
        precioNeto: seleccionado.precioNeto,
        rendimiento: rend,
        perdidaPorcentaje: perd / 100.0,
      );
    }
  }

  Future<void> _editarApuItem(ProyectoApuItem item, String unidadPartida) async {
    final precioCtrl =
    TextEditingController(text: item.precioNetoCongelado.toString());
    final rendCtrl = TextEditingController(text: item.rendimiento.toString());
    final perdCtrl = TextEditingController(
        text: (item.perdidaPorcentaje * 100).toStringAsFixed(1));

    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.nombreInsumo),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: precioCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio Neto CLP',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: rendCtrl,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Rendimiento (${item.unidad} por $unidadPartida)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: perdCtrl,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Pérdida (%)',
                  suffixText: '%',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Aplicar')),
        ],
      ),
    );

    if (guardar == true) {
      final precio =
          int.tryParse(precioCtrl.text.replaceAll('.', '').trim()) ??
              item.precioNetoCongelado;
      final rend = double.tryParse(rendCtrl.text.replaceAll(',', '.').trim()) ??
          item.rendimiento;
      final perdPct =
          double.tryParse(perdCtrl.text.replaceAll(',', '.').trim()) ??
              (item.perdidaPorcentaje * 100);

      await ref.read(dbProvider).actualizarApuItemProyecto(
        apuItemId: item.id,
        precioNeto: precio,
        rendimiento: rend,
        perdidaPorcentaje: perdPct / 100.0,
      );
    }
  }
}