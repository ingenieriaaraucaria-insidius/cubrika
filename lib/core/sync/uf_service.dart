import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class DatoUf {
  final double valor;
  final String fechaIso;
  final String fuente;

  const DatoUf({
    required this.valor,
    required this.fechaIso,
    required this.fuente,
  });

  String get fechaLegible {
    final dt = DateTime.tryParse(fechaIso);
    if (dt == null) return fechaIso;
    return DateFormat('dd/MM/yyyy').format(dt);
  }
}

class UfService {
  static final _fmtUf = NumberFormat('#,##0.00', 'es_CL');

  /// Formatea el valor de 1 UF en CLP (ej: $41.453,67)
  static String formatoValorUf(double valorUf) {
    return '\$${_fmtUf.format(valorUf)}';
  }

  /// Convierte un monto CLP a UF formateado (ej: 12,45 UF)
  static String formatoMontoEnUf(int montoClp, double valorUf) {
    if (valorUf <= 0) return '';
    final enUf = montoClp / valorUf;
    return '${_fmtUf.format(enUf)} UF';
  }

  static String _extraerFechaIso(String? raw, String fallbackIso) {
    if (raw != null && raw.length >= 10) {
      return raw.substring(0, 10);
    }
    return fallbackIso;
  }

  static DatoUf? _extraerDeSerie({
    required dynamic decoded,
    required String fechaIsoHoy,
    required String fuente,
    required bool exigirFechaExacta,
  }) {
    if (decoded is! Map || decoded['serie'] is! List) return null;
    final serie = decoded['serie'] as List;
    if (serie.isEmpty) return null;

    // Busca primero coincidencia exacta con el día local de Chile
    for (final item in serie) {
      if (item is! Map) continue;
      final fechaItem = _extraerFechaIso(item['fecha'] as String?, '');
      final valor = (item['valor'] as num?)?.toDouble();
      if (fechaItem == fechaIsoHoy && valor != null && valor > 10000) {
        return DatoUf(
          valor: valor,
          fechaIso: fechaItem,
          fuente: fuente,
        );
      }
    }

    if (exigirFechaExacta) return null;

    final primero = serie.first;
    if (primero is Map) {
      final valor = (primero['valor'] as num?)?.toDouble();
      if (valor != null && valor > 10000) {
        return DatoUf(
          valor: valor,
          fechaIso: _extraerFechaIso(primero['fecha'] as String?, fechaIsoHoy),
          fuente: fuente,
        );
      }
    }
    return null;
  }

  static Future<DatoUf?> _consultarEndpoint({
    required String url,
    required String fechaIsoHoy,
    required String fuente,
    required bool exigirFechaExacta,
  }) async {
    try {
      final res = await http
          .get(
        Uri.parse(url),
        headers: const {
          'Accept': 'application/json',
          'User-Agent': 'Cubrika/1.0',
        },
      )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body);
      return _extraerDeSerie(
        decoded: decoded,
        fechaIsoHoy: fechaIsoHoy,
        fuente: fuente,
        exigirFechaExacta: exigirFechaExacta,
      );
    } catch (_) {
      return null;
    }
  }

  /// Obtiene la UF oficial del día local (evita desfases UTC y caídas HTTP 500)
  static Future<DatoUf> obtenerUfOficial() async {
    final hoyLocal = DateTime.now();
    final fechaDdMmYyyy = DateFormat('dd-MM-yyyy').format(hoyLocal);
    final fechaIsoHoy = DateFormat('yyyy-MM-dd').format(hoyLocal);

    // 1. Fuente principal por fecha exacta: findic.cl
    final f1 = await _consultarEndpoint(
      url: 'https://findic.cl/api/uf/$fechaDdMmYyyy',
      fechaIsoHoy: fechaIsoHoy,
      fuente: 'Banco Central (findic.cl)',
      exigirFechaExacta: true,
    );
    if (f1 != null) return f1;

    // 2. Respaldo por fecha exacta: mindicador.cl
    final f2 = await _consultarEndpoint(
      url: 'https://mindicador.cl/api/uf/$fechaDdMmYyyy',
      fechaIsoHoy: fechaIsoHoy,
      fuente: 'Banco Central (mindicador.cl)',
      exigirFechaExacta: true,
    );
    if (f2 != null) return f2;

    // 3. Respaldo último valor publicado en serie: findic.cl
    final f3 = await _consultarEndpoint(
      url: 'https://findic.cl/api/uf',
      fechaIsoHoy: fechaIsoHoy,
      fuente: 'Banco Central (findic.cl)',
      exigirFechaExacta: false,
    );
    if (f3 != null) return f3;

    throw Exception(
      'No se pudo obtener la UF oficial desde las fuentes externas. Se usará el respaldo de Supabase o caché local.',
    );
  }
}