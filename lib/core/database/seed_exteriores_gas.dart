import 'package:drift/drift.dart';
import 'app_database.dart';

/// Carga idempotente de Especialidad 5 (Gas D.S. N°66 SEC) y Especialidad 6 (Obras Exteriores).
/// Respeta cualquier insumo o partida que ya exista por código.
Future<void> poblarExterioresYGas(AppDatabase db) async {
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

  // Reutilización de insumos ya existentes por código
  final moMaestroOg = await ensureInsumo(
    'MO-OG-01',
    'Maestro Carpintero / Albañil / Enfierrador 1ª',
    'MANO_OBRA',
    'HD',
    48000,
  );
  final moJornal = await ensureInsumo(
    'MO-OG-02',
    'Ayudante / Jornal Obra Gruesa',
    'MANO_OBRA',
    'HD',
    32000,
  );
  final matCemento = await ensureInsumo(
    'MAT-CEM-25',
    'Cemento Portland saco 25 kg',
    'MATERIAL',
    'saco 25kg',
    4500,
  );
  final matAridoInt = await ensureInsumo(
    'MAT-ARI-INT',
    'Árido integral / ripio-arena para hormigón',
    'MATERIAL',
    'm3',
    22000,
  );
  final matArena = await ensureInsumo(
    'MAT-ARE-CAM',
    'Arena fina para cama y protección de ductos',
    'MATERIAL',
    'm3',
    22000,
  );
  final matHormG20 = await ensureInsumo(
    'MAT-HOR-G20',
    'Hormigón premezclado G20 (90) 20-08 (NCh 170)',
    'MATERIAL',
    'm3',
    118000,
  );
  final matHormG25 = await ensureInsumo(
    'MAT-HOR-G25',
    'Hormigón premezclado G25 (90) 20-08 (NCh 170)',
    'MATERIAL',
    'm3',
    126000,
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
  final matPvcSan110 = await ensureInsumo(
    'MAT-SAN-110',
    'Tubo PVC Sanitario Ø110 mm (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    14500,
  );
  final matFitSan110 = await ensureInsumo(
    'MAT-FIT-S110',
    'Fittings PVC Sanitario Ø110 + adhesivo/lubricante (prorrateo ml)',
    'MATERIAL',
    'gl',
    950,
  );

  // ========================================================
  // ESPECIALIDAD 5: INSTALACIONES DE GAS (D.S. N°66 SEC)
  // ========================================================

  final catGas = await ensureCategoria(
    'Instalaciones de Gas (D.S. N°66 SEC)',
    icono: 'local_fire_department',
  );

  final catRedesGas = await ensureCategoria(
    'Redes de Gas en Cobre (Tipo L)',
    parentId: catGas,
    icono: 'local_fire_department',
  );
  final catRegulacionGas = await ensureCategoria(
    'Regulación, Centrales y Certificación TC6',
    parentId: catGas,
    icono: 'propane_tank',
  );

  // Insumos Gas
  final moMaestroGas = await ensureInsumo(
    'MO-GAS-01',
    'Instalador de Gas Certificado SEC / Maestro 1ª',
    'MANO_OBRA',
    'HD',
    55000,
  );
  final matCu12 = await ensureInsumo(
    'MAT-CU-L12',
    'Tubo Cobre Tipo L Ø1/2" (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    28500,
  );
  final matCu34 = await ensureInsumo(
    'MAT-CU-L34',
    'Tubo Cobre Tipo L Ø3/4" (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    44000,
  );
  final matFitGas12 = await ensureInsumo(
    'MAT-FIT-GAS12',
    'Fittings cobre 1/2" + soldadura fuerte plata 15% + fundente (ml)',
    'MATERIAL',
    'gl',
    1800,
  );
  final matFitGas34 = await ensureInsumo(
    'MAT-FIT-GAS34',
    'Fittings cobre 3/4" + soldadura fuerte plata 15% + fundente (ml)',
    'MATERIAL',
    'gl',
    2400,
  );
  final matLlaveGas = await ensureInsumo(
    'MAT-LLA-GAS12',
    'Llave de paso bola gas bronce Ø1/2" certificada SEC + terminales',
    'MATERIAL',
    'un',
    11500,
  );
  final matKitRegGlp = await ensureInsumo(
    'MAT-REG-GLP',
    'Kit regulador GLP + inversor automático + 2 flexibles SEC',
    'MATERIAL',
    'un',
    58000,
  );
  final matCasetaGlp = await ensureInsumo(
    'MAT-CAS-GLP',
    'Gabinete / caseta metálica ventilada para 2 cilindros 45 kg',
    'MATERIAL',
    'un',
    135000,
  );
  final subTc6 = await ensureInsumo(
    'SUB-SEC-TC6',
    'Prueba de hermeticidad, planos y declaración TC6 SEC (Sello Verde)',
    'SUBCONTRATO',
    'gl',
    220000,
  );

  // Partidas Gas (5)
  await ensurePartida(
    categoriaId: catRedesGas,
    codigo: 'GAS-RED-01',
    nombre: 'Red de gas tubería Cobre Tipo L Ø1/2" (soldadura fuerte plata)',
    unidad: 'ml',
    descripcion:
    'Suministro, tendido, soldadura fuerte con plata al 15% y fijaciones de tubería Cobre Tipo L Ø1/2" según D.S. N°66 SEC.',
    apu: [
      (matCu12, 0.1667, 0.05),
      (matFitGas12, 1.0, 0.0),
      (moMaestroGas, 0.05, 0.0),
      (moJornal, 0.05, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catRedesGas,
    codigo: 'GAS-RED-02',
    nombre: 'Red de gas matriz Cobre Tipo L Ø3/4" (soldadura fuerte plata)',
    unidad: 'ml',
    descripcion:
    'Suministro, tendido y soldadura fuerte de matriz en Cobre Tipo L Ø3/4" según D.S. N°66 SEC.',
    apu: [
      (matCu34, 0.1667, 0.05),
      (matFitGas34, 1.0, 0.0),
      (moMaestroGas, 0.06, 0.0),
      (moJornal, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catRedesGas,
    codigo: 'GAS-RED-03',
    nombre: 'Llave de paso gas bola bronce Ø1/2" certificada SEC',
    unidad: 'un',
    descripcion:
    'Suministro e instalación de llave de corte por artefacto certificada SEC según D.S. N°66.',
    apu: [
      (matLlaveGas, 1.0, 0.0),
      (moMaestroGas, 0.08, 0.0),
      (moJornal, 0.08, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catRegulacionGas,
    codigo: 'GAS-REG-01',
    nombre: 'Central de cilindros GLP 2x45 kg (regulador + inversor + caseta)',
    unidad: 'un',
    descripcion:
    'Instalación de gabinete ventilado para 2 cilindros 45 kg, regulador con inversor automático y flexibles certificados (sin cilindros).',
    apu: [
      (matKitRegGlp, 1.0, 0.0),
      (matCasetaGlp, 1.0, 0.0),
      (moMaestroGas, 0.50, 0.0),
      (moJornal, 0.50, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catRegulacionGas,
    codigo: 'GAS-SEC-01',
    nombre: 'Prueba de hermeticidad y Declaración de Gas SEC (TC6)',
    unidad: 'gl',
    descripcion:
    'Ejecución de prueba de hermeticidad con manómetro, planos As-Built e ingreso TC6 ante SEC por instalador autorizado.',
    apu: [
      (subTc6, 1.0, 0.0),
    ],
  );

  // ========================================================
  // ESPECIALIDAD 6: OBRAS EXTERIORES Y URBANIZACIÓN
  // ========================================================

  final catExteriores = await ensureCategoria(
    'Obras Exteriores y Urbanización',
    icono: 'landscape',
  );

  final catCierros = await ensureCategoria(
    'Cierros Perimetrales y Portones',
    parentId: catExteriores,
    icono: 'fence',
  );
  final catPavimentos = await ensureCategoria(
    'Pavimentos, Veredas y Aguas Lluvias',
    parentId: catExteriores,
    icono: 'add_road',
  );

  // Insumos Obras Exteriores
  final matPandereta = await ensureInsumo(
    'MAT-PAND-20',
    'Kit pandereta hormigón vibrado h=2,0 m (paño 2 m: 1 poste + 4 placas)',
    'MATERIAL',
    'paño 2m',
    44000,
  );
  final matAcmafor = await ensureInsumo(
    'MAT-ACMAF-20',
    'Kit malla Acmafor 3D h=2,0 m (paño 2,5 m + poste + fijaciones)',
    'MATERIAL',
    'paño 2,5m',
    68000,
  );
  final matPolin4 = await ensureInsumo(
    'MAT-POL-IPV4',
    'Polín pino impregnado IPV Ø4" x 2,4 m',
    'MATERIAL',
    'un',
    4600,
  );
  final matMallaGan = await ensureInsumo(
    'MAT-MAL-GAN',
    'Malla ganadera / Ursus galvanizada h=1,20 m',
    'MATERIAL',
    'ml',
    1350,
  );
  final matGrapasCerco = await ensureInsumo(
    'MAT-GRA-CER',
    'Grapas galvanizadas + alambre tensor (prorrateo ml)',
    'MATERIAL',
    'gl',
    350,
  );
  final matKitPorton = await ensureInsumo(
    'MAT-POR-4X2',
    'Acero perfiles 40x40/20x40 + riel + ruedas + pintura portón 4x2 m',
    'MATERIAL',
    'gl',
    320000,
  );
  final matBaseEstab = await ensureInsumo(
    'MAT-EST-BASE',
    'Base estabilizada chancada para pavimentos',
    'MATERIAL',
    'm3',
    22000,
  );
  final matMoldBorde = await ensureInsumo(
    'MAT-MOL-VER',
    'Moldaje borde pino 1x4" + estacas y juntas vereda (prorrateo m2)',
    'MATERIAL',
    'gl',
    1100,
  );
  final matAcmaC139 = await ensureInsumo(
    'MAT-ACMA-139',
    'Malla electrosoldada ACMA C-139 (paño 2,6x5,0 m)',
    'MATERIAL',
    'paño',
    46000,
  );
  final matSolerillaC = await ensureInsumo(
    'MAT-SOL-C',
    'Solerilla de hormigón tipo C (largo 0,50 m)',
    'MATERIAL',
    'un',
    2600,
  );
  final matAdocreto6 = await ensureInsumo(
    'MAT-ADO-6CM',
    'Adocreto de hormigón vibrocomprimido e=6 cm',
    'MATERIAL',
    'm2',
    13500,
  );

  // Partidas Obras Exteriores (10)
  await ensurePartida(
    categoriaId: catCierros,
    codigo: 'EXT-CIE-01',
    nombre: 'Cierro pandereta hormigón vibrado h=2,0 m (incl. dados)',
    unidad: 'ml',
    descripcion:
    'Excavación de dados, hormigonado de postes y montaje de placas de hormigón vibrado h=2,0 m.',
    apu: [
      (matPandereta, 0.50, 0.03),
      (matCemento, 0.25, 0.0),
      (matAridoInt, 0.04, 0.0),
      (moMaestroOg, 0.10, 0.0),
      (moJornal, 0.15, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCierros,
    codigo: 'EXT-CIE-02',
    nombre: 'Cierro malla Acmafor 3D h=2,0 m (postes + dados fundación)',
    unidad: 'ml',
    descripcion:
    'Instalación de cierro metálico Acmafor 3D galvanizado/pintado h=2,0 m con postes empotrados en dados de hormigón.',
    apu: [
      (matAcmafor, 0.40, 0.03),
      (matCemento, 0.20, 0.0),
      (matAridoInt, 0.035, 0.0),
      (moMaestroOg, 0.08, 0.0),
      (moJornal, 0.10, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCierros,
    codigo: 'EXT-CIE-03',
    nombre: 'Cerco perimetral polines IPV Ø4" c/2,5 m + malla ganadera',
    unidad: 'ml',
    descripcion:
    'Hincado de polines impregnados Ø4"x2,4 m cada 2,5 m, tensado y engrapado de malla ganadera/Ursus.',
    apu: [
      (matPolin4, 0.42, 0.05),
      (matMallaGan, 1.0, 0.05),
      (matGrapasCerco, 1.0, 0.0),
      (moMaestroOg, 0.04, 0.0),
      (moJornal, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catCierros,
    codigo: 'EXT-POR-01',
    nombre: 'Portón vehicular metálico corredera 4,0x2,0 m (sin motor)',
    unidad: 'un',
    descripcion:
    'Fabricación, anticorrosivo, pintura terminación, riel guía, fundaciones y montaje de portón corredera 4x2 m.',
    apu: [
      (matKitPorton, 1.0, 0.0),
      (matCemento, 3.0, 0.0),
      (matAridoInt, 0.35, 0.0),
      (moMaestroOg, 1.50, 0.0),
      (moJornal, 1.50, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catPavimentos,
    codigo: 'EXT-PAV-01',
    nombre: 'Vereda hormigón G20 e=7 cm (incl. base estabilizada + moldaje)',
    unidad: 'm2',
    descripcion:
    'Cama de base estabilizada compactada e=8 cm, moldaje de borde, hormigón G20 e=7 cm y terminación peinada/platachada.',
    apu: [
      (matBaseEstab, 0.10, 0.15),
      (matHormG20, 0.07, 0.05),
      (matMoldBorde, 1.0, 0.0),
      (moMaestroOg, 0.06, 0.0),
      (moJornal, 0.08, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPavimentos,
    codigo: 'EXT-PAV-02',
    nombre: 'Radier vehicular hormigón G25 e=12 cm + malla ACMA C-139',
    unidad: 'm2',
    descripcion:
    'Base estabilizada compactada, malla ACMA C-139 y losa de hormigón G25 e=12 cm para tránsito vehicular liviano.',
    apu: [
      (matBaseEstab, 0.12, 0.15),
      (matHormG25, 0.12, 0.05),
      (matAcmaC139, 0.0769, 0.10),
      (moMaestroOg, 0.08, 0.0),
      (moJornal, 0.12, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPavimentos,
    codigo: 'EXT-PAV-03',
    nombre: 'Solerilla de hormigón tipo C (0,50 m) con emplantillado',
    unidad: 'ml',
    descripcion:
    'Trazado, excavación menor, emplantillado de mortero y colocación de solerillas de hormigón tipo C.',
    apu: [
      (matSolerillaC, 2.0, 0.05),
      (matCemento, 0.15, 0.0),
      (matArena, 0.02, 0.0),
      (moMaestroOg, 0.06, 0.0),
      (moJornal, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPavimentos,
    codigo: 'EXT-PAV-04',
    nombre: 'Pavimento adocreto hormigón 6 cm sobre cama de arena',
    unidad: 'm2',
    descripcion:
    'Cama de arena nivelada, instalación de adocretos 6 cm, compactación y sellado de juntas con arena fina.',
    apu: [
      (matAdocreto6, 1.0, 0.05),
      (matArena, 0.06, 0.10),
      (moMaestroOg, 0.09, 0.0),
      (moJornal, 0.09, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPavimentos,
    codigo: 'EXT-ALL-01',
    nombre: 'Pozo absorbente aguas lluvias (excavación + bolón + geotextil)',
    unidad: 'm3',
    descripcion:
    'Excavación manual de pozo de infiltración, envoltura perimetral en geotextil 200 gr/m² y relleno con grava/bolón limpio.',
    apu: [
      (matGrava, 1.0, 0.05),
      (matGeotextil, 5.0, 0.10),
      (moJornal, 0.45, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPavimentos,
    codigo: 'EXT-ALL-02',
    nombre: 'Colector / bajada aguas lluvias PVC Ø110 mm exterior',
    unidad: 'ml',
    descripcion:
    'Suministro e instalación de tubería PVC Ø110 mm para conducción y descarga de aguas lluvias (sin excavación).',
    apu: [
      (matPvcSan110, 0.1667, 0.05),
      (matFitSan110, 1.0, 0.0),
      (moMaestroOg, 0.03, 0.0),
      (moJornal, 0.03, 0.0),
    ],
  );
}