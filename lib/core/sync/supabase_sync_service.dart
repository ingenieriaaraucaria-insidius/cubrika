import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../database/app_database.dart';
import 'uf_service.dart';

class ConfigNube {
  final String supabaseUrl;
  final String anonKey;
  final bool autoSyncAlIniciar;
  final bool reajustarPorUf;
  final DateTime? ultimaSincronizacion;
  final double? ultimaUfValor;
  final String? ultimaUfFecha;
  final String? ultimaUfFuente;
  final String? ultimoResumen;

  const ConfigNube({
    this.supabaseUrl = '',
    this.anonKey = '',
    this.autoSyncAlIniciar = true,
    this.reajustarPorUf = true,
    this.ultimaSincronizacion,
    this.ultimaUfValor,
    this.ultimaUfFecha,
    this.ultimaUfFuente,
    this.ultimoResumen,
  });

  bool get estaConfigurado =>
      supabaseUrl.trim().isNotEmpty && anonKey.trim().isNotEmpty;

  String get urlLimpia {
    var u = supabaseUrl.trim();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    if (u.endsWith('/rest/v1')) {
      u = u.substring(0, u.length - '/rest/v1'.length);
    }
    return u;
  }

  ConfigNube copyWith({
    String? supabaseUrl,
    String? anonKey,
    bool? autoSyncAlIniciar,
    bool? reajustarPorUf,
    DateTime? ultimaSincronizacion,
    double? ultimaUfValor,
    String? ultimaUfFecha,
    String? ultimaUfFuente,
    String? ultimoResumen,
  }) {
    return ConfigNube(
      supabaseUrl: supabaseUrl ?? this.supabaseUrl,
      anonKey: anonKey ?? this.anonKey,
      autoSyncAlIniciar: autoSyncAlIniciar ?? this.autoSyncAlIniciar,
      reajustarPorUf: reajustarPorUf ?? this.reajustarPorUf,
      ultimaSincronizacion: ultimaSincronizacion ?? this.ultimaSincronizacion,
      ultimaUfValor: ultimaUfValor ?? this.ultimaUfValor,
      ultimaUfFecha: ultimaUfFecha ?? this.ultimaUfFecha,
      ultimaUfFuente: ultimaUfFuente ?? this.ultimaUfFuente,
      ultimoResumen: ultimoResumen ?? this.ultimoResumen,
    );
  }

  FilaJson toJson() => {
    'supabaseUrl': supabaseUrl,
    'anonKey': anonKey,
    'autoSyncAlIniciar': autoSyncAlIniciar,
    'reajustarPorUf': reajustarPorUf,
    'ultimaSincronizacion': ultimaSincronizacion?.toIso8601String(),
    'ultimaUfValor': ultimaUfValor,
    'ultimaUfFecha': ultimaUfFecha,
    'ultimaUfFuente': ultimaUfFuente,
    'ultimoResumen': ultimoResumen,
  };

  factory ConfigNube.fromJson(FilaJson json) {
    final fechaSync = json['ultimaSincronizacion'] as String?;
    return ConfigNube(
      supabaseUrl: (json['supabaseUrl'] as String?) ?? '',
      anonKey: (json['anonKey'] as String?) ?? '',
      autoSyncAlIniciar: (json['autoSyncAlIniciar'] as bool?) ?? true,
      reajustarPorUf: (json['reajustarPorUf'] as bool?) ?? true,
      ultimaSincronizacion:
      fechaSync != null ? DateTime.tryParse(fechaSync) : null,
      ultimaUfValor: (json['ultimaUfValor'] as num?)?.toDouble(),
      ultimaUfFecha: json['ultimaUfFecha'] as String?,
      ultimaUfFuente: json['ultimaUfFuente'] as String?,
      ultimoResumen: json['ultimoResumen'] as String?,
    );
  }
}

