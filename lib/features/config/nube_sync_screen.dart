import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/providers/app_providers.dart';
import '../../core/sync/supabase_sync_service.dart';
import '../../core/sync/uf_service.dart';

class NubeSyncScreen extends ConsumerStatefulWidget {
  const NubeSyncScreen({super.key});

  @override
  ConsumerState<NubeSyncScreen> createState() => _NubeSyncScreenState();
}

class _NubeSyncScreenState extends ConsumerState<NubeSyncScreen> {
  late final TextEditingController _urlCtrl;
  late final TextEditingController _keyCtrl;
  late bool _autoSync;
  late bool _reajustarPorUf;
  bool _ocupado = false;
  String? _mensajeEstado;
  bool _esError = false;

  @override
  void initState() {
    super.initState();
    final cfg = ref.read(configNubeProvider);
    _urlCtrl = TextEditingController(text: cfg.supabaseUrl);
    _keyCtrl = TextEditingController(text: cfg.anonKey);
    _autoSync = cfg.autoSyncAlIniciar;
    _reajustarPorUf = cfg.reajustarPorUf;
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    await ref.read(configNubeProvider.notifier).guardarCredenciales(
      supabaseUrl: _urlCtrl.text,
      anonKey: _keyCtrl.text,
      autoSyncAlIniciar: _autoSync,
      reajustarPorUf: _reajustarPorUf,
    );
  }

  Future<void> _actualizarSoloUf() async {
    setState(() {
      _ocupado = true;
      _mensajeEstado = null;
    });
    try {
      final dato =
      await ref.read(configNubeProvider.notifier).actualizarUfOficial();
      if (!mounted) return;
      setState(() {
        _esError = false;
        _mensajeEstado =
        'UF oficial actualizada: ${UfService.formatoValorUf(dato.valor)} (${dato.fechaLegible}). Pulsa "Sincronizar" para aplicar este valor al catálogo.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _esError = true;
        _mensajeEstado = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _probarConexion() async {
    setState(() {
      _ocupado = true;
      _mensajeEstado = null;
    });
    try {
      await _guardar();
      final cfg = ref.read(configNubeProvider);
      final msg = await SupabaseSyncService.probarConexion(cfg);
      if (!mounted) return;
      setState(() {
        _esError = false;
        _mensajeEstado = msg;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _esError = true;
        _mensajeEstado = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _sincronizarAhora() async {
    setState(() {
      _ocupado = true;
      _mensajeEstado = null;
    });
    try {
      await _guardar();
      final res = await ref
          .read(configNubeProvider.notifier)
          .sincronizarAhora(ref.read(dbProvider));
      if (!mounted) return;
      setState(() {
        _esError = false;
        _mensajeEstado = res.partidas == 0 && res.insumos == 0
            ? 'Conexión OK, pero Supabase todavía no tiene partidas cargadas (0 registros).'
            : 'Sincronización completada: ${res.resumen}.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _esError = true;
        _mensajeEstado = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = ref.watch(configNubeProvider);
    final fechaSync = cfg.ultimaSincronizacion != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(cfg.ultimaSincronizacion!)
        : 'Nunca';

    String fechaUfLegible = '';
    if (cfg.ultimaUfFecha != null && cfg.ultimaUfFecha!.isNotEmpty) {
      final dt = DateTime.tryParse(cfg.ultimaUfFecha!);
      fechaUfLegible =
      dt != null ? DateFormat('dd/MM/yyyy').format(dt) : cfg.ultimaUfFecha!;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nube (Supabase) y Motor UF'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Tarjeta de UF oficial del día
          Card(
            color: Colors.blueGrey.shade900,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'UF OFICIAL DEL DÍA',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cfg.ultimaUfValor != null
                              ? UfService.formatoValorUf(cfg.ultimaUfValor!)
                              : 'Sin consultar',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (fechaUfLegible.isNotEmpty)
                          Text(
                            '$fechaUfLegible · ${cfg.ultimaUfFuente ?? ''}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: _ocupado ? null : _actualizarSoloUf,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('UF Hoy'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Estado de sincronización
          Card(
            color: cfg.estaConfigurado
                ? Colors.teal.shade50
                : Colors.amber.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        cfg.estaConfigurado
                            ? Icons.cloud_done
                            : Icons.cloud_off,
                        color: cfg.estaConfigurado
                            ? Colors.teal.shade800
                            : Colors.amber.shade900,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cfg.estaConfigurado
                            ? 'Conectado a Base Maestra'
                            : 'Sin configurar (Solo catálogo local)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Última sincronización: $fechaSync',
                      style: const TextStyle(fontSize: 12.5)),
                  if (cfg.ultimoResumen != null)
                    Text('Último paquete: ${cfg.ultimoResumen}',
                        style: const TextStyle(fontSize: 12.5)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          const Text(
            'CREDENCIALES SUPABASE (SOLO LECTURA)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _urlCtrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Project URL *',
              hintText: 'https://xxxxxxxx.supabase.co',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _keyCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Anon / Publishable Key *',
              hintText: 'eyJhbGciOi... o sb_publishable_...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            value: _reajustarPorUf,
            contentPadding: EdgeInsets.zero,
            title: const Text('Reajustar precios por UF del día'),
            subtitle: const Text(
              'Calcula Precio base × (UF hoy / UF ref) para Mano de Obra, Equipos, Subcontratos y materiales sin cotización web.',
              style: TextStyle(fontSize: 12),
            ),
            onChanged: (v) => setState(() => _reajustarPorUf = v),
          ),
          SwitchListTile(
            value: _autoSync,
            contentPadding: EdgeInsets.zero,
            title: const Text('Sincronizar automáticamente al abrir la app'),
            subtitle: const Text(
              'Si estás en terreno sin señal, sigue operando 100% offline con SQLite.',
              style: TextStyle(fontSize: 12),
            ),
            onChanged: (v) => setState(() => _autoSync = v),
          ),
          const SizedBox(height: 10),
          if (_mensajeEstado != null)
            Card(
              color: _esError ? Colors.red.shade50 : Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      _esError ? Icons.error_outline : Icons.check_circle,
                      color: _esError ? Colors.red : Colors.green.shade800,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _mensajeEstado!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: _esError
                              ? Colors.red.shade900
                              : Colors.green.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _ocupado ? null : _probarConexion,
                  icon: const Icon(Icons.wifi_tethering),
                  label: const Text('Probar conexión'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _ocupado ? null : _sincronizarAhora,
                  icon: _ocupado
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.cloud_download),
                  label: const Text('Sincronizar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Nota técnica: Las cotizaciones ya creadas mantienen sus precios congelados. Si deseas aplicar la UF de hoy a una obra antigua, entra a la obra → menú ⋮ → "Actualizar precios desde Catálogo".',
            style: TextStyle(fontSize: 11.5, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}