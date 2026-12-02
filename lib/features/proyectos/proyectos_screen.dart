import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/engine/calculadora_presupuesto.dart';
import '../../core/providers/app_providers.dart';
import '../../core/sync/supabase_sync_service.dart';
import '../catalogo/catalogo_insumos_screen.dart';
import '../config/nube_sync_screen.dart';
import '../config/perfil_emisor_screen.dart';
import '../reportes/whatsapp_service.dart';
import '../terreno/presupuesto_proyecto_screen.dart';
import '../terreno/selector_mapa_screen.dart';

class ProyectosScreen extends ConsumerStatefulWidget {
  const ProyectosScreen({super.key});

  @override
  ConsumerState<ProyectosScreen> createState() => _ProyectosScreenState();
}

class _ProyectosScreenState extends ConsumerState<ProyectosScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final res = await ref
          .read(configNubeProvider.notifier)
          .autoSincronizarSiCorresponde(ref.read(dbProvider));
      if (res != null && res.partidas > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Catálogo actualizado desde nube: ${res.resumen}'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final proyectosAsync = ref.watch(proyectosProvider);
    final cfgNube = ref.watch(configNubeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.view_in_ar, color: Colors.amber),
            SizedBox(width: 8),
            Text('CUBRIKA', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: cfgNube.estaConfigurado
                ? 'Sincronización Nube (Conectado)'
                : 'Conectar Catálogo en la Nube (Supabase)',
            icon: Icon(
              cfgNube.estaConfigurado
                  ? Icons.cloud_done_outlined
                  : Icons.cloud_off_outlined,
              color: cfgNube.estaConfigurado ? Colors.teal : null,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NubeSyncScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Catálogo Maestro de Precios',
            icon: const Icon(Icons.price_change),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CatalogoInsumosScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Perfil de Cotización (Emisor PDF)',
            icon: const Icon(Icons.badge_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PerfilEmisorScreen()),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (accion) async {
              if (accion == 'backup') {
                await WhatsappService.respaldarBaseDatos(ref.read(dbProvider));
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'backup',
                child: ListTile(
                  leading: Icon(Icons.backup_outlined),
                  title: Text('Respaldar base de datos (.sqlite)'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: proyectosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (proyectos) {
          if (proyectos.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.architecture,
                        size: 64, color: Colors.blueGrey.shade300),
                    const SizedBox(height: 14),
                    const Text(
                      'Sin obras creadas',
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Crea tu primera obra eligiendo si cotizas Solo Materiales, Mano de Obra o Completo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 84),
            itemCount: proyectos.length,
            itemBuilder: (context, index) {
              final p = proyectos[index];
              final fecha = DateFormat('dd/MM/yyyy').format(p.fechaCreacion);
              final tieneMapa = p.latitud != null && p.longitud != null;

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blueGrey.shade800,
                    child: const Icon(Icons.architecture, color: Colors.amber),
                  ),
                  title: Text(
                    p.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [
                          if (p.cliente != null && p.cliente!.isNotEmpty)
                            p.cliente!,
                          if (p.ubicacion != null && p.ubicacion!.isNotEmpty)
                            p.ubicacion!,
                          fecha,
                        ].join(' · '),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Alcance: ${CalculadoraPresupuesto.textoAlcance(p)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.blueGrey.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tieneMapa)
                        IconButton(
                          tooltip: 'Abrir en Google Maps',
                          icon: const Icon(Icons.map, color: Colors.teal),
                          onPressed: () =>
                              _abrirGoogleMaps(p.latitud!, p.longitud!),
                        ),
                      PopupMenuButton<String>(
                        onSelected: (accion) async {
                          if (accion == 'duplicar') {
                            final nuevaId = await ref
                                .read(dbProvider)
                                .duplicarProyecto(p.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Obra duplicada.')),
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PresupuestoProyectoScreen(
                                      proyectoId: nuevaId),
                                ),
                              );
                            }
                          } else if (accion == 'eliminar') {
                            await _confirmarEliminar(
                                context, ref, p.id, p.nombre);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'duplicar',
                            child: ListTile(
                              leading: Icon(Icons.copy),
                              title: Text('Duplicar obra'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'eliminar',
                            child: ListTile(
                              leading:
                              Icon(Icons.delete_outline, color: Colors.red),
                              title: Text('Eliminar',
                                  style: TextStyle(color: Colors.red)),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PresupuestoProyectoScreen(proyectoId: p.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _crearObraDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nueva Obra'),
      ),
    );
  }

  Future<void> _abrirGoogleMaps(double lat, double lng) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _crearObraDialog(BuildContext context, WidgetRef ref) async {
    final nombreCtrl = TextEditingController();
    final clienteCtrl = TextEditingController();
    final ubicacionCtrl = TextEditingController();

    bool incMat = true;
    bool incMo = true;
    bool incEq = true;
    bool incSub = true;
    double ggPct = 0.15;
    double utilPct = 0.10;
    UbicacionSeleccionada? coord;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Nueva Obra / Cotización'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nombreCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Proyecto *',
                    hintText: 'Ej: Instalación Eléctrica y Sanitaria',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: clienteCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Cliente (opcional)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ubicacionCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación / Dirección',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      tooltip: 'Fijar punto en Mapa / GPS',
                      icon: Icon(
                        coord != null ? Icons.location_on : Icons.map_outlined,
                        color: coord != null ? Colors.teal : null,
                      ),
                      onPressed: () async {
                        final res = await Navigator.push<UbicacionSeleccionada>(
                          ctx,
                          MaterialPageRoute(
                            builder: (_) => SelectorMapaScreen(
                              latitudInicial: coord?.latitud,
                              longitudInicial: coord?.longitud,
                            ),
                          ),
                        );
                        if (res != null) {
                          setStateDialog(() {
                            coord = res;
                            if (ubicacionCtrl.text.trim().isEmpty) {
                              ubicacionCtrl.text =
                              'GPS: ${res.textoCoordenadas}';
                            }
                          });
                        }
                      },
                    ),
                  ],
                ),
                if (coord != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Pin guardado: ${coord!.textoCoordenadas}',
                      style: const TextStyle(fontSize: 11, color: Colors.teal),
                    ),
                  ),
                const SizedBox(height: 14),
                const Text(
                  '¿Qué incluye este presupuesto?',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    ActionChip(
                      label: const Text('Solo Materiales',
                          style: TextStyle(fontSize: 11.5)),
                      onPressed: () => setStateDialog(() {
                        incMat = true;
                        incMo = false;
                        incEq = false;
                        incSub = false;
                        ggPct = 0.0;
                        utilPct = 0.0;
                      }),
                    ),
                    ActionChip(
                      label: const Text('Solo Mano de Obra',
                          style: TextStyle(fontSize: 11.5)),
                      onPressed: () => setStateDialog(() {
                        incMat = false;
                        incMo = true;
                        incEq = true;
                        incSub = false;
                        ggPct = 0.15;
                        utilPct = 0.10;
                      }),
                    ),
                    ActionChip(
                      label: const Text('Completo (Mat+MO)',
                          style: TextStyle(fontSize: 11.5)),
                      onPressed: () => setStateDialog(() {
                        incMat = true;
                        incMo = true;
                        incEq = true;
                        incSub = true;
                        ggPct = 0.15;
                        utilPct = 0.10;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  value: incMat,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Materiales'),
                  onChanged: (v) => setStateDialog(() => incMat = v ?? false),
                ),
                CheckboxListTile(
                  value: incMo,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mano de Obra (c/ LL.SS. y Herr.)'),
                  onChanged: (v) => setStateDialog(() {
                    incMo = v ?? false;
                    if (incMo && ggPct == 0 && utilPct == 0) {
                      ggPct = 0.15;
                      utilPct = 0.10;
                    }
                  }),
                ),
                CheckboxListTile(
                  value: incEq,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Equipos'),
                  onChanged: (v) => setStateDialog(() => incEq = v ?? false),
                ),
                CheckboxListTile(
                  value: incSub,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Subcontratos'),
                  onChanged: (v) => setStateDialog(() => incSub = v ?? false),
                ),
                const Text(
                  'Podrás activar o desactivar estas opciones después dentro de la obra.',
                  style: TextStyle(fontSize: 11, color: Colors.black54),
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
              child: const Text('Crear y Cubicar'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      final id = await ref.read(dbProvider).crearProyecto(
        nombre: nombreCtrl.text.trim(),
        cliente: clienteCtrl.text.trim().isEmpty
            ? null
            : clienteCtrl.text.trim(),
        ubicacion: ubicacionCtrl.text.trim().isEmpty
            ? null
            : ubicacionCtrl.text.trim(),
        latitud: coord?.latitud,
        longitud: coord?.longitud,
        incluirMateriales: incMat,
        incluirManoObra: incMo,
        incluirEquipos: incEq,
        incluirSubcontratos: incSub,
        gastosGeneralesPorcentaje: ggPct,
        utilidadPorcentaje: utilPct,
      );
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PresupuestoProyectoScreen(proyectoId: id),
        ),
      );
    }
  }

  Future<void> _confirmarEliminar(
      BuildContext context,
      WidgetRef ref,
      int id,
      String nombre,
      ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar obra'),
        content: Text(
            '¿Seguro que deseas borrar "$nombre" y todas sus cubicaciones?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(dbProvider).eliminarProyecto(id);
    }
  }
}