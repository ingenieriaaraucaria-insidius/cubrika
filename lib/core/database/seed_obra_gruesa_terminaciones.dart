import 'package:drift/drift.dart';
import 'app_database.dart';

/// Carga idempotente de Especialidad 3 (Obra Gruesa) y Especialidad 4 (Terminaciones y Aislación).
/// Respeta cualquier insumo o partida que ya exista por código.
Future<void> poblarObraGruesaYTerminaciones(AppDatabase db) async {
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
  // MANO DE OBRA Y EQUIPOS BASE OBRA GRUESA / TERMINACIONES
  // ========================================================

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
  final moTerminaciones = await ensureInsumo(
    'MO-TER-01',
    'Maestro Terminaciones / Ceramista / Pintor 1ª',
    'MANO_OBRA',
    'HD',
    48000,
  );
  final eqVibrador = await ensureInsumo(
    'EQ-VIB-01',
    'Arriendo vibrador de inmersión para hormigón',
    'EQUIPO',
    'día',
    18000,
  );

  // ========================================================
  // ESPECIALIDAD 3: OBRA GRUESA (NCh 170 / 1198 / 2123 / AISI)
  // ========================================================

  final catObraGruesa =
  await ensureCategoria('Obra Gruesa', icono: 'construction');

  final catFundaciones = await ensureCategoria(
    'Excavaciones y Fundaciones',
    parentId: catObraGruesa,
    icono: 'terrain',
  );
  final catHormigonAlb = await ensureCategoria(
    'Enfierradura, Moldajes y Albañilería',
    parentId: catObraGruesa,
    icono: 'grid_on',
  );
  final catEstructuras = await ensureCategoria(
    'Estructuras Madera y Metalcon',
    parentId: catObraGruesa,
    icono: 'carpenter',
  );
  final catTechumbre = await ensureCategoria(
    'Techumbre y Cubierta',
    parentId: catObraGruesa,
    icono: 'roofing',
  );

  // Insumos Obra Gruesa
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
  final matPolietileno = await ensureInsumo(
    'MAT-POL-02',
    'Polietileno 0,2 mm barrera de humedad',
    'MATERIAL',
    'm2',
    450,
  );
  final matAcmaC92 = await ensureInsumo(
    'MAT-ACMA-C92',
    'Malla electrosoldada ACMA C-92 (paño 2,6x5,0 m)',
    'MATERIAL',
    'paño',
    32000,
  );
  final matAceroA630 = await ensureInsumo(
    'MAT-ACE-630',
    'Acero en barras A630-420H (NCh 204)',
    'MATERIAL',
    'kg',
    1150,
  );
  final matAlambre18 = await ensureInsumo(
    'MAT-ALA-18',
    'Alambre negro recocido N°18',
    'MATERIAL',
    'kg',
    2400,
  );
  final matTerciado18 = await ensureInsumo(
    'MAT-TER-18',
    'Placa terciado estructural 18 mm (1,22x2,44 m)',
    'MATERIAL',
    'placa',
    24500,
  );
  final matPino2x3 = await ensureInsumo(
    'MAT-PIN-2X3',
    'Pino bruto 2x3" (tira 3,2 m)',
    'MATERIAL',
    'tira 3,2m',
    2900,
  );
  final matDesmoldante = await ensureInsumo(
    'MAT-DESM-MOL',
    'Desmoldante + clavos + alambre moldaje (prorrateo m2)',
    'MATERIAL',
    'gl',
    950,
  );
  final matLadrillo = await ensureInsumo(
    'MAT-LAD-PRI',
    'Ladrillo cerámico hecho a máquina tipo Princesa 29x14x7,1',
    'MATERIAL',
    'un',
    490,
  );
  final matPinoIpv2x4 = await ensureInsumo(
    'MAT-IPV-2X4',
    'Pino impregnado IPV cepillado 2x4" (tira 3,2 m)',
    'MATERIAL',
    'tira 3,2m',
    4200,
  );
  final matPinoIpv2x6 = await ensureInsumo(
    'MAT-IPV-2X6',
    'Pino impregnado IPV cepillado 2x6" (tira 3,2 m)',
    'MATERIAL',
    'tira 3,2m',
    6900,
  );
  final matPinoIpv2x2 = await ensureInsumo(
    'MAT-IPV-2X2',
    'Pino impregnado IPV 2x2" costanera (tira 3,2 m)',
    'MATERIAL',
    'tira 3,2m',
    2200,
  );
  final matClavos = await ensureInsumo(
    'MAT-CLA-EST',
    'Clavos corrientes / tornillos estructurales madera',
    'MATERIAL',
    'kg',
    3800,
  );
  final matMetalconC90 = await ensureInsumo(
    'MAT-MC-C90',
    'Perfil Metalcon estructural C 90x38x0,85 mm (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    10800,
  );
  final matMetalconU92 = await ensureInsumo(
    'MAT-MC-U92',
    'Perfil Metalcon canal U 92x30x0,85 mm (tira 6 m)',
    'MATERIAL',
    'tira 6m',
    9500,
  );
  final matTornilloMc = await ensureInsumo(
    'MAT-TOR-MC',
    'Tornillo autoperforante cabeza lenteja 8x1/2" (caja 100 un)',
    'MATERIAL',
    'caja 100u',
    3200,
  );
  final matOsb11 = await ensureInsumo(
    'MAT-OSB-11',
    'Placa OSB estructural 11,1 mm (1,22x2,44 m)',
    'MATERIAL',
    'placa',
    13900,
  );
  final matMembrana = await ensureInsumo(
    'MAT-MEM-HID',
    'Membrana hidrófuga respirable para muros',
    'MATERIAL',
    'm2',
    1150,
  );
  final matZinc5v = await ensureInsumo(
    'MAT-ZIN-5V',
    'Plancha Zincalum 5V 0,40 mm prepintado (m2 útil)',
    'MATERIAL',
    'm2',
    8500,
  );
  final matFieltro = await ensureInsumo(
    'MAT-FIE-15',
    'Fieltro asfáltico N°15 para cubierta',
    'MATERIAL',
    'm2',
    680,
  );
  final matTornilloTecho = await ensureInsumo(
    'MAT-TOR-TEC',
    'Tornillo techo 2" con golilla EPDM (bolsa 100 un)',
    'MATERIAL',
    'bolsa 100u',
    5500,
  );
  final matHojalateria = await ensureInsumo(
    'MAT-HOJ-04',
    'Perfil hojalatería Zincalum 0,40 mm prepintado (tira 2 m)',
    'MATERIAL',
    'tira 2m',
    6500,
  );
  final matSelladorHoj = await ensureInsumo(
    'MAT-SEL-HOJ',
    'Sellador poliuretano + remaches/ganchos hojalatería (ml)',
    'MATERIAL',
    'gl',
    850,
  );

  // Partidas Obra Gruesa (15)
  await ensurePartida(
    categoriaId: catFundaciones,
    codigo: 'OG-MOV-01',
    nombre: 'Excavación manual de fundaciones / zanjas terreno común',
    unidad: 'm3',
    descripcion:
    'Excavación manual en terreno común con perfilado de fondo y taludes según NCh 353.',
    apu: [
      (moJornal, 0.35, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catFundaciones,
    codigo: 'OG-FUN-01',
    nombre: 'Emplantillado hormigón pobre G5 e=5 cm',
    unidad: 'm2',
    descripcion:
    'Emplantillado de hormigón pobre 170 kg cem/m3 de 5 cm de espesor bajo fundaciones.',
    apu: [
      (matCemento, 0.34, 0.05),
      (matAridoInt, 0.06, 0.05),
      (moMaestroOg, 0.03, 0.0),
      (moJornal, 0.05, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catFundaciones,
    codigo: 'OG-FUN-02',
    nombre: 'Hormigón fundaciones / cimientos G20 (NCh 170)',
    unidad: 'm3',
    descripcion:
    'Suministro, colocación, vibrado y curado de hormigón premezclado G20 (90) 20-08 según NCh 170.',
    apu: [
      (matHormG20, 1.0, 0.05),
      (eqVibrador, 0.15, 0.0),
      (moMaestroOg, 0.20, 0.0),
      (moJornal, 0.40, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catFundaciones,
    codigo: 'OG-FUN-03',
    nombre: 'Hormigón sobrecimientos / pilares / cadenas G25 (NCh 170)',
    unidad: 'm3',
    descripcion:
    'Suministro, colocación, vibrado y curado de hormigón estructural G25 (90) 20-08 según NCh 170.',
    apu: [
      (matHormG25, 1.0, 0.05),
      (eqVibrador, 0.25, 0.0),
      (moMaestroOg, 0.35, 0.0),
      (moJornal, 0.50, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catFundaciones,
    codigo: 'OG-FUN-04',
    nombre: 'Radier hormigón G20 e=10 cm (incl. polietileno + malla ACMA C-92)',
    unidad: 'm2',
    descripcion:
    'Radier de hormigón G20 e=10 cm platachado sobre barrera de humedad polietileno 0,2 mm y malla ACMA C-92.',
    apu: [
      (matHormG20, 0.10, 0.05),
      (matPolietileno, 1.0, 0.10),
      (matAcmaC92, 0.0769, 0.10),
      (moMaestroOg, 0.06, 0.0),
      (moJornal, 0.08, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catHormigonAlb,
    codigo: 'OG-EST-01',
    nombre: 'Enfierradura acero A630-420H (suministro, doblado y colocación)',
    unidad: 'kg',
    descripcion:
    'Suministro, corte, doblado, amarre con alambre N°18 y colocación de acero A630-420H según NCh 204 y NCh 430.',
    apu: [
      (matAceroA630, 1.0, 0.07),
      (matAlambre18, 0.02, 0.0),
      (moMaestroOg, 0.008, 0.0),
      (moJornal, 0.005, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catHormigonAlb,
    codigo: 'OG-EST-02',
    nombre: 'Moldaje placa terciado estructural 18 mm (2 usos + descimbre)',
    unidad: 'm2',
    descripcion:
    'Confección, aplome, desmoldante y descimbre de moldaje en terciado 18 mm y bastidor pino 2x3" (prorrateado a 2 usos).',
    apu: [
      (matTerciado18, 0.168, 0.10),
      (matPino2x3, 0.50, 0.10),
      (matDesmoldante, 1.0, 0.0),
      (moMaestroOg, 0.10, 0.0),
      (moJornal, 0.10, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catHormigonAlb,
    codigo: 'OG-ALB-01',
    nombre: 'Albañilería ladrillo hecho a máquina e=14 cm (NCh 2123)',
    unidad: 'm2',
    descripcion:
    'Confección de muro de albañilería en ladrillo Princesa e=14 cm con mortero cemento-arena 1:3 según NCh 2123.',
    apu: [
      (matLadrillo, 38.0, 0.05),
      (matCemento, 0.56, 0.05),
      (matArena, 0.035, 0.10),
      (moMaestroOg, 0.12, 0.0),
      (moJornal, 0.10, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catEstructuras,
    codigo: 'OG-MAD-01',
    nombre: 'Tabique estructural pino IPV 2x4" @ 40 cm (sin revestimiento)',
    unidad: 'm2',
    descripcion:
    'Estructura de tabique en pino impregnado IPV 2x4" con pie derechos cada 40 cm, soleras y cadenetas según NCh 1198.',
    apu: [
      (matPinoIpv2x4, 1.19, 0.08),
      (matClavos, 0.15, 0.0),
      (moMaestroOg, 0.08, 0.0),
      (moJornal, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catEstructuras,
    codigo: 'OG-MAD-02',
    nombre: 'Envigado de piso pino IPV 2x6" @ 40 cm + terciado 18 mm',
    unidad: 'm2',
    descripcion:
    'Envigado estructural en pino IPV 2x6" cada 40 cm con cadenetas y placa de piso terciado estructural 18 mm.',
    apu: [
      (matPinoIpv2x6, 0.97, 0.08),
      (matTerciado18, 0.336, 0.08),
      (matClavos, 0.25, 0.0),
      (moMaestroOg, 0.12, 0.0),
      (moJornal, 0.10, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catEstructuras,
    codigo: 'OG-MET-01',
    nombre: 'Tabique estructural Metalcon 90x0,85 mm @ 40 cm (AISI S100)',
    unidad: 'm2',
    descripcion:
    'Armado de tabique estructural en acero galvanizado Metalcon C90/U92 e=0,85 mm cada 40 cm según AISI S100.',
    apu: [
      (matMetalconC90, 0.45, 0.08),
      (matMetalconU92, 0.15, 0.08),
      (matTornilloMc, 0.25, 0.0),
      (moMaestroOg, 0.09, 0.0),
      (moJornal, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catEstructuras,
    codigo: 'OG-EST-03',
    nombre: 'Arriostramiento placa OSB 11,1 mm + membrana hidrófuga',
    unidad: 'm2',
    descripcion:
    'Forro estructural exterior en placa OSB 11,1 mm y barrera de humedad membrana hidrófuga respirable.',
    apu: [
      (matOsb11, 0.336, 0.08),
      (matMembrana, 1.0, 0.10),
      (matClavos, 0.10, 0.0),
      (moMaestroOg, 0.05, 0.0),
      (moJornal, 0.05, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catTechumbre,
    codigo: 'OG-TEC-01',
    nombre: 'Estructura techumbre cerchas pino IPV 2x4" + costaneras 2x2"',
    unidad: 'm2',
    descripcion:
    'Fabricación y montaje de cerchas en pino IPV 2x4", arriostramientos y costaneras 2x2" (medido en planta/faldón).',
    apu: [
      (matPinoIpv2x4, 1.40, 0.08),
      (matPinoIpv2x2, 0.85, 0.08),
      (matClavos, 0.30, 0.0),
      (moMaestroOg, 0.14, 0.0),
      (moJornal, 0.10, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catTechumbre,
    codigo: 'OG-TEC-02',
    nombre: 'Cubierta Zincalum 5V 0,40 mm prepintado + fieltro asfáltico 15 lb',
    unidad: 'm2',
    descripcion:
    'Instalación de fieltro asfáltico 15 lb y planchas de cubierta Zincalum 5V e=0,40 mm prepintado con tornillo EPDM.',
    apu: [
      (matZinc5v, 1.0, 0.10),
      (matFieltro, 1.0, 0.10),
      (matTornilloTecho, 0.08, 0.0),
      (moMaestroOg, 0.06, 0.0),
      (moJornal, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catTechumbre,
    codigo: 'OG-TEC-03',
    nombre: 'Hojalatería caballete / canaleta / bajada Zincalum 0,40 mm',
    unidad: 'ml',
    descripcion:
    'Suministro, fijación y sellado con poliuretano de caballetes, canaletas o bajadas en Zincalum 0,40 mm.',
    apu: [
      (matHojalateria, 0.50, 0.08),
      (matSelladorHoj, 1.0, 0.0),
      (moMaestroOg, 0.06, 0.0),
      (moJornal, 0.04, 0.0),
    ],
  );

  // ========================================================
  // ESPECIALIDAD 4: TERMINACIONES Y AISLACIÓN (OGUC 4.1.10)
  // ========================================================

  final catTerminaciones = await ensureCategoria(
    'Terminaciones y Aislación',
    icono: 'home_repair_service',
  );

  final catAislacionRev = await ensureCategoria(
    'Aislación Térmica y Revestimientos',
    parentId: catTerminaciones,
    icono: 'layers',
  );
  final catPisos = await ensureCategoria(
    'Pisos y Cerámicas',
    parentId: catTerminaciones,
    icono: 'grid_view',
  );
  final catPinturas = await ensureCategoria(
    'Pinturas y Empastes',
    parentId: catTerminaciones,
    icono: 'format_paint',
  );
  final catPuertasVent = await ensureCategoria(
    'Puertas y Ventanas',
    parentId: catTerminaciones,
    icono: 'door',
  );

  // Insumos Terminaciones
  final matLana100 = await ensureInsumo(
    'MAT-LAN-100',
    'Lana mineral / vidrio 100 mm (aislación térmica OGUC)',
    'MATERIAL',
    'm2',
    3900,
  );
  final matVolcSt10 = await ensureInsumo(
    'MAT-VOL-ST10',
    'Placa Yeso-Cartón ST 10 mm (1,20x2,40 m)',
    'MATERIAL',
    'placa',
    7800,
  );
  final matVolcRh12 = await ensureInsumo(
    'MAT-VOL-RH12',
    'Placa Yeso-Cartón RH 12,5 mm zonas húmedas (1,20x2,40 m)',
    'MATERIAL',
    'placa',
    12200,
  );
  final matJuntaVolc = await ensureInsumo(
    'MAT-JUN-VOL',
    'Tornillos yeso-cartón + cinta fibra + pasta junta invisible (m2)',
    'MATERIAL',
    'gl',
    1250,
  );
  final matSiding6 = await ensureInsumo(
    'MAT-SID-6MM',
    'Tabla Siding fibrocemento 6 mm (0,19x3,60 m)',
    'MATERIAL',
    'tabla',
    4400,
  );
  final matFijSiding = await ensureInsumo(
    'MAT-FIJ-SID',
    'Tornillos fibrocemento + sellador + esquineros (m2)',
    'MATERIAL',
    'gl',
    1450,
  );
  final matCeramica = await ensureInsumo(
    'MAT-CER-STD',
    'Cerámica esmaltada piso / muro formato estándar',
    'MATERIAL',
    'm2',
    8900,
  );
  final matAdhAc = await ensureInsumo(
    'MAT-ADH-AC',
    'Adhesivo cerámico AC saco 25 kg',
    'MATERIAL',
    'saco 25kg',
    7200,
  );
  final matPorcelanato = await ensureInsumo(
    'MAT-POR-REC',
    'Porcelanato rectificado piso / muro',
    'MATERIAL',
    'm2',
    15500,
  );
  final matAdhDa = await ensureInsumo(
    'MAT-ADH-DA',
    'Adhesivo porcelanato doble acción DA saco 25 kg',
    'MATERIAL',
    'saco 25kg',
    11500,
  );
  final matFrague = await ensureInsumo(
    'MAT-FRAGUE',
    'Fragüe impermeable + separadores',
    'MATERIAL',
    'kg',
    2400,
  );
  final matPisoFlot = await ensureInsumo(
    'MAT-PIS-AC4',
    'Piso flotante laminado 8 mm tráfico AC4',
    'MATERIAL',
    'm2',
    10500,
  );
  final matEspuma2 = await ensureInsumo(
    'MAT-ESP-2MM',
    'Espuma niveladora polietileno 2 mm',
    'MATERIAL',
    'm2',
    650,
  );
  final matGuardapolvo = await ensureInsumo(
    'MAT-GUA-MDF',
    'Guardapolvo MDF + adhesivo montaje (prorrateo m2)',
    'MATERIAL',
    'gl',
    1950,
  );
  final matPastaMuro = await ensureInsumo(
    'MAT-PAS-MUR',
    'Pasta muro interior tineta 25 kg',
    'MATERIAL',
    'tineta 25kg',
    24000,
  );
  final matInsumoEmpaste = await ensureInsumo(
    'MAT-INS-EMP',
    'Lijas + sellador acrílico base (prorrateo m2)',
    'MATERIAL',
    'gl',
    450,
  );
  final matEsmalteInt = await ensureInsumo(
    'MAT-ESM-INT',
    'Esmalte al agua interior lavable (galón)',
    'MATERIAL',
    'galón',
    22000,
  );
  final matEsmalteExt = await ensureInsumo(
    'MAT-ESM-EXT',
    'Esmalte al agua exterior fachada (galón)',
    'MATERIAL',
    'galón',
    26500,
  );
  final matInsumoPintInt = await ensureInsumo(
    'MAT-INS-PIN',
    'Rodillos, brochas y cinta masking (prorrateo m2)',
    'MATERIAL',
    'gl',
    320,
  );
  final matSelladorExt = await ensureInsumo(
    'MAT-SEL-EXT',
    'Sellador / fijador exterior + rodillos (prorrateo m2)',
    'MATERIAL',
    'gl',
    680,
  );
  final matPuertaInt = await ensureInsumo(
    'MAT-PUE-INT',
    'Puerta interior MDF/terciado 70-80 cm + marco + bisagras + chapa',
    'MATERIAL',
    'un',
    62000,
  );
  final matKitPuertaInt = await ensureInsumo(
    'MAT-KIT-PINT',
    'Pilastras + espuma PU + tornillos instalación puerta interior',
    'MATERIAL',
    'gl',
    9500,
  );
  final matPuertaExt = await ensureInsumo(
    'MAT-PUE-EXT',
    'Puerta acceso sólida pino/oregón 85-90 cm + marco + chapa seguridad',
    'MATERIAL',
    'un',
    165000,
  );
  final matKitPuertaExt = await ensureInsumo(
    'MAT-KIT-PEXT',
    'Pilastras + sellador + tornillos anclaje puerta exterior',
    'MATERIAL',
    'gl',
    14000,
  );
  final matVentanaPvc = await ensureInsumo(
    'MAT-VEN-PVC',
    'Ventana PVC con termopanel 4/12/4 (suministro m2)',
    'MATERIAL',
    'm2',
    125000,
  );
  final matKitVentana = await ensureInsumo(
    'MAT-KIT-VEN',
    'Espuma PU + silicona neutra exterior + tornillos anclaje (m2)',
    'MATERIAL',
    'gl',
    6500,
  );

  // Partidas Terminaciones (13)
  await ensurePartida(
    categoriaId: catAislacionRev,
    codigo: 'TER-AIS-01',
    nombre: 'Aislación térmica lana mineral / vidrio 100 mm (OGUC Art. 4.1.10)',
    unidad: 'm2',
    descripcion:
    'Suministro e instalación de aislación térmica en lana mineral o vidrio e=100 mm en tabiques o cielos.',
    apu: [
      (matLana100, 1.0, 0.05),
      (moMaestroOg, 0.025, 0.0),
      (moJornal, 0.025, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catAislacionRev,
    codigo: 'TER-REV-01',
    nombre: 'Revestimiento interior Yeso-Cartón ST 10 mm (incl. junta invisible)',
    unidad: 'm2',
    descripcion:
    'Instalación de plancha Yeso-Cartón estándar 10 mm atornillada con tratamiento de junta invisible.',
    apu: [
      (matVolcSt10, 0.347, 0.08),
      (matJuntaVolc, 1.0, 0.0),
      (moTerminaciones, 0.06, 0.0),
      (moJornal, 0.04, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catAislacionRev,
    codigo: 'TER-REV-02',
    nombre: 'Revestimiento zonas húmedas Yeso-Cartón RH 12,5 mm',
    unidad: 'm2',
    descripcion:
    'Instalación de plancha Yeso-Cartón resistente a la humedad RH 12,5 mm para baños y cocina.',
    apu: [
      (matVolcRh12, 0.347, 0.08),
      (matJuntaVolc, 1.08, 0.0),
      (moTerminaciones, 0.065, 0.0),
      (moJornal, 0.045, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catAislacionRev,
    codigo: 'TER-REV-03',
    nombre: 'Revestimiento exterior Siding fibrocemento 6 mm',
    unidad: 'm2',
    descripcion:
    'Instalación de tablas de fibrocemento Siding e=6 mm traslapadas con fijaciones y sellos acrílicos.',
    apu: [
      (matSiding6, 1.72, 0.08),
      (matFijSiding, 1.0, 0.0),
      (moMaestroOg, 0.10, 0.0),
      (moJornal, 0.06, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catPisos,
    codigo: 'TER-PIS-01',
    nombre: 'Cerámica piso / muro estándar (incl. adhesivo AC + fragüe)',
    unidad: 'm2',
    descripcion:
    'Suministro e instalación de cerámica esmaltada con adhesivo AC, separadores y fragüe impermeable.',
    apu: [
      (matCeramica, 1.0, 0.10),
      (matAdhAc, 0.22, 0.05),
      (matFrague, 0.35, 0.0),
      (moTerminaciones, 0.11, 0.0),
      (moJornal, 0.06, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPisos,
    codigo: 'TER-PIS-02',
    nombre: 'Porcelanato piso / muro (incl. adhesivo doble acción + fragüe)',
    unidad: 'm2',
    descripcion:
    'Suministro e instalación de porcelanato rectificado con adhesivo doble acción DA y niveladores.',
    apu: [
      (matPorcelanato, 1.0, 0.10),
      (matAdhDa, 0.25, 0.05),
      (matFrague, 0.40, 0.0),
      (moTerminaciones, 0.14, 0.0),
      (moJornal, 0.08, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPisos,
    codigo: 'TER-PIS-03',
    nombre: 'Piso flotante laminado 8 mm AC4 (espuma + guardapolvo)',
    unidad: 'm2',
    descripcion:
    'Instalación de piso flotante 8 mm AC4 sobre espuma niveladora 2 mm e instalación de guardapolvos.',
    apu: [
      (matPisoFlot, 1.0, 0.08),
      (matEspuma2, 1.0, 0.05),
      (matGuardapolvo, 1.0, 0.0),
      (moTerminaciones, 0.06, 0.0),
      (moJornal, 0.03, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catPinturas,
    codigo: 'TER-PIN-01',
    nombre: 'Empaste y lijado de muros / cielos (2 manos pasta muro)',
    unidad: 'm2',
    descripcion:
    'Preparación de superficie, 2 manos de pasta muro interior, lijado fino y sellado base.',
    apu: [
      (matPastaMuro, 0.04, 0.05),
      (matInsumoEmpaste, 1.0, 0.0),
      (moTerminaciones, 0.045, 0.0),
      (moJornal, 0.02, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPinturas,
    codigo: 'TER-PIN-02',
    nombre: 'Pintura esmalte al agua interior (2 manos terminación)',
    unidad: 'm2',
    descripcion:
    'Aplicación de 2 manos de esmalte al agua lavable interior con rodillo y recortes a brocha.',
    apu: [
      (matEsmalteInt, 0.056, 0.05),
      (matInsumoPintInt, 1.0, 0.0),
      (moTerminaciones, 0.035, 0.0),
      (moJornal, 0.015, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPinturas,
    codigo: 'TER-PIN-03',
    nombre: 'Pintura esmalte al agua exterior / fachada (sellador + 2 manos)',
    unidad: 'm2',
    descripcion:
    'Aplicación de sellador exterior y 2 manos de esmalte al agua fachada resistente a intemperie.',
    apu: [
      (matEsmalteExt, 0.063, 0.05),
      (matSelladorExt, 1.0, 0.0),
      (moTerminaciones, 0.05, 0.0),
      (moJornal, 0.025, 0.0),
    ],
  );

  await ensurePartida(
    categoriaId: catPuertasVent,
    codigo: 'TER-PV-01',
    nombre: 'Puerta interior MDF/terciado 70-80 cm (marco, bisagras y chapa)',
    unidad: 'un',
    descripcion:
    'Suministro, aplome e instalación de puerta interior completa con marco, pilastras y quincallería.',
    apu: [
      (matPuertaInt, 1.0, 0.0),
      (matKitPuertaInt, 1.0, 0.0),
      (moTerminaciones, 0.25, 0.0),
      (moJornal, 0.15, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPuertasVent,
    codigo: 'TER-PV-02',
    nombre: 'Puerta acceso exterior sólida 85-90 cm (marco y chapa seguridad)',
    unidad: 'un',
    descripcion:
    'Suministro e instalación de puerta exterior sólida con marco, 3 bisagras 3,5" y cerradura de seguridad.',
    apu: [
      (matPuertaExt, 1.0, 0.0),
      (matKitPuertaExt, 1.0, 0.0),
      (moTerminaciones, 0.40, 0.0),
      (moJornal, 0.25, 0.0),
    ],
  );
  await ensurePartida(
    categoriaId: catPuertasVent,
    codigo: 'TER-PV-03',
    nombre: 'Ventana PVC termopanel 4/12/4 (suministro + instalación)',
    unidad: 'm2',
    descripcion:
    'Suministro e instalación de ventana PVC con doble vidriado hermético termopanel y sellado perimetral.',
    apu: [
      (matVentanaPvc, 1.0, 0.0),
      (matKitVentana, 1.0, 0.0),
      (moTerminaciones, 0.15, 0.0),
      (moJornal, 0.15, 0.0),
    ],
  );
}