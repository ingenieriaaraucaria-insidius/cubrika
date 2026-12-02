import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PerfilEmisor {
  final String nombreEmpresa;
  final String rutORegistro;
  final String contacto;
  final String formaPagoDefault;
  final String plazoDefault;
  final int validezDiasDefault;
  final String exclusionesDefault;
  final bool incluirAnexoDefault;

  const PerfilEmisor({
    this.nombreEmpresa = '',
    this.rutORegistro = '',
    this.contacto = '',
    this.formaPagoDefault =
    '50% anticipo al inicio, 25% contra avance, 25% contra entrega final.',
    this.plazoDefault = 'A convenir según programación de obra.',
    this.validezDiasDefault = 15,
    this.exclusionesDefault =
    'No incluye derechos municipales, costos de empalme distribuidora, trámites SEC (TE1) ni ensayos de laboratorio, salvo indicación expresa en itemizado.',
    this.incluirAnexoDefault = true,
  });

  PerfilEmisor copyWith({
    String? nombreEmpresa,
    String? rutORegistro,
    String? contacto,
    String? formaPagoDefault,
    String? plazoDefault,
    int? validezDiasDefault,
    String? exclusionesDefault,
    bool? incluirAnexoDefault,
  }) {
    return PerfilEmisor(
      nombreEmpresa: nombreEmpresa ?? this.nombreEmpresa,
      rutORegistro: rutORegistro ?? this.rutORegistro,
      contacto: contacto ?? this.contacto,
      formaPagoDefault: formaPagoDefault ?? this.formaPagoDefault,
      plazoDefault: plazoDefault ?? this.plazoDefault,
      validezDiasDefault: validezDiasDefault ?? this.validezDiasDefault,
      exclusionesDefault: exclusionesDefault ?? this.exclusionesDefault,
      incluirAnexoDefault: incluirAnexoDefault ?? this.incluirAnexoDefault,
    );
  }

  Map<String, dynamic> toJson() => {
    'nombreEmpresa': nombreEmpresa,
    'rutORegistro': rutORegistro,
    'contacto': contacto,
    'formaPagoDefault': formaPagoDefault,
    'plazoDefault': plazoDefault,
    'validezDiasDefault': validezDiasDefault,
    'exclusionesDefault': exclusionesDefault,
    'incluirAnexoDefault': incluirAnexoDefault,
  };

  factory PerfilEmisor.fromJson(Map<String, dynamic> json) {
    const def = PerfilEmisor();
    return PerfilEmisor(
      nombreEmpresa: (json['nombreEmpresa'] as String?) ?? def.nombreEmpresa,
      rutORegistro: (json['rutORegistro'] as String?) ?? def.rutORegistro,
      contacto: (json['contacto'] as String?) ?? def.contacto,
      formaPagoDefault:
      (json['formaPagoDefault'] as String?) ?? def.formaPagoDefault,
      plazoDefault: (json['plazoDefault'] as String?) ?? def.plazoDefault,
      validezDiasDefault:
      (json['validezDiasDefault'] as int?) ?? def.validezDiasDefault,
      exclusionesDefault:
      (json['exclusionesDefault'] as String?) ?? def.exclusionesDefault,
      incluirAnexoDefault:
      (json['incluirAnexoDefault'] as bool?) ?? def.incluirAnexoDefault,
    );
  }
}

class PerfilEmisorNotifier extends StateNotifier<PerfilEmisor> {
  PerfilEmisorNotifier() : super(const PerfilEmisor()) {
    _cargar();
  }

  Future<File> _archivo() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'cubrika_perfil_emisor.json'));
  }

  Future<void> _cargar() async {
    try {
      final file = await _archivo();
      if (await file.exists()) {
        final contenido = await file.readAsString();
        final data = jsonDecode(contenido) as Map<String, dynamic>;
        state = PerfilEmisor.fromJson(data);
      }
    } catch (_) {
      // Mantiene valores por defecto si el archivo aún no existe o está vacío
    }
  }

  Future<void> guardar(PerfilEmisor nuevo) async {
    state = nuevo;
    final file = await _archivo();
    await file.writeAsString(jsonEncode(nuevo.toJson()), flush: true);
  }
}

final perfilEmisorProvider =
StateNotifierProvider<PerfilEmisorNotifier, PerfilEmisor>((ref) {
  return PerfilEmisorNotifier();
});