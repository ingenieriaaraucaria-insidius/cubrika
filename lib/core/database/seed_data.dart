import 'package:drift/drift.dart';
import 'app_database.dart';

/// Carga de forma idempotente el catálogo base (Eléctricas RIC + Sanitarias RIDAA).
/// Si un insumo o partida ya existe por código, lo respeta sin sobrescribir tus precios editados.
Future<void> poblarCatalogoInicial(AppDatabase db) async {
  Future<int> ensureCategoria(
      String nombre, {
        int? parentId,
        String? icono,
      }) async {
    final q = db.select(db.categorias)..where((t) => t.nombre.equals(nombre));
    if (parentId == null) {
      q.where((t) => t.parentId.isNull());
    } else {
      q.where((t) => t.parentId.equals(parentId));
    }
    final existente = await q.getSingleOrNull();
    if (existente != null) return existente.id;

    return db.into(db.categorias).insert(
      CategoriasCompanion.insert(
        nombre: nombre,
        parentId: Value(parentId),
        icono: Value(icono),
      ),
    );
  }

  Future<int> ensureInsumo(
      String codigo,
      String nombre,
      String tipo,
      String unidad,
      int precioNeto,
      ) async {
    final existente = await (db.select(db.insumos)
      ..where((t) => t.codigo.equals(codigo)))
        .getSingleOrNull();
    if (existente != null) return existente.id;

    return db.into(db.insumos).insert(
      InsumosCompanion.insert(
        codigo: codigo,
        nombre: nombre,
        tipo: tipo,
        unidad: unidad,
        precioNeto: precioNeto,
      ),
    );
  }

  Future<void> ensurePartida({
    required int categoriaId,
    required String codigo,
    required String nombre,
    required String unidad,
    required String descripcion,
    required List<(int insumoId, double rendimiento, double perdida)> apu,
  }) async {
    final existente = await (db.select(db.partidasMaestro)
      ..where((t) => t.codigo.equals(codigo)))
        .getSingleOrNull();
    if (existente != null) return;

    final pId = await db.into(db.partidasMaestro).insert(
      PartidasMaestroCompanion.insert(
        categoriaId: categoriaId,
        codigo: codigo,
        nombre: nombre,
        unidad: unidad,
        descripcionTecnica: Value(descripcion),
      ),
    );
    for (final item in apu) {
      await db.into(db.apuMaestro).insert(
        ApuMaestroCompanion.insert(
          partidaId: pId,
          insumoId: item.$1,
          rendimiento: item.$2,
          perdidaPorcentaje: Value(item.$3),
        ),
      );
    }
  }

  // ========================================================
  // ESPECIALIDAD 1: OBRAS ELÉCTRICAS (PLIEGOS RIC / SEC)
  // ========================================================

  final catElectrica =
  await ensureCategoria('Obras Eléctricas (RIC)', icono: 'bolt');

  final catCanalizaciones = await ensureCategoria(
    'Canalizaciones',
    parentId: catElectrica,
    icono: 'linear_scale',
  );
  final catConductores = await ensureCategoria(
    'Conductores y Alambrado',
    parentId: catElectrica,
    icono: 'cable',
  );
  final catCentros = await ensureCategoria(
    'Centros y Artefactos',
    parentId: catElectrica,
    icono: 'electrical_services',
  );
  final catLuminarias = await ensureCategoria(
    'Luminarias',
    parentId: catElectrica,
    icono: 'lightbulb',
  );
  final catTableros = await ensureCategoria(
    'Tableros, Empalme y Puesta a Tierra',
    parentId: catElectrica,
    icono: 'developer_board',
  );
  final catCorrientesYSec = await ensureCategoria(
    'Corrientes Débiles y Certificación SEC',
    parentId: catElectrica,
    icono: 'verified',
  );

  // Insumos Eléctricos
  final moMaestro = await ensureInsumo(
    'MO-ELE-01',
    'Maestro Eléctrico 1ª',
    'MANO_OBRA',
    'HD',
    48000,
  );
  final moAyudante = await ensureInsumo(
    'MO-ELE-02',
    'Ayudante Eléctrico',
    'MANO_OBRA',
    'HD',
    32000,
  );

  final matPvc20 = await ensureInsumo(
    'MAT-PVC-20',
    'Tubo PVC Conduit Ø20 mm (tira 3 m)',
    'MATERIAL',
    'tira 3m',
    1450,
  );
  final matPvc25 = await ensureInsumo(
    'MAT-PVC-25',
    'Tubo PVC Conduit Ø25 mm (tira 3 m)',
    'MATERIAL',
    'tira 3m',
    2150,
  );
  final matPvc32 = await ensureInsumo(
    'MAT-PVC-32',
    'Tubo PVC Conduit Ø32 mm (tira 3 m)',
    'MATERIAL',
    'tira 3m',
    3600,
  );
  final matAdhesivoPvc = await ensureInsumo(
    'MAT-ADH-PVC',
    'Adhesivo PVC + coplas/curvas (prorrateo ml)',
    'MATERIAL',
    'gl',
    80,
  );
  final matCintaPel = await ensureInsumo(
    'MAT-CIN-PEL',
    'Cinta señalización peligro eléctrico subterráneo',
    'MATERIAL',
    'ml',
    120,
  );
  final matArena = await ensureInsumo(
    'MAT-ARE-CAM',
    'Arena fina para cama y protección de ductos',
    'MATERIAL',
    'm3',
    22000,
  );
  final matEmt20 = await ensureInsumo(
    'MAT-EMT-20',
    'Tubo acero galvanizado EMT Ø20 mm (tira 3 m)',
    'MATERIAL',
    'tira 3m',
    4800,
  );
  final matCoplaEmt20 = await ensureInsumo(
    'MAT-COP-EMT20',
    'Copla / conector EMT Ø20 mm',
    'MATERIAL',
    'un',
    550,
  );
  final matAbrazadera20 = await ensureInsumo(
    'MAT-ABR-20',
    'Abrazadera Caddy Ø20 mm + tarugo + tornillo',
    'MATERIAL',
    'un',
    250,
  );

  final matEva15 = await ensureInsumo(
    'MAT-EVA-15',
    'Conductor EVA libre de halógenos 1,5 mm²',
    'MATERIAL',
    'ml',
    230,
  );
  final matEva25 = await ensureInsumo(
    'MAT-EVA-25',
    'Conductor EVA libre de halógenos 2,5 mm²',
    'MATERIAL',
    'ml',
    370,
  );
  final matEva40 = await ensureInsumo(
    'MAT-EVA-40',
    'Conductor EVA libre de halógenos 4,0 mm²',
    'MATERIAL',
    'ml',
    600,
  );
  final matRvk3x6 = await ensureInsumo(
    'MAT-RVK-3X6',
    'Cable subterráneo RV-K / XTU 3x6,0 mm²',
    'MATERIAL',
    'ml',
    2950,
  );

  final matCajaChuqui = await ensureInsumo(
    'MAT-CAJ-503',
    'Caja embutida PVC tipo Chuqui 503',
    'MATERIAL',
    'un',
    650,
  );
  final matInterruptor912 = await ensureInsumo(
    'MAT-INT-912',
    'Interruptor 9/12 armado con placa',
    'MATERIAL',
    'un',
    4500,
  );
  final matInterruptor915 = await ensureInsumo(
    'MAT-INT-915',
    'Interruptor doble 9/15 armado con placa',
    'MATERIAL',
    'un',
    5600,
  );
  final matInterruptor924 = await ensureInsumo(
    'MAT-INT-924',
    'Interruptor combinación/escala 9/24 armado con placa',
    'MATERIAL',
    'un',
    5400,
  );
  final matEnchufeDoble = await ensureInsumo(
    'MAT-ENC-DOB',
    'Enchufe hembra doble 10A/16A armado con placa',
    'MATERIAL',
    'un',
    5800,
  );
  final matEnchufeIp55 = await ensureInsumo(
    'MAT-ENC-IP55',
    'Enchufe doble sobrepuesto estanco IP55/IP65',
    'MATERIAL',
    'un',
    9500,
  );
  final matConector = await ensureInsumo(
    'MAT-CON-3V',
    'Conector rápido / cónico aislado',
    'MATERIAL',
    'un',
    380,
  );
  final matCinta = await ensureInsumo(
    'MAT-CIN-PVC',
    'Cinta aisladora PVC profesional (rollo)',
    'MATERIAL',
    'un',
    1200,
  );

  final matPanelLed18 = await ensureInsumo(
    'MAT-LED-18W',
    'Panel / Plafón LED 18W certificado SEC',
    'MATERIAL',
    'un',
    6500,
  );
  final matFocoLed50 = await ensureInsumo(
    'MAT-FOC-50W',
    'Foco proyector LED 50W exterior IP65',
    'MATERIAL',
    'un',
    11500,
  );

  final matCajaTda12 = await ensureInsumo(
    'MAT-TDA-12',
    'Caja TDA embutida/sobrepuesta 12 módulos',
    'MATERIAL',
    'un',
    24000,
  );
  final matCajaTda24 = await ensureInsumo(
    'MAT-TDA-24',
    'Caja TDA embutida/sobrepuesta 24 módulos',
    'MATERIAL',
    'un',
    45000,
  );
  final matAut16 = await ensureInsumo(
    'MAT-AUT-16',
    'Interruptor automático 1x10A / 1x16A curva C 6kA',
    'MATERIAL',
    'un',
    5200,
  );
  final matAut32 = await ensureInsumo(
    'MAT-AUT-32',
    'Disyuntor / Automático empalme 1x25A / 1x32A 6kA',
    'MATERIAL',
    'un',
    7500,
  );
  final matDif25 = await ensureInsumo(
    'MAT-DIF-25',
    'Protector diferencial 2x25A 30mA',
    'MATERIAL',
    'un',
    22000,
  );
  final matCajaEmpalme = await ensureInsumo(
    'MAT-CAJ-EMP',
    'Caja de empalme monofásico normalizada con chapa',
    'MATERIAL',
    'un',
    38000,
  );
  final matBarraPat = await ensureInsumo(
    'MAT-PAT-BAR',
    'Barra Copperweld 5/8" x 1,5 m',
    'MATERIAL',
    'un',
    14500,
  );
  final matPrensaPat = await ensureInsumo(
    'MAT-PAT-PRE',
    'Prensa de bronce 5/8" para puesta a tierra',
    'MATERIAL',
    'un',
    2800,
  );
  final matCamarillaPat = await ensureInsumo(
    'MAT-PAT-CAM',
    'Camarilla registro puesta a tierra',
    'MATERIAL',
    'un',
    12000,
  );

  final matUtpCat6 = await ensureInsumo(
    'MAT-UTP-C6',
    'Cable de red UTP Categoría 6',
    'MATERIAL',
    'ml',
    320,
  );
  final matModuloRj45 = await ensureInsumo(
    'MAT-MOD-RJ45',
    'Módulo hembra RJ45 Cat 6 + placa + caja',
    'MATERIAL',
    'un',
    6200,
  );
  final subTelurometro = await ensureInsumo(
    'SUB-TELUR',
    'Medición de puesta a tierra con telurómetro calibrado e informe',
    'SUBCONTRATO',
    'gl',
    65000,
  );
  final subTe1 = await ensureInsumo(
    'SUB-TE1',
    'Tramitación SEC (TE1), planos As-Built y firma instalador autorizado',
    'SUBCONTRATO',
    'gl',
    180000,
  );

  // Partidas Eléctricas (24)
  await ensurePartida(
    categoriaId: catCanalizaciones,
    codigo: 'ELE-CAN-01',
    nombre: 'Canalización PVC Conduit Ø20 mm (tabique/losa, sin picado)',
    unidad: 'ml',
    descripcion:
    'Suministro e instalación de ducto PVC Conduit Ø20 mm en tabiquería o losa sin picado según RIC N°04.',
    apu: [
      (matPvc20, 0.3333, 0.05),
      (matAdhesivoPvc, 1.0, 0.0),
      (moMaestro, 0.016, 0.0),
      (moAyudante, 0.016, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCanalizaciones,
    codigo: 'ELE-CAN-02',
    nombre: 'Canalización PVC Conduit Ø20 mm (embutida c/ picado albañilería)',
    unidad: 'ml',
    descripcion:
    'Picado de regata en albañilería, suministro e instalación de ducto PVC Conduit Ø20 mm según RIC N°04.',
    apu: [
      (matPvc20, 0.3333, 0.05),
      (matAdhesivoPvc, 1.0, 0.0),
      (moMaestro, 0.040, 0.0),
      (moAyudante, 0.040, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCanalizaciones,
    codigo: 'ELE-CAN-03',
    nombre: 'Canalización PVC Conduit Ø25 mm (tabique/losa, sin picado)',
    unidad: 'ml',
    descripcion:
    'Suministro e instalación de ducto PVC Conduit Ø25 mm para alimentadores o circuitos múltiples.',
    apu: [
      (matPvc25, 0.3333, 0.05),
      (matAdhesivoPvc, 1.2, 0.0),
      (moMaestro, 0.020, 0.0),
      (moAyudante, 0.020, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCanalizaciones,
    codigo: 'ELE-CAN-04',
    nombre: 'Canalización a la vista EMT Ø20 mm',
    unidad: 'ml',
    descripcion:
    'Ducto metálico EMT Ø20 mm fijado a la vista con abrazaderas cada 1,0 m según RIC N°04.',
    apu: [
      (matEmt20, 0.3333, 0.05),
      (matCoplaEmt20, 0.4, 0.05),
      (matAbrazadera20, 1.1, 0.05),
      (moMaestro, 0.025, 0.0),
      (moAyudante, 0.025, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCanalizaciones,
    codigo: 'ELE-CAN-05',
    nombre:
    'Canalización subterránea PVC Ø32 mm (excavación + cama arena + cinta)',
    unidad: 'ml',
    descripcion:
    'Excavación manual 0,30x0,60 m, cama de arena, ducto PVC Conduit Ø32 mm, cinta peligro y relleno según RIC N°04.',
    apu: [
      (matPvc32, 0.3333, 0.05),
      (matAdhesivoPvc, 1.5, 0.0),
      (matCintaPel, 1.0, 0.05),
      (matArena, 0.045, 0.10),
      (moMaestro, 0.025, 0.0),
      (moAyudante, 0.060, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catConductores,
    codigo: 'ELE-CON-00',
    nombre: 'Conductor unifilar EVA 2,5 mm² (1 hebra)',
    unidad: 'ml',
    descripcion:
    'Suministro y tendido de 1 hebra de conductor EVA libre de halógenos 2,5 mm² en ducto existente.',
    apu: [
      (matEva25, 1.0, 0.05),
      (moMaestro, 0.0025, 0.0),
      (moAyudante, 0.0025, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catConductores,
    codigo: 'ELE-CON-01',
    nombre: 'Alambrado circuito alumbrado EVA 3x1,5 mm² (F+N+T)',
    unidad: 'ml',
    descripcion:
    'Cableado trifilar (Fase, Neutro, Tierra) en conductor libre de halógenos EVA 1,5 mm² según RIC N°04.',
    apu: [
      (matEva15, 3.0, 0.05),
      (moMaestro, 0.006, 0.0),
      (moAyudante, 0.006, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catConductores,
    codigo: 'ELE-CON-02',
    nombre: 'Alambrado circuito enchufes EVA 3x2,5 mm² (F+N+T)',
    unidad: 'ml',
    descripcion:
    'Cableado trifilar (Fase, Neutro, Tierra) en conductor libre de halógenos EVA 2,5 mm² según RIC N°04.',
    apu: [
      (matEva25, 3.0, 0.05),
      (moMaestro, 0.007, 0.0),
      (moAyudante, 0.007, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catConductores,
    codigo: 'ELE-CON-03',
    nombre: 'Alimentador monofásico EVA 3x4,0 mm² (F+N+T)',
    unidad: 'ml',
    descripcion:
    'Tendido de alimentador monofásico 3x4,0 mm² EVA libre de halógenos.',
    apu: [
      (matEva40, 3.0, 0.05),
      (moMaestro, 0.010, 0.0),
      (moAyudante, 0.010, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catConductores,
    codigo: 'ELE-CON-04',
    nombre: 'Alimentador subterráneo RV-K / XTU 3x6,0 mm²',
    unidad: 'ml',
    descripcion:
    'Suministro y tendido de cable multiconductor subterráneo RV-K / XTU 3x6,0 mm² en ducto según RIC N°04.',
    apu: [
      (matRvk3x6, 1.0, 0.05),
      (moMaestro, 0.012, 0.0),
      (moAyudante, 0.012, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCentros,
    codigo: 'ELE-CEN-01',
    nombre: 'Centro alumbrado 9/12 (caja + interruptor simple + conexiones)',
    unidad: 'pto',
    descripcion:
    'Instalación de caja embutida, interruptor 9/12, conexiones y pruebas (sin canalización ni cableado troncal).',
    apu: [
      (matCajaChuqui, 1.0, 0.05),
      (matInterruptor912, 1.0, 0.0),
      (matConector, 3.0, 0.05),
      (matCinta, 0.1, 0.0),
      (moMaestro, 0.06, 0.0),
      (moAyudante, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCentros,
    codigo: 'ELE-CEN-02',
    nombre: 'Centro enchufe doble 10A/16A (caja + módulo + conexiones)',
    unidad: 'pto',
    descripcion:
    'Instalación de caja embutida, módulo enchufe doble con tierra de protección y placa (RIC N°10).',
    apu: [
      (matCajaChuqui, 1.0, 0.05),
      (matEnchufeDoble, 1.0, 0.0),
      (matConector, 3.0, 0.05),
      (matCinta, 0.1, 0.0),
      (moMaestro, 0.06, 0.0),
      (moAyudante, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCentros,
    codigo: 'ELE-CEN-03',
    nombre: 'Centro interruptor doble 9/15 (caja + módulo + conexiones)',
    unidad: 'pto',
    descripcion:
    'Instalación de caja embutida, interruptor doble 9/15 con placa y conexiones.',
    apu: [
      (matCajaChuqui, 1.0, 0.05),
      (matInterruptor915, 1.0, 0.0),
      (matConector, 3.0, 0.05),
      (matCinta, 0.1, 0.0),
      (moMaestro, 0.065, 0.0),
      (moAyudante, 0.065, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCentros,
    codigo: 'ELE-CEN-04',
    nombre: 'Centro interruptor escala 9/24 (caja + módulo + conexiones)',
    unidad: 'pto',
    descripcion:
    'Instalación de caja embutida, interruptor de combinación/escala 9/24 con placa y conexiones.',
    apu: [
      (matCajaChuqui, 1.0, 0.05),
      (matInterruptor924, 1.0, 0.0),
      (matConector, 3.0, 0.05),
      (matCinta, 0.1, 0.0),
      (moMaestro, 0.065, 0.0),
      (moAyudante, 0.065, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCentros,
    codigo: 'ELE-CEN-05',
    nombre: 'Centro enchufe exterior estanco IP55/IP65',
    unidad: 'pto',
    descripcion:
    'Suministro e instalación de enchufe doble estanco sobrepuesto IP55/IP65 para intemperie o zonas húmedas.',
    apu: [
      (matEnchufeIp55, 1.0, 0.0),
      (matConector, 3.0, 0.05),
      (matCinta, 0.1, 0.0),
      (moMaestro, 0.07, 0.0),
      (moAyudante, 0.07, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catLuminarias,
    codigo: 'ELE-LUM-01',
    nombre: 'Suministro e instalación Panel / Plafón LED 18W interior',
    unidad: 'un',
    descripcion:
    'Montaje, conexión y prueba de luminaria LED 18W certificada SEC.',
    apu: [
      (matPanelLed18, 1.0, 0.0),
      (matConector, 2.0, 0.05),
      (moMaestro, 0.06, 0.0),
      (moAyudante, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catLuminarias,
    codigo: 'ELE-LUM-02',
    nombre: 'Suministro e instalación Foco Proyector LED 50W exterior IP65',
    unidad: 'un',
    descripcion:
    'Montaje en muro/alero, sellado y conexión de foco proyector LED 50W exterior IP65.',
    apu: [
      (matFocoLed50, 1.0, 0.0),
      (matConector, 3.0, 0.05),
      (matCinta, 0.1, 0.0),
      (moMaestro, 0.08, 0.0),
      (moAyudante, 0.08, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catTableros,
    codigo: 'ELE-TAB-01',
    nombre: 'TDA 12 módulos armado (1 Gral + 1 Dif + 4 Aut)',
    unidad: 'un',
    descripcion:
    'Suministro, armado, rotulado y montaje de Tablero de Distribución de Alumbrado según RIC N°02.',
    apu: [
      (matCajaTda12, 1.0, 0.0),
      (matAut16, 5.0, 0.0),
      (matDif25, 1.0, 0.0),
      (matEva40, 6.0, 0.10),
      (matCinta, 0.5, 0.0),
      (moMaestro, 0.50, 0.0),
      (moAyudante, 0.50, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catTableros,
    codigo: 'ELE-TAB-02',
    nombre: 'TDA 24 módulos armado (1 Gral + 2 Dif + 8 Aut)',
    unidad: 'un',
    descripcion:
    'Suministro, armado, peinado, rotulado y montaje de Tablero de Distribución 24 módulos según RIC N°02.',
    apu: [
      (matCajaTda24, 1.0, 0.0),
      (matAut16, 9.0, 0.0),
      (matDif25, 2.0, 0.0),
      (matEva40, 10.0, 0.10),
      (matCinta, 1.0, 0.0),
      (moMaestro, 0.85, 0.0),
      (moAyudante, 0.85, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catTableros,
    codigo: 'ELE-PAT-01',
    nombre: 'Puesta a tierra barra Copperweld 5/8" x 1,5 m con registro',
    unidad: 'un',
    descripcion:
    'Hincado de barra Copperweld 5/8"x1,5 m, prensa de bronce, camarilla de registro y chicote a tablero según RIC N°06.',
    apu: [
      (matBarraPat, 1.0, 0.0),
      (matPrensaPat, 1.0, 0.0),
      (matCamarillaPat, 1.0, 0.0),
      (matEva40, 5.0, 0.05),
      (moMaestro, 0.35, 0.0),
      (moAyudante, 0.35, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catTableros,
    codigo: 'ELE-EMP-01',
    nombre: 'Caja empalme monofásico + bajada EMT (sin derechos distribuidora)',
    unidad: 'un',
    descripcion:
    'Montaje de caja normalizada de empalme monofásico, disyuntor y bajada EMT según RIC N°01 (no incluye cobro empresa distribuidora).',
    apu: [
      (matCajaEmpalme, 1.0, 0.0),
      (matAut32, 1.0, 0.0),
      (matEmt20, 2.0, 0.0),
      (moMaestro, 0.50, 0.0),
      (moAyudante, 0.50, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCorrientesYSec,
    codigo: 'ELE-CD-01',
    nombre: 'Punto de red datos UTP Cat 6 (hasta 15 m + RJ45 + placa)',
    unidad: 'pto',
    descripcion:
    'Cableado UTP Cat 6 en ducto existente, terminación en módulo hembra RJ45, placa y prueba de continuidad.',
    apu: [
      (matUtpCat6, 15.0, 0.05),
      (matModuloRj45, 1.0, 0.0),
      (moMaestro, 0.08, 0.0),
      (moAyudante, 0.08, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCorrientesYSec,
    codigo: 'ELE-SEC-01',
    nombre: 'Medición de resistencia puesta a tierra (telurómetro) + informe',
    unidad: 'gl',
    descripcion:
    'Medición en terreno de resistencia de malla o barra de puesta a tierra con instrumento calibrado e informe según RIC N°06.',
    apu: [
      (subTelurometro, 1.0, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCorrientesYSec,
    codigo: 'ELE-SEC-02',
    nombre: 'Declaración y Certificación Instalación Eléctrica SEC (TE1)',
    unidad: 'gl',
    descripcion:
    'Elaboración de planos As-Built, ingreso de declaración TE1 ante SEC y firma de instalador autorizado.',
    apu: [
      (subTe1, 1.0, 0.0),
    ],
  );

  // ========================================================
  // ESPECIALIDAD 2: OBRAS SANITARIAS (RIDAA — D.S. N°50 MOP)
  // ========================================================

  final catSanitaria =
  await ensureCategoria('Obras Sanitarias (RIDAA)', icono: 'water_drop');

  final catAguaPotable = await ensureCategoria(
    'Agua Potable (AP)',
    parentId: catSanitaria,
    icono: 'plumbing',
  );
  final catAlcantarillado = await ensureCategoria(
    'Alcantarillado y Zanjas',
    parentId: catSanitaria,
    icono: 'linear_scale',
  );
  final catParticular = await ensureCategoria(
    'Cámaras, Fosa Séptica y Drenes',
    parentId: catSanitaria,
    icono: 'foundation',
  );
  final catArtefactos = await ensureCategoria(
    'Artefactos Sanitarios',
    parentId: catSanitaria,
    icono: 'bathtub',
  );
  final catPruebasSan = await ensureCategoria(
    'Pruebas y Proyectos Sanitarios',
    parentId: catSanitaria,
    icono: 'verified',
  );

  // Insumos Sanitarios
  final moSanMaestro = await ensureInsumo(
    'MO-SAN-01',
    'Maestro Gasfíter / Sanitario 1ª',
    'MANO_OBRA',
    'HD',
    48000,
  );
  final moSanAyudante = await ensureInsumo(
    'MO-SAN-02',
    'Ayudante Sanitario / Jornal',
    'MANO_OBRA',
    'HD',
    32000,
  );

  final matPpr20 = await ensureInsumo(
    'MAT-PPR-20',
    'Tubo PPR PN20 Ø20 mm (tira 4 m)',
    'MATERIAL',
    'tira 4m',
    3200,
  );
  final matPpr25 = await ensureInsumo(
    'MAT-PPR-25',
    'Tubo PPR PN20 Ø25 mm (tira 4 m)',
    'MATERIAL',
    'tira 4m',
    4800,
  );
  final matFitPpr20 = await ensureInsumo(
    'MAT-FIT-PPR20',
    'Fittings PPR Ø20 mm (codos/tees/coplas, prorrateo ml)',
    'MATERIAL',
    'gl',
    450,
  );
  final matFitPpr25 = await ensureInsumo(
    'MAT-FIT-PPR25',
    'Fittings PPR Ø25 mm (codos/tees/coplas, prorrateo ml)',
    'MATERIAL',
    'gl',
    600,
  );
  final matPvcPres25 = await ensureInsumo(
    'MAT-PVCP-25',
    'Tubo PVC Hidráulico PN10 Ø25 mm (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    4200,
  );
  final matFitPvcPres = await ensureInsumo(
    'MAT-FIT-PVCP',
    'Adhesivo + fittings PVC presión (prorrateo ml)',
    'MATERIAL',
    'gl',
    250,
  );
  final matLlavePaso20 = await ensureInsumo(
    'MAT-LLA-20',
    'Llave de paso bola PPR / Bronce Ø20 mm + terminales',
    'MATERIAL',
    'un',
    8300,
  );

  final matPvcSan110 = await ensureInsumo(
    'MAT-SAN-110',
    'Tubo PVC Sanitario Ø110 mm (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    14500,
  );
  final matPvcSan75 = await ensureInsumo(
    'MAT-SAN-75',
    'Tubo PVC Sanitario Ø75 mm (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    9800,
  );
  final matPvcSan50 = await ensureInsumo(
    'MAT-SAN-50',
    'Tubo PVC Sanitario Ø50 mm (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    6200,
  );
  final matFitSan110 = await ensureInsumo(
    'MAT-FIT-S110',
    'Fittings PVC Sanitario Ø110 + adhesivo/lubricante (prorrateo ml)',
    'MATERIAL',
    'gl',
    950,
  );
  final matFitSan75 = await ensureInsumo(
    'MAT-FIT-S75',
    'Fittings PVC Sanitario Ø75 + adhesivo (prorrateo ml)',
    'MATERIAL',
    'gl',
    650,
  );
  final matFitSan50 = await ensureInsumo(
    'MAT-FIT-S50',
    'Fittings PVC Sanitario Ø50 + adhesivo (prorrateo ml)',
    'MATERIAL',
    'gl',
    450,
  );

  final matCamara60 = await ensureInsumo(
    'MAT-CAM-60',
    'Cámara inspección domiciliaria 60x60 cm prefabricada c/ tapa',
    'MATERIAL',
    'un',
    68000,
  );
  final matMorteroCam = await ensureInsumo(
    'MAT-MOR-CAM',
    'Mortero cemento-arena para banqueta y sello de cámara',
    'MATERIAL',
    'gl',
    12000,
  );
  final matDesgrasadora = await ensureInsumo(
    'MAT-CAM-DESG',
    'Cámara desgrasadora polietileno 150-250 L c/ tapa',
    'MATERIAL',
    'un',
    48000,
  );
  final matFosa2500 = await ensureInsumo(
    'MAT-FOSA-2500',
    'Fosa séptica polietileno 2.500 L certificada',
    'MATERIAL',
    'un',
    360000,
  );
  final matDren110 = await ensureInsumo(
    'MAT-DREN-110',
    'Tubo PVC drenaje ranurado Ø110 mm (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    16500,
  );
  final matGrava = await ensureInsumo(
    'MAT-GRAVA',
    'Grava / bolón limpio para dren de infiltración',
    'MATERIAL',
    'm3',
    26000,
  );
  final matGeotextil = await ensureInsumo(
    'MAT-GEOTEX',
    'Geotextil no tejido 200 gr/m²',
    'MATERIAL',
    'm2',
    1350,
  );

  final matWc = await ensureInsumo(
    'MAT-WC-STD',
    'WC completo estándar (taza + estanque + asiento)',
    'MATERIAL',
    'un',
    75000,
  );
  final matKitWc = await ensureInsumo(
    'MAT-KIT-WC',
    'Kit instalación WC (flexible, llave angular, sello cera, pernos)',
    'MATERIAL',
    'un',
    12500,
  );
  final matLavamanos = await ensureInsumo(
    'MAT-LAVAM',
    'Lavamanos + grifería monomando + sifón + flexibles',
    'MATERIAL',
    'un',
    68000,
  );
  final matSilicona = await ensureInsumo(
    'MAT-SIL-SAN',
    'Silicona sanitaria antihongos + fijaciones',
    'MATERIAL',
    'un',
    4500,
  );
  final matLavaplatos = await ensureInsumo(
    'MAT-LAVAPL',
    'Lavaplatos acero inox + grifería + sifón + flexibles',
    'MATERIAL',
    'un',
    97000,
  );
  final matCalefont = await ensureInsumo(
    'MAT-CAL-10L',
    'Calefont ionizado tiro natural 10-13 L certificado SEC',
    'MATERIAL',
    'un',
    185000,
  );
  final matKitCalefont = await ensureInsumo(
    'MAT-KIT-CAL',
    'Kit flexibles agua/gas + ducto evacuación gases calefont',
    'MATERIAL',
    'un',
    22000,
  );
  final matTaponesPrueba = await ensureInsumo(
    'MAT-TAP-PRU',
    'Tapones, teflón y consumibles prueba hidráulica',
    'MATERIAL',
    'gl',
    8000,
  );
  final subProySanitario = await ensureInsumo(
    'SUB-SAN-PROY',
    'Proyecto Sanitario Domiciliario (AP + ALC) y tramitación SEREMI/Sanitaria',
    'SUBCONTRATO',
    'gl',
    350000,
  );

  // Partidas Sanitarias (18)
  await ensurePartida(
    categoriaId: catAguaPotable,
    codigo: 'SAN-AP-01',
    nombre: 'Red Agua Potable PPR PN20 Ø20 mm (distribución interior)',
    unidad: 'ml',
    descripcion:
    'Suministro y termofusión de tubería PPR PN20 Ø20 mm para agua fría o caliente según RIDAA.',
    apu: [
      (matPpr20, 0.25, 0.05),
      (matFitPpr20, 1.0, 0.0),
      (moSanMaestro, 0.030, 0.0),
      (moSanAyudante, 0.030, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catAguaPotable,
    codigo: 'SAN-AP-02',
    nombre: 'Red Agua Potable PPR PN20 Ø25 mm (matriz / alimentación)',
    unidad: 'ml',
    descripcion:
    'Suministro y termofusión de tubería PPR PN20 Ø25 mm para red principal interior según RIDAA.',
    apu: [
      (matPpr25, 0.25, 0.05),
      (matFitPpr25, 1.0, 0.0),
      (moSanMaestro, 0.035, 0.0),
      (moSanAyudante, 0.035, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catAguaPotable,
    codigo: 'SAN-AP-03',
    nombre: 'Red Agua Potable PVC Hidráulico PN10 Ø25 mm (sin excavación)',
    unidad: 'ml',
    descripcion:
    'Tendido de tubería PVC presión clase 10 Ø25 mm en zanja abierta para alimentación exterior.',
    apu: [
      (matPvcPres25, 0.1667, 0.05),
      (matFitPvcPres, 1.0, 0.0),
      (moSanMaestro, 0.020, 0.0),
      (moSanAyudante, 0.020, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catAguaPotable,
    codigo: 'SAN-AP-04',
    nombre: 'Llave de paso bola PPR / Bronce Ø20 mm',
    unidad: 'un',
    descripcion:
    'Suministro e instalación de llave de paso de corte por recinto según RIDAA.',
    apu: [
      (matLlavePaso20, 1.0, 0.0),
      (moSanMaestro, 0.06, 0.0),
      (moSanAyudante, 0.06, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catAlcantarillado,
    codigo: 'SAN-ALC-01',
    nombre: 'Red Alcantarillado PVC Sanitario Ø110 mm (sin excavación)',
    unidad: 'ml',
    descripcion:
    'Suministro, nivelación con pendiente mínima y tendido de tubería PVC Sanitario Ø110 mm según RIDAA.',
    apu: [
      (matPvcSan110, 0.1667, 0.05),
      (matFitSan110, 1.0, 0.0),
      (moSanMaestro, 0.030, 0.0),
      (moSanAyudante, 0.030, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catAlcantarillado,
    codigo: 'SAN-ALC-02',
    nombre: 'Red Alcantarillado PVC Sanitario Ø75 mm (ventilación / descargas)',
    unidad: 'ml',
    descripcion:
    'Suministro e instalación de tubería PVC Sanitario Ø75 mm para ventilación o descargas.',
    apu: [
      (matPvcSan75, 0.1667, 0.05),
      (matFitSan75, 1.0, 0.0),
      (moSanMaestro, 0.025, 0.0),
      (moSanAyudante, 0.025, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catAlcantarillado,
    codigo: 'SAN-ALC-03',
    nombre: 'Red Alcantarillado PVC Sanitario Ø50 mm (descargas secundarias)',
    unidad: 'ml',
    descripcion:
    'Suministro e instalación de tubería PVC Sanitario Ø50 mm para lavamanos, duchas y lavaplatos.',
    apu: [
      (matPvcSan50, 0.1667, 0.05),
      (matFitSan50, 1.0, 0.0),
      (moSanMaestro, 0.022, 0.0),
      (moSanAyudante, 0.022, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catAlcantarillado,
    codigo: 'SAN-ALC-04',
    nombre: 'Excavación manual zanja sanitaria + cama de arena + relleno',
    unidad: 'm3',
    descripcion:
    'Excavación en terreno común, cama de apoyo en arena fina, relleno compactado por capas (cubicar L×A×H).',
    apu: [
      (matArena, 0.15, 0.05),
      (moSanAyudante, 0.40, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catParticular,
    codigo: 'SAN-PAR-01',
    nombre: 'Cámara inspección domiciliaria 60x60 cm (prefabricada + banqueta)',
    unidad: 'un',
    descripcion:
    'Instalación de cámara domiciliaria 60x60 cm, confección de banqueta y sello hidráulico según RIDAA.',
    apu: [
      (matCamara60, 1.0, 0.0),
      (matMorteroCam, 1.0, 0.0),
      (moSanMaestro, 0.50, 0.0),
      (moSanAyudante, 0.50, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catParticular,
    codigo: 'SAN-PAR-02',
    nombre: 'Cámara desgrasadora 150-250 L (suministro e instalación)',
    unidad: 'un',
    descripcion:
    'Instalación de cámara desgrasadora para aguas grises de cocina, nivelación y conexión entrada/salida.',
    apu: [
      (matDesgrasadora, 1.0, 0.0),
      (matArena, 0.25, 0.05),
      (matFitSan75, 4.0, 0.0),
      (moSanMaestro, 0.25, 0.0),
      (moSanAyudante, 0.35, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catParticular,
    codigo: 'SAN-PAR-03',
    nombre: 'Fosa séptica 2.500 L (suministro + cama arena + conexión, s/excav.)',
    unidad: 'un',
    descripcion:
    'Instalación de fosa séptica certificada 2.500 L sobre cama de arena, llenado simultáneo y empalmes Ø110 mm.',
    apu: [
      (matFosa2500, 1.0, 0.0),
      (matArena, 1.5, 0.05),
      (matFitSan110, 15.0, 0.0),
      (moSanMaestro, 0.60, 0.0),
      (moSanAyudante, 1.00, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catParticular,
    codigo: 'SAN-PAR-04',
    nombre: 'Dren de infiltración (tubo Ø110 + grava + geotextil, sin excav.)',
    unidad: 'ml',
    descripcion:
    'Confección de dren de infiltración con grava limpia, tubería ranurada Ø110 mm y manto geotextil 200 gr/m².',
    apu: [
      (matDren110, 0.1667, 0.05),
      (matGrava, 0.45, 0.05),
      (matGeotextil, 2.0, 0.05),
      (moSanMaestro, 0.04, 0.0),
      (moSanAyudante, 0.10, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catArtefactos,
    codigo: 'SAN-ART-01',
    nombre: 'Suministro e instalación WC estándar completo',
    unidad: 'un',
    descripcion:
    'Instalación de taza y estanque WC, sello de cera, llave angular, flexible y prueba de descarga.',
    apu: [
      (matWc, 1.0, 0.0),
      (matKitWc, 1.0, 0.0),
      (moSanMaestro, 0.20, 0.0),
      (moSanAyudante, 0.15, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catArtefactos,
    codigo: 'SAN-ART-02',
    nombre: 'Suministro e instalación Lavamanos + grifería + sifón',
    unidad: 'un',
    descripcion:
    'Montaje de lavamanos, grifería monomando, sifón, flexibles y sellado con silicona antihongos.',
    apu: [
      (matLavamanos, 1.0, 0.0),
      (matSilicona, 1.0, 0.0),
      (moSanMaestro, 0.20, 0.0),
      (moSanAyudante, 0.15, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catArtefactos,
    codigo: 'SAN-ART-03',
    nombre: 'Suministro e instalación Lavaplatos + grifería + desagüe',
    unidad: 'un',
    descripcion:
    'Instalación de lavaplatos acero inoxidable, grifería, sifón y conexión a red AP/ALC.',
    apu: [
      (matLavaplatos, 1.0, 0.0),
      (matSilicona, 1.0, 0.0),
      (moSanMaestro, 0.25, 0.0),
      (moSanAyudante, 0.15, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catArtefactos,
    codigo: 'SAN-ART-04',
    nombre: 'Suministro e instalación Calefont ionizado 10-13 L (sin red gas)',
    unidad: 'un',
    descripcion:
    'Montaje de calefont ionizado, ducto de evacuación de gases y conexión a red de agua fría/caliente.',
    apu: [
      (matCalefont, 1.0, 0.0),
      (matKitCalefont, 1.0, 0.0),
      (moSanMaestro, 0.35, 0.0),
      (moSanAyudante, 0.20, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catPruebasSan,
    codigo: 'SAN-PRU-01',
    nombre: 'Pruebas de hermeticidad y presión hidráulica (RIDAA)',
    unidad: 'gl',
    descripcion:
    'Ejecución de prueba hidráulica de presión en red AP y prueba de estanqueidad/bola en ALC según RIDAA.',
    apu: [
      (matTaponesPrueba, 1.0, 0.0),
      (moSanMaestro, 0.50, 0.0),
      (moSanAyudante, 0.25, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPruebasSan,
    codigo: 'SAN-PRU-02',
    nombre: 'Proyecto Sanitario Domiciliario y tramitación SEREMI/Sanitaria',
    unidad: 'gl',
    descripcion:
    'Elaboración de planos, memoria de cálculo, especificaciones técnicas y gestión de aprobación sanitaria.',
    apu: [
      (subProySanitario, 1.0, 0.0),
    ],
  );
}