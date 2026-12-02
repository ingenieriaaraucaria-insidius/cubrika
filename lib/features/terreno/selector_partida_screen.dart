import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import 'cubicacion_partida_screen.dart';

class SelectorPartidaScreen extends ConsumerStatefulWidget {
  final Proyecto proyecto;

  const SelectorPartidaScreen({super.key, required this.proyecto});

  @override
  ConsumerState<SelectorPartidaScreen> createState() =>
      _SelectorPartidaScreenState();
}

class _SelectorPartidaScreenState extends ConsumerState<SelectorPartidaScreen> {
  final List<Categoria> _ruta = [];
  String _filtro = '';
  List<PartidaMaestro> _resultadosBusqueda = [];

  int? get _categoriaActualId => _ruta.isEmpty ? null : _ruta.last.id;

  Future<void> _buscar(String texto) async {
    setState(() => _filtro = texto);
    if (texto.trim().isEmpty) {
      setState(() => _resultadosBusqueda = []);
      return;
    }
    final res = await ref.read(dbProvider).buscarPartidasMaestro(texto);
    if (mounted) setState(() => _resultadosBusqueda = res);
  }

  Future<void> _seleccionarPartida(PartidaMaestro partida) async {
    final db = ref.read(dbProvider);
    final nuevaId = await db.agregarPartidaAProyecto(
      proyectoId: widget.proyecto.id,
      partidaMaestroId: partida.id,
    );

    final lista = await db.watchPartidasDeProyecto(widget.proyecto.id).first;
    final creada = lista.firstWhere((e) => e.id == nuevaId);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CubicacionPartidaScreen(
          proyecto: widget.proyecto,
          partida: creada,
        ),
      ),
    );
  }

  Future<void> _crearPartidaRapidaDialog() async {
    final db = ref.read(dbProvider);
    final subcats = await db.obtenerSubcategorias();
    if (!mounted) return;

    final nombreCtrl = TextEditingController();
    final unidadCtrl = TextEditingController(text: 'un');
    final puCtrl = TextEditingController();
    const unidades = ['gl', 'un', 'pto', 'ml', 'm2', 'm3'];
    const tipos = ['MATERIAL', 'MANO_OBRA', 'EQUIPO', 'SUBCONTRATO'];

    bool guardarEnCatalogo = false;
    int? categoriaSeleccionadaId =
    subcats.isNotEmpty ? subcats.first.id : null;
    String tipoManual = 'SUBCONTRATO';

    final crear = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Partida rápida en terreno'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Úsala para ítems fuera de catálogo. Si dejas el P.U. vacío, podrás armar su APU adentro.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nombreCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la partida *',
                    hintText: 'Ej: Retiro de escombros / Aseo final',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: unidades
                      .map((u) => ActionChip(
                    label:
                    Text(u, style: const TextStyle(fontSize: 12)),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => unidadCtrl.text = u,
                  ))
                      .toList(),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: unidadCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Unidad *',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: puCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'P.U. Costo Directo Neto (opcional)',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (subcats.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    value: guardarEnCatalogo,
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Guardar también en Catálogo Maestro',
                      style: TextStyle(fontSize: 13),
                    ),
                    onChanged: (v) =>
                        setStateDialog(() => guardarEnCatalogo = v ?? false),
                  ),
                  if (guardarEnCatalogo) ...[
                    DropdownButtonFormField<int>(
                      initialValue: categoriaSeleccionadaId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Guardar en categoría',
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
                      onChanged: (v) =>
                          setStateDialog(() => categoriaSeleccionadaId = v),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Si ingresaste P.U., clasifícalo como:',
                      style: TextStyle(fontSize: 11.5, color: Colors.black54),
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
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (nombreCtrl.text.trim().isNotEmpty &&
                    unidadCtrl.text.trim().isNotEmpty) {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('Crear y Cubicar'),
            ),
          ],
        ),
      ),
    );

    if (crear == true) {
      final puManual = int.tryParse(puCtrl.text.replaceAll('.', '').trim());
      int nuevaId;

      if (guardarEnCatalogo && categoriaSeleccionadaId != null) {
        final maestroId = await db.guardarPartidaEnCatalogoMaestro(
          categoriaId: categoriaSeleccionadaId!,
          nombre: nombreCtrl.text.trim(),
          unidad: unidadCtrl.text.trim(),
          precioUnitarioManual: puManual,
          tipoManual: tipoManual,
        );
        nuevaId = await db.agregarPartidaAProyecto(
          proyectoId: widget.proyecto.id,
          partidaMaestroId: maestroId,
        );
      } else {
        nuevaId = await db.crearPartidaPersonalizadaEnProyecto(
          proyectoId: widget.proyecto.id,
          nombre: nombreCtrl.text.trim(),
          unidad: unidadCtrl.text.trim(),
          precioUnitarioManual: puManual,
        );
      }

      final lista = await db.watchPartidasDeProyecto(widget.proyecto.id).first;
      final creada = lista.firstWhere((e) => e.id == nuevaId);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => CubicacionPartidaScreen(
            proyecto: widget.proyecto,
            partida: creada,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(dbProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_ruta.isEmpty ? 'Especialidades' : _ruta.last.nombre),
        leading: _ruta.isNotEmpty
            ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _ruta.removeLast()),
        )
            : null,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText:
                'Buscar partida (ej. cobre, pandereta, vereda, radier, ppr)...',
                border: OutlineInputBorder(),
              ),
              onChanged: _buscar,
            ),
          ),
          if (_ruta.isNotEmpty && _filtro.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              color: Colors.grey.shade200,
              child: Text(
                _ruta.map((c) => c.nombre).join('  >  '),
                style:
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          Expanded(
            child: _filtro.trim().isNotEmpty
                ? _buildListaPartidas(_resultadosBusqueda)
                : StreamBuilder<List<Categoria>>(
              stream: db.watchCategoriasPorPadre(_categoriaActualId),
              builder: (context, catSnap) {
                final subcats = catSnap.data ?? [];
                return StreamBuilder<List<PartidaMaestro>>(
                  stream: _categoriaActualId == null
                      ? const Stream.empty()
                      : db.watchPartidasPorCategoria(_categoriaActualId!),
                  builder: (context, partSnap) {
                    final partidas = partSnap.data ?? [];

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 84),
                      children: [
                        ...subcats.map((c) {
                          final (bgColor, fgColor) =
                          _coloresCategoria(c.icono);
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: bgColor,
                                child: Icon(
                                  _iconoCategoria(c.icono),
                                  color: fgColor,
                                ),
                              ),
                              title: Text(
                                c.nombre,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => setState(() => _ruta.add(c)),
                            ),
                          );
                        }),
                        if (partidas.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.fromLTRB(6, 12, 6, 4),
                            child: Text(
                              'PARTIDAS DISPONIBLES',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ),
                          ...partidas.map(_buildCardPartida),
                        ],
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _crearPartidaRapidaDialog,
        icon: const Icon(Icons.flash_on),
        label: const Text('Partida rápida'),
      ),
    );
  }

  Widget _buildListaPartidas(List<PartidaMaestro> partidas) {
    if (partidas.isEmpty) {
      return const Center(
        child: Text(
          'No se encontraron partidas.\nUsa "Partida rápida" abajo para crearla al vuelo.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 84),
      children: partidas.map(_buildCardPartida).toList(),
    );
  }

  Widget _buildCardPartida(PartidaMaestro p) {
    return Card(
      child: ListTile(
        title:
        Text(p.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${p.codigo} · Unidad: ${p.unidad}'),
        trailing: FilledButton.tonal(
          onPressed: () => _seleccionarPartida(p),
          child: const Text('Cubicar'),
        ),
        onTap: () => _seleccionarPartida(p),
      ),
    );
  }

  (Color, Color) _coloresCategoria(String? icono) {
    switch (icono) {
      case 'water_drop':
      case 'plumbing':
      case 'bathtub':
      case 'foundation':
        return (Colors.lightBlue.shade100, Colors.lightBlue.shade900);
      case 'construction':
      case 'terrain':
      case 'grid_on':
      case 'carpenter':
      case 'roofing':
        return (Colors.deepOrange.shade100, Colors.deepOrange.shade900);
      case 'home_repair_service':
      case 'layers':
      case 'grid_view':
      case 'format_paint':
      case 'door':
        return (Colors.teal.shade100, Colors.teal.shade900);
      case 'local_fire_department':
      case 'propane_tank':
        return (Colors.red.shade100, Colors.red.shade900);
      case 'landscape':
      case 'fence':
      case 'add_road':
        return (Colors.green.shade100, Colors.green.shade900);
      default:
        return (Colors.amber.shade100, Colors.amber.shade900);
    }
  }

  IconData _iconoCategoria(String? nombre) {
    switch (nombre) {
      case 'bolt':
        return Icons.bolt;
      case 'linear_scale':
        return Icons.linear_scale;
      case 'cable':
        return Icons.cable;
      case 'electrical_services':
        return Icons.electrical_services;
      case 'developer_board':
        return Icons.developer_board;
      case 'lightbulb':
        return Icons.lightbulb_outline;
      case 'verified':
        return Icons.verified_outlined;
      case 'water_drop':
        return Icons.water_drop;
      case 'plumbing':
        return Icons.plumbing;
      case 'bathtub':
        return Icons.bathtub_outlined;
      case 'foundation':
        return Icons.foundation;
      case 'construction':
        return Icons.construction;
      case 'terrain':
        return Icons.terrain;
      case 'grid_on':
        return Icons.grid_on;
      case 'carpenter':
        return Icons.carpenter;
      case 'roofing':
        return Icons.roofing;
      case 'home_repair_service':
        return Icons.home_repair_service;
      case 'layers':
        return Icons.layers;
      case 'grid_view':
        return Icons.grid_view;
      case 'format_paint':
        return Icons.format_paint;
      case 'door':
        return Icons.meeting_room;
      case 'local_fire_department':
        return Icons.local_fire_department;
      case 'propane_tank':
        return Icons.propane_tank_outlined;
      case 'landscape':
        return Icons.landscape;
      case 'fence':
        return Icons.fence;
      case 'add_road':
        return Icons.add_road;
      default:
        return Icons.folder;
    }
  }
}