class ResultadoSync {
  final int categorias;
  final int insumos;
  final int insumosReajustadosUf;
  final int partidas;
  final int apuItems;
  final double? ufValor;
  final String? ufFecha;
  final String? ufFuente;

  const ResultadoSync({
    required this.categorias,
    required this.insumos,
    required this.insumosReajustadosUf,
    required this.partidas,
    required this.apuItems,
    this.ufValor,
    this.ufFecha,
    this.ufFuente,
  });

  String get resumen {
    final base = '$partidas partidas · $insumos insumos · $apuItems APU';
    if (ufValor != null && insumosReajustadosUf > 0) {
      return '$base · UF ${UfService.formatoValorUf(ufValor!)} ($insumosReajustadosUf reajustados)';
    }
    return base;
  }
}

class SupabaseSyncService {
  static void _validarUrl(ConfigNube config) {
    if (!config.estaConfigurado) {
      throw Exception('Ingresa Project URL y Anon Key primero.');
    }
    final u = config.urlLimpia;
    if (u.contains('supabase.com/dashboard')) {
      throw Exception(
        'Pegaste la URL del panel web. Usa la Project URL de Data API (formato https://xxxxxxxx.supabase.co).',
      );
    }
    if (!u.startsWith('https://')) {
      throw Exception(
        'La Project URL debe comenzar con https:// (ej: https://xxxxxxxx.supabase.co).',
      );
    }
  }

  static Map<String, String> _headers(String anonKey, {String? range}) {
    final key = anonKey.trim();
    final esJwt = key.startsWith('eyJ');
    return {
      'apikey': key,
      if (esJwt) 'Authorization': 'Bearer $key',
      'Accept': 'application/json',
      'Accept-Profile': 'public',
      if (range != null) 'Range': range,
    };
  }

  /// Descarga todas las filas de una tabla paginando de a 1.000
  static Future<ListaFilas> _fetchAllRows({
    required String baseUrl,
    required String anonKey,
    required String tabla,
    String query = 'select=*',
  }) async {
    const pageSize = 1000;
    int offset = 0;
    final ListaFilas todas = [];

    while (true) {
      final uri = Uri.parse('$baseUrl/rest/v1/$tabla?$query');
      final res = await http
          .get(
        uri,
        headers: _headers(
          anonKey,
          range: '$offset-${offset + pageSize - 1}',
        ),
      )
          .timeout(const Duration(seconds: 25));

      if (res.statusCode == 401 || res.statusCode == 403) {
        throw Exception(
          'Acceso denegado (${res.statusCode}) en "$tabla". Revisa la clave y políticas RLS.\nDetalle: ${res.body}',
        );
      }
      if (res.statusCode == 404) {
        throw Exception(
          'Error 404 en $uri.\nDetalle servidor: ${res.body}',
        );
      }
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception(
          'Error Supabase en "$tabla" (${res.statusCode}): ${res.body}',
        );
      }

      final decoded = jsonDecode(res.body);
      if (decoded is! List) break;

      final ListaFilas lote =
      decoded.map((e) => FilaJson.from(e as Map)).toList();
      todas.addAll(lote);

      if (lote.length < pageSize) break;
      offset += pageSize;
    }

    return todas;
  }

  /// Prueba rápida de conexión sin modificar la base local
  static Future<String> probarConexion(ConfigNube config) async {
    _validarUrl(config);
    final uri = Uri.parse(
      '${config.urlLimpia}/rest/v1/partidas_maestro?select=codigo&limit=1',
    );
    final res = await http
        .get(uri, headers: _headers(config.anonKey))
        .timeout(const Duration(seconds: 15));

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw Exception(
        'Acceso denegado (${res.statusCode}). Revisa la clave y permisos.\nDetalle: ${res.body}',
      );
    }
    if (res.statusCode == 404) {
      throw Exception(
        'Error 404 en $uri.\nDetalle servidor: ${res.body}',
      );
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Error HTTP ${res.statusCode}: ${res.body}');
    }

    return 'Conexión exitosa con Supabase.';
  }

  /// Obtiene la UF real del día con prioridad: 1) API oficial Banco Central -> 2) Supabase -> 3) Caché local
  static Future<DatoUf?> _resolverUfVigente({
    required String baseUrl,
    required String anonKey,
    required ConfigNube config,
  }) async {
    try {
      return await UfService.obtenerUfOficial();
    } catch (_) {
      // Fallback a indicadores_uf en Supabase
    }

    try {
      final ufRows = await _fetchAllRows(
        baseUrl: baseUrl,
        anonKey: anonKey,
        tabla: 'indicadores_uf',
        query: 'select=fecha,valor_uf,fuente&order=fecha.desc&limit=1',
      );
      if (ufRows.isNotEmpty) {
        final val = (ufRows.first['valor_uf'] as num?)?.toDouble();
        final fec = ufRows.first['fecha'] as String?;
        final fnt = ufRows.first['fuente'] as String?;
        if (val != null && val > 10000) {
          return DatoUf(
            valor: val,
            fechaIso: fec ?? '',
            fuente: fnt ?? 'Supabase',
          );
        }
      }
    } catch (_) {
      // Fallback a caché local
    }

    if (config.ultimaUfValor != null && config.ultimaUfValor! > 10000) {
      return DatoUf(
        valor: config.ultimaUfValor!,
        fechaIso: config.ultimaUfFecha ?? '',
        fuente: config.ultimaUfFuente ?? 'Caché local',
      );
    }

    return null;
  }

  /// Descarga catálogo maestro desde Supabase, aplica reajuste UF oficial y guarda en SQLite local
  static Future<ResultadoSync> sincronizarCatalogo({
    required AppDatabase db,
    required ConfigNube config,
  }) async {
    _validarUrl(config);

    final baseUrl = config.urlLimpia;
    final key = config.anonKey;

    final datoUf = await _resolverUfVigente(
      baseUrl: baseUrl,
      anonKey: key,
      config: config,
    );

    final categoriasRemotas = await _fetchAllRows(
      baseUrl: baseUrl,
      anonKey: key,
      tabla: 'categorias',
      query: 'select=codigo,nombre,parent_codigo,icono,orden&order=orden.asc',
    );

    final insumosRemotos = await _fetchAllRows(
      baseUrl: baseUrl,
      anonKey: key,
      tabla: 'insumos',
      query:
      'select=codigo,nombre,tipo,unidad,precio_neto,precio_base_clp,uf_referencia,fuente_precio',
    );

    // Reajuste matemático por UF: Precio_hoy = round(Precio_base * (UF_hoy / UF_ref))
    // Respeta precios de mercado frescos ('WEB_MEDIANA') que vendrán del robot diario
    int reajustadosUf = 0;
    if (config.reajustarPorUf && datoUf != null && datoUf.valor > 10000) {
      for (final ins in insumosRemotos) {
        final fuente = (ins['fuente_precio'] as String?)?.trim() ?? 'MANUAL';
        if (fuente == 'WEB_MEDIANA') continue;

        final precioBase = (ins['precio_base_clp'] as num?)?.toDouble();
        final ufRef = (ins['uf_referencia'] as num?)?.toDouble();

        if (precioBase != null &&
            precioBase > 0 &&
            ufRef != null &&
            ufRef > 10000) {
          final nuevoNeto = (precioBase * (datoUf.valor / ufRef)).round();
          ins['precio_neto'] = nuevoNeto;
          reajustadosUf++;
        }
      }
    }

    final partidasRemotas = await _fetchAllRows(
      baseUrl: baseUrl,
      anonKey: key,
      tabla: 'partidas_maestro',
      query:
      'select=codigo,categoria_codigo,nombre,unidad,descripcion_tecnica,activo&activo=eq.true',
    );

    final apuRemotos = await _fetchAllRows(
      baseUrl: baseUrl,
      anonKey: key,
      tabla: 'apu_maestro',
      query: 'select=partida_codigo,insumo_codigo,rendimiento,perdida_porcentaje',
    );

    final conteo = await db.sincronizarCatalogoRemoto(
      categoriasRemotas: categoriasRemotas,
      insumosRemotos: insumosRemotos,
      partidasRemotas: partidasRemotas,
      apuRemotos: apuRemotos,
    );

    return ResultadoSync(
      categorias: conteo.categorias,
      insumos: conteo.insumos,
      insumosReajustadosUf: reajustadosUf,
      partidas: conteo.partidas,
      apuItems: conteo.apuItems,
      ufValor: datoUf?.valor,
      ufFecha: datoUf?.fechaIso,
      ufFuente: datoUf?.fuente,
    );
  }
}

class ConfigNubeNotifier extends StateNotifier<ConfigNube> {
  late final Future<void> _inicializado;
  bool _autoSyncEjecutado = false;

  ConfigNubeNotifier() : super(const ConfigNube()) {
    _inicializado = _cargar();
  }

  Future<File> _archivo() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'cubrika_nube_config.json'));
  }

  Future<void> _persistir(ConfigNube nuevo) async {
    state = nuevo;
    final file = await _archivo();
    await file.writeAsString(jsonEncode(nuevo.toJson()), flush: true);
  }

  Future<void> _cargar() async {
    try {
      final file = await _archivo();
      if (await file.exists()) {
        final raw = await file.readAsString();
        final data = jsonDecode(raw) as FilaJson;
        state = ConfigNube.fromJson(data);
      }
    } catch (_) {
      // Mantiene configuración vacía si aún no se ha guardado
    }
  }

  Future<void> guardarCredenciales({
    required String supabaseUrl,
    required String anonKey,
    required bool autoSyncAlIniciar,
    required bool reajustarPorUf,
  }) async {
    await _inicializado;
    final nuevo = state.copyWith(
      supabaseUrl: supabaseUrl.trim(),
      anonKey: anonKey.trim(),
      autoSyncAlIniciar: autoSyncAlIniciar,
      reajustarPorUf: reajustarPorUf,
    );
    await _persistir(nuevo);
  }

  /// Actualiza solo la UF oficial del día sin tocar Supabase
  Future<DatoUf> actualizarUfOficial() async {
    await _inicializado;
    final dato = await UfService.obtenerUfOficial();
    final actualizado = state.copyWith(
      ultimaUfValor: dato.valor,
      ultimaUfFecha: dato.fechaIso,
      ultimaUfFuente: dato.fuente,
    );
    await _persistir(actualizado);
    return dato;
  }

  Future<ResultadoSync> sincronizarAhora(AppDatabase db) async {
    await _inicializado;
    final res = await SupabaseSyncService.sincronizarCatalogo(
      db: db,
      config: state,
    );
    final actualizado = state.copyWith(
      ultimaSincronizacion: DateTime.now(),
      ultimaUfValor: res.ufValor ?? state.ultimaUfValor,
      ultimaUfFecha: res.ufFecha ?? state.ultimaUfFecha,
      ultimaUfFuente: res.ufFuente ?? state.ultimaUfFuente,
      ultimoResumen: res.resumen,
    );
    await _persistir(actualizado);
    return res;
  }

  Future<ResultadoSync?> autoSincronizarSiCorresponde(AppDatabase db) async {
    await _inicializado;
    if (_autoSyncEjecutado) return null;
    _autoSyncEjecutado = true;

    if (state.estaConfigurado && state.autoSyncAlIniciar) {
      try {
        return await sincronizarAhora(db);
      } catch (_) {
        // Si falla Supabase, intenta al menos refrescar la UF oficial
      }
    }

    try {
      await actualizarUfOficial();
    } catch (_) {
      // Modo offline silencioso
    }
    return null;
  }
}

final configNubeProvider =
StateNotifierProvider<ConfigNubeNotifier, ConfigNube>((ref) {
  return ConfigNubeNotifier();
});