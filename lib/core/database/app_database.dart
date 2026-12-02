import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'seed_data.dart';
import 'seed_exteriores_gas.dart';
import 'seed_obra_gruesa_terminaciones.dart';

part 'app_database.g.dart';

typedef FilaJson = Map<String, dynamic>;
typedef ListaFilas = List<FilaJson>;

class ConteoSync {
  final int categorias;
  final int insumos;
  final int partidas;
  final int apuItems;

  const ConteoSync({
    required this.categorias,
    required this.insumos,
    required this.partidas,
    required this.apuItems,
  });
}

class SubcategoriaOpcion {
  final int id;
  final String etiqueta;

  const SubcategoriaOpcion({required this.id, required this.etiqueta});
}

// ==========================================
// 1. CATÁLOGO MAESTRO (BASE TIPO ONDAC)
// ==========================================

@DataClassName('Insumo')
class Insumos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get codigo => text().unique()();
  TextColumn get nombre => text()();
  /// Valores: 'MATERIAL', 'MANO_OBRA', 'EQUIPO', 'SUBCONTRATO'
  TextColumn get tipo => text()();
  TextColumn get unidad => text()();
  IntColumn get precioNeto => integer()();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Categoria')
class Categorias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  IntColumn get parentId => integer().nullable().references(Categorias, #id)();
  TextColumn get icono => text().nullable()();
}

@DataClassName('PartidaMaestro')
class PartidasMaestro extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoriaId => integer().references(Categorias, #id)();
  TextColumn get codigo => text().unique()();
  TextColumn get nombre => text()();
  TextColumn get unidad => text()();
  TextColumn get descripcionTecnica => text().nullable()();
}

@DataClassName('ApuMaestroItem')
class ApuMaestro extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get partidaId => integer()
      .references(PartidasMaestro, #id, onDelete: KeyAction.cascade)();
  IntColumn get insumoId => integer().references(Insumos, #id)();
  RealColumn get rendimiento => real()();
  RealColumn get perdidaPorcentaje =>
      real().withDefault(const Constant(0.0))();
}

// ==========================================
// 2. PROYECTOS Y CUBICACIÓN EN TERRENO
// ==========================================

@DataClassName('Proyecto')
class Proyectos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get cliente => text().nullable()();
  TextColumn get ubicacion => text().nullable()();
  RealColumn get latitud => real().nullable()();
  RealColumn get longitud => real().nullable()();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();

  BoolColumn get incluirMateriales =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get incluirManoObra =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get incluirEquipos =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get incluirSubcontratos =>
      boolean().withDefault(const Constant(true))();

  RealColumn get leyesSocialesPorcentaje =>
      real().withDefault(const Constant(0.35))();
  RealColumn get desgasteHerramientasPorcentaje =>
      real().withDefault(const Constant(0.05))();
  RealColumn get gastosGeneralesPorcentaje =>
      real().withDefault(const Constant(0.15))();
  RealColumn get utilidadPorcentaje =>
      real().withDefault(const Constant(0.10))();
  RealColumn get ivaPorcentaje => real().withDefault(const Constant(0.19))();
  TextColumn get estado => text().withDefault(const Constant('BORRADOR'))();
}

@DataClassName('ProyectoPartida')
class ProyectoPartidas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get proyectoId =>
      integer().references(Proyectos, #id, onDelete: KeyAction.cascade)();
  IntColumn get partidaMaestroId =>
      integer().nullable().references(PartidasMaestro, #id)();
  TextColumn get item => text()();
  TextColumn get nombre => text()();
  TextColumn get unidad => text()();
  IntColumn get precioUnitarioManual => integer().nullable()();
}

@DataClassName('ProyectoApuItem')
class ProyectoApuItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get proyectoPartidaId => integer()
      .references(ProyectoPartidas, #id, onDelete: KeyAction.cascade)();
  IntColumn get insumoOriginalId => integer().nullable()();
  TextColumn get nombreInsumo => text()();
  TextColumn get tipo => text()();
  TextColumn get unidad => text()();
  IntColumn get precioNetoCongelado => integer()();
  RealColumn get rendimiento => real()();
  RealColumn get perdidaPorcentaje =>
      real().withDefault(const Constant(0.0))();
}

@DataClassName('Medicion')
class Mediciones extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get proyectoPartidaId => integer()
      .references(ProyectoPartidas, #id, onDelete: KeyAction.cascade)();
  TextColumn get sector => text()();
  RealColumn get veces => real().withDefault(const Constant(1.0))();
  RealColumn get largo => real().nullable()();
  RealColumn get ancho => real().nullable()();
  RealColumn get alto => real().nullable()();
  BoolColumn get esDescuento =>
      boolean().withDefault(const Constant(false))();
  TextColumn get fotoPath => text().nullable()();
  TextColumn get nota => text().nullable()();
}

@DriftDatabase(tables: [
  Insumos,
  Categorias,
  PartidasMaestro,
  ApuMaestro,
  Proyectos,
  ProyectoPartidas,
  ProyectoApuItems,
  Mediciones,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await poblarCatalogoInicial(this);
      await poblarObraGruesaYTerminaciones(this);
      await poblarExterioresYGas(this);
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(proyectos, proyectos.latitud);
        await m.addColumn(proyectos, proyectos.longitud);
        await m.addColumn(proyectos, proyectos.incluirMateriales);
        await m.addColumn(proyectos, proyectos.incluirManoObra);
        await m.addColumn(proyectos, proyectos.incluirEquipos);
        await m.addColumn(proyectos, proyectos.incluirSubcontratos);
      }
      if (from < 3) {
        await (update(categorias)
          ..where((t) => t.nombre.equals('Tableros y Puesta a Tierra')))
            .write(const CategoriasCompanion(
          nombre: Value('Tableros, Empalme y Puesta a Tierra'),
        ));
      }
      if (from < 4) {
        await poblarCatalogoInicial(this);
      }
      if (from < 5) {
        await poblarObraGruesaYTerminaciones(this);
      }
      if (from < 6) {
        await poblarExterioresYGas(this);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<String> obtenerRutaBaseDatos() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    return p.join(dbFolder.path, 'cubrika.sqlite');
  }

  // ---------- SINCRONIZACIÓN DESDE SUPABASE (UPSERT OFFLINE-FIRST) ----------

  Future<ConteoSync> sincronizarCatalogoRemoto({
    required ListaFilas categoriasRemotas,
    required ListaFilas insumosRemotos,
    required ListaFilas partidasRemotas,
    required ListaFilas apuRemotos,
  }) {
    return transaction(() async {
      // 1. Categorías en árbol (soporta N niveles sin perder referencias locales)
      final Map<String, int> catCodigoALocalId = {};
      final ListaFilas pendientes = ListaFilas.from(categoriasRemotas);
      int catsProcesadas = 0;

      while (pendientes.isNotEmpty) {
        bool huboProgreso = false;
        final ListaFilas restantes = [];

        for (final c in pendientes) {
          final codigo = (c['codigo'] as String?)?.trim();
          final nombre = (c['nombre'] as String?)?.trim();
          final parentCodigo = (c['parent_codigo'] as String?)?.trim();
          final icono = (c['icono'] as String?)?.trim();

          if (codigo == null ||
              codigo.isEmpty ||
              nombre == null ||
              nombre.isEmpty) {
            continue;
          }

          int? parentLocalId;
          if (parentCodigo != null && parentCodigo.isNotEmpty) {
            parentLocalId = catCodigoALocalId[parentCodigo];
            if (parentLocalId == null) {
              restantes.add(c);
              continue;
            }
          }

          final q = select(categorias)..where((t) => t.nombre.equals(nombre));
          if (parentLocalId == null) {
            q.where((t) => t.parentId.isNull());
          } else {
            final pid = parentLocalId;
            q.where((t) => t.parentId.equals(pid));
          }
          final existente = await q.getSingleOrNull();

          int localId;
          if (existente != null) {
            if (icono != null && icono.isNotEmpty) {
              await (update(categorias)
                ..where((t) => t.id.equals(existente.id)))
                  .write(CategoriasCompanion(icono: Value(icono)));
            }
            localId = existente.id;
          } else {
            localId = await into(categorias).insert(
              CategoriasCompanion.insert(
                nombre: nombre,
                parentId: Value(parentLocalId),
                icono: Value(icono),
              ),
            );
          }

          catCodigoALocalId[codigo] = localId;
          catsProcesadas++;
          huboProgreso = true;
        }

        if (!huboProgreso) break;
        pendientes
          ..clear()
          ..addAll(restantes);
      }

      // 2. Insumos maestros (upsert por código único)
      final insumosLocales = await select(insumos).get();
      final Map<String, int> insumoCodigoALocalId = {
        for (final i in insumosLocales) i.codigo: i.id,
      };
      int insumosProcesados = 0;

      for (final ins in insumosRemotos) {
        final codigo = (ins['codigo'] as String?)?.trim();
        final nombre = (ins['nombre'] as String?)?.trim();
        final tipo = (ins['tipo'] as String?)?.trim();
        final unidad = (ins['unidad'] as String?)?.trim();
        final precio = (ins['precio_neto'] as num?)?.round();

        if (codigo == null ||
            nombre == null ||
            tipo == null ||
            unidad == null ||
            precio == null) {
          continue;
        }

        final existenteId = insumoCodigoALocalId[codigo];
        if (existenteId != null) {
          await (update(insumos)..where((t) => t.id.equals(existenteId)))
              .write(
            InsumosCompanion(
              nombre: Value(nombre),
              tipo: Value(tipo),
              unidad: Value(unidad),
              precioNeto: Value(precio),
              fechaActualizacion: Value(DateTime.now()),
            ),
          );
        } else {
          final nuevoId = await into(insumos).insert(
            InsumosCompanion.insert(
              codigo: codigo,
              nombre: nombre,
              tipo: tipo,
              unidad: unidad,
              precioNeto: precio,
            ),
          );
          insumoCodigoALocalId[codigo] = nuevoId;
        }
        insumosProcesados++;
      }

      // 3. Partidas maestras (upsert por código único)
      final partidasLocales = await select(partidasMaestro).get();
      final Map<String, int> partidaCodigoALocalId = {
        for (final p in partidasLocales) p.codigo: p.id,
      };
      int partidasProcesadas = 0;

      for (final pm in partidasRemotas) {
        if (pm['activo'] == false) continue;
        final codigo = (pm['codigo'] as String?)?.trim();
        final catCodigo = (pm['categoria_codigo'] as String?)?.trim();
        final nombre = (pm['nombre'] as String?)?.trim();
        final unidad = (pm['unidad'] as String?)?.trim();
        final desc = (pm['descripcion_tecnica'] as String?)?.trim();

        if (codigo == null ||
            catCodigo == null ||
            nombre == null ||
            unidad == null) {
          continue;
        }

        final catLocalId = catCodigoALocalId[catCodigo];
        if (catLocalId == null) continue;

        final existenteId = partidaCodigoALocalId[codigo];
        if (existenteId != null) {
          await (update(partidasMaestro)
            ..where((t) => t.id.equals(existenteId)))
              .write(
            PartidasMaestroCompanion(
              categoriaId: Value(catLocalId),
              nombre: Value(nombre),
              unidad: Value(unidad),
              descripcionTecnica: Value(desc),
            ),
          );
        } else {
          final nuevoId = await into(partidasMaestro).insert(
            PartidasMaestroCompanion.insert(
              categoriaId: catLocalId,
              codigo: codigo,
              nombre: nombre,
              unidad: unidad,
              descripcionTecnica: Value(desc),
            ),
          );
          partidaCodigoALocalId[codigo] = nuevoId;
        }
        partidasProcesadas++;
      }

      // 4. Recetas APU maestras (reemplaza receta por partida sincronizada)
      final Map<String, ListaFilas> apuPorPartida = {};
      for (final fila in apuRemotos) {
        final pCod = (fila['partida_codigo'] as String?)?.trim();
        if (pCod == null || pCod.isEmpty) continue;
        final grupo = apuPorPartida.putIfAbsent(pCod, () => ListaFilas.empty(growable: true));
        grupo.add(fila);
      }

      int apuProcesados = 0;
      for (final entry in apuPorPartida.entries) {
        final pLocalId = partidaCodigoALocalId[entry.key];
        if (pLocalId == null) continue;

        await (delete(apuMaestro)..where((t) => t.partidaId.equals(pLocalId)))
            .go();

        for (final fila in entry.value) {
          final iCod = (fila['insumo_codigo'] as String?)?.trim();
          final iLocalId = iCod != null ? insumoCodigoALocalId[iCod] : null;
          final rend = (fila['rendimiento'] as num?)?.toDouble();
          final perd = ((fila['perdida_porcentaje'] as num?) ?? 0.0).toDouble();

          if (iLocalId == null || rend == null) continue;

          await into(apuMaestro).insert(
            ApuMaestroCompanion.insert(
              partidaId: pLocalId,
              insumoId: iLocalId,
              rendimiento: rend,
              perdidaPorcentaje: Value(perd),
            ),
          );
          apuProcesados++;
        }
      }

      return ConteoSync(
        categorias: catsProcesadas,
        insumos: insumosProcesados,
        partidas: partidasProcesadas,
        apuItems: apuProcesados,
      );
    });
  }

  // ---------- PROYECTOS ----------

  Stream<List<Proyecto>> watchProyectos() {
    return (select(proyectos)
      ..orderBy([(t) => OrderingTerm.desc(t.fechaCreacion)]))
        .watch();
  }

  Stream<Proyecto> watchProyecto(int id) {
    return (select(proyectos)..where((t) => t.id.equals(id))).watchSingle();
  }

  Future<int> crearProyecto({
    required String nombre,
    String? cliente,
    String? ubicacion,
    double? latitud,
    double? longitud,
    bool incluirMateriales = true,
    bool incluirManoObra = true,
    bool incluirEquipos = true,
    bool incluirSubcontratos = true,
    double gastosGeneralesPorcentaje = 0.15,
    double utilidadPorcentaje = 0.10,
  }) {
    return into(proyectos).insert(
      ProyectosCompanion.insert(
        nombre: nombre,
        cliente: Value(cliente),
        ubicacion: Value(ubicacion),
        latitud: Value(latitud),
        longitud: Value(longitud),
        incluirMateriales: Value(incluirMateriales),
        incluirManoObra: Value(incluirManoObra),
        incluirEquipos: Value(incluirEquipos),
        incluirSubcontratos: Value(incluirSubcontratos),
        gastosGeneralesPorcentaje: Value(gastosGeneralesPorcentaje),
        utilidadPorcentaje: Value(utilidadPorcentaje),
      ),
    );
  }

  Future<int> actualizarPreciosObraDesdeCatalogo(int proyectoId) {
    return transaction(() async {
      final rows = await (select(proyectoApuItems).join([
        innerJoin(
          proyectoPartidas,
          proyectoPartidas.id.equalsExp(proyectoApuItems.proyectoPartidaId),
        ),
      ])
        ..where(proyectoPartidas.proyectoId.equals(proyectoId)))
          .get();

      int actualizados = 0;
      for (final row in rows) {
        final item = row.readTable(proyectoApuItems);
        final origId = item.insumoOriginalId;
        if (origId == null) continue;

        final insumoActual = await (select(insumos)
          ..where((t) => t.id.equals(origId)))
            .getSingleOrNull();
        if (insumoActual != null &&
            insumoActual.precioNeto != item.precioNetoCongelado) {
          await (update(proyectoApuItems)..where((t) => t.id.equals(item.id)))
              .write(
            ProyectoApuItemsCompanion(
              precioNetoCongelado: Value(insumoActual.precioNeto),
            ),
          );
          actualizados++;
        }
      }
      return actualizados;
    });
  }

  Future<int> duplicarProyecto(int proyectoId) {
    return transaction(() async {
      final orig = await (select(proyectos)
        ..where((t) => t.id.equals(proyectoId)))
          .getSingle();

      final nuevoProyectoId = await into(proyectos).insert(
        ProyectosCompanion.insert(
          nombre: '${orig.nombre} (Copia)',
          cliente: Value(orig.cliente),
          ubicacion: Value(orig.ubicacion),
          latitud: Value(orig.latitud),
          longitud: Value(orig.longitud),
          incluirMateriales: Value(orig.incluirMateriales),
          incluirManoObra: Value(orig.incluirManoObra),
          incluirEquipos: Value(orig.incluirEquipos),
          incluirSubcontratos: Value(orig.incluirSubcontratos),
          leyesSocialesPorcentaje: Value(orig.leyesSocialesPorcentaje),
          desgasteHerramientasPorcentaje:
          Value(orig.desgasteHerramientasPorcentaje),
          gastosGeneralesPorcentaje: Value(orig.gastosGeneralesPorcentaje),
          utilidadPorcentaje: Value(orig.utilidadPorcentaje),
          ivaPorcentaje: Value(orig.ivaPorcentaje),
        ),
      );

      final partidasOrig = await (select(proyectoPartidas)
        ..where((t) => t.proyectoId.equals(proyectoId))
        ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

      for (final part in partidasOrig) {
        final nuevaPartId = await into(proyectoPartidas).insert(
          ProyectoPartidasCompanion.insert(
            proyectoId: nuevoProyectoId,
            partidaMaestroId: Value(part.partidaMaestroId),
            item: part.item,
            nombre: part.nombre,
            unidad: part.unidad,
            precioUnitarioManual: Value(part.precioUnitarioManual),
          ),
        );

        final apusOrig = await (select(proyectoApuItems)
          ..where((t) => t.proyectoPartidaId.equals(part.id)))
            .get();
        for (final apu in apusOrig) {
          await into(proyectoApuItems).insert(
            ProyectoApuItemsCompanion.insert(
              proyectoPartidaId: nuevaPartId,
              insumoOriginalId: Value(apu.insumoOriginalId),
              nombreInsumo: apu.nombreInsumo,
              tipo: apu.tipo,
              unidad: apu.unidad,
              precioNetoCongelado: apu.precioNetoCongelado,
              rendimiento: apu.rendimiento,
              perdidaPorcentaje: Value(apu.perdidaPorcentaje),
            ),
          );
        }

        final medsOrig = await (select(mediciones)
          ..where((t) => t.proyectoPartidaId.equals(part.id))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
        for (final m in medsOrig) {
          await into(mediciones).insert(
            MedicionesCompanion.insert(
              proyectoPartidaId: nuevaPartId,
              sector: m.sector,
              veces: Value(m.veces),
              largo: Value(m.largo),
              ancho: Value(m.ancho),
              alto: Value(m.alto),
              esDescuento: Value(m.esDescuento),
              fotoPath: Value(m.fotoPath),
              nota: Value(m.nota),
            ),
          );
        }
      }

      return nuevoProyectoId;
    });
  }

  Future<void> actualizarDatosProyecto({
    required int proyectoId,
    required String nombre,
    String? cliente,
    String? ubicacion,
    double? latitud,
    double? longitud,
  }) {
    return (update(proyectos)..where((t) => t.id.equals(proyectoId))).write(
      ProyectosCompanion(
        nombre: Value(nombre),
        cliente: Value(cliente),
        ubicacion: Value(ubicacion),
        latitud: Value(latitud),
        longitud: Value(longitud),
      ),
    );
  }

  Future<void> actualizarUbicacionMapa({
    required int proyectoId,
    required double latitud,
    required double longitud,
    String? ubicacionTexto,
  }) {
    return (update(proyectos)..where((t) => t.id.equals(proyectoId))).write(
      ProyectosCompanion(
        latitud: Value(latitud),
        longitud: Value(longitud),
        ubicacion: ubicacionTexto != null
            ? Value(ubicacionTexto)
            : const Value.absent(),
      ),
    );
  }

  Future<void> actualizarAlcanceProyecto({
    required int proyectoId,
    bool? incluirMateriales,
    bool? incluirManoObra,
    bool? incluirEquipos,
    bool? incluirSubcontratos,
  }) {
    return (update(proyectos)..where((t) => t.id.equals(proyectoId))).write(
      ProyectosCompanion(
        incluirMateriales: incluirMateriales != null
            ? Value(incluirMateriales)
            : const Value.absent(),
        incluirManoObra: incluirManoObra != null
            ? Value(incluirManoObra)
            : const Value.absent(),
        incluirEquipos: incluirEquipos != null
            ? Value(incluirEquipos)
            : const Value.absent(),
        incluirSubcontratos: incluirSubcontratos != null
            ? Value(incluirSubcontratos)
            : const Value.absent(),
      ),
    );
  }

  Future<void> actualizarParametrosProyecto({
    required int proyectoId,
    required double leyesSociales,
    required double desgasteHerramientas,
    required double gastosGenerales,
    required double utilidad,
    required double iva,
  }) {
    return (update(proyectos)..where((t) => t.id.equals(proyectoId))).write(
      ProyectosCompanion(
        leyesSocialesPorcentaje: Value(leyesSociales),
        desgasteHerramientasPorcentaje: Value(desgasteHerramientas),
        gastosGeneralesPorcentaje: Value(gastosGenerales),
        utilidadPorcentaje: Value(utilidad),
        ivaPorcentaje: Value(iva),
      ),
    );
  }

  Future<int> eliminarProyecto(int id) {
    return (delete(proyectos)..where((t) => t.id.equals(id))).go();
  }

  // ---------- CATÁLOGO EN CASCADA E INSUMOS ----------

  Stream<List<Categoria>> watchCategoriasPorPadre(int? parentId) {
    final query = select(categorias);
    if (parentId == null) {
      query.where((t) => t.parentId.isNull());
    } else {
      query.where((t) => t.parentId.equals(parentId));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.nombre)]);
    return query.watch();
  }

  Future<List<SubcategoriaOpcion>> obtenerSubcategorias() async {
    final todas = await select(categorias).get();
    final mapaNombre = {for (final c in todas) c.id: c.nombre};
    final hijas = todas.where((c) => c.parentId != null).toList();

    final lista = hijas.map((c) {
      final padre = mapaNombre[c.parentId] ?? '';
      return SubcategoriaOpcion(
        id: c.id,
        etiqueta: padre.isNotEmpty ? '$padre > ${c.nombre}' : c.nombre,
      );
    }).toList();

    lista.sort((a, b) => a.etiqueta.compareTo(b.etiqueta));
    return lista;
  }

  Future<int> guardarPartidaEnCatalogoMaestro({
    required int categoriaId,
    required String nombre,
    required String unidad,
    List<ProyectoApuItem> apuItems = const [],
    int? precioUnitarioManual,
    String tipoManual = 'SUBCONTRATO',
    String? descripcionTecnica,
  }) {
    return transaction(() async {
      final stamp = DateTime.now().millisecondsSinceEpoch.toString();
      final sufijo = stamp.substring(stamp.length - 6);
      final codigoPartida = 'USR-$sufijo';

      final partidaId = await into(partidasMaestro).insert(
        PartidasMaestroCompanion.insert(
          categoriaId: categoriaId,
          codigo: codigoPartida,
          nombre: nombre,
          unidad: unidad,
          descripcionTecnica: Value(descripcionTecnica),
        ),
      );

      if (apuItems.isNotEmpty && precioUnitarioManual == null) {
        int idx = 0;
        for (final item in apuItems) {
          int insumoId;
          if (item.insumoOriginalId != null) {
            final existe = await (select(insumos)
              ..where((t) => t.id.equals(item.insumoOriginalId!)))
                .getSingleOrNull();
            if (existe != null) {
              insumoId = existe.id;
            } else {
              insumoId = await into(insumos).insert(
                InsumosCompanion.insert(
                  codigo: 'INS-$sufijo-${idx++}',
                  nombre: item.nombreInsumo,
                  tipo: item.tipo,
                  unidad: item.unidad,
                  precioNeto: item.precioNetoCongelado,
                ),
              );
            }
          } else {
            insumoId = await into(insumos).insert(
              InsumosCompanion.insert(
                codigo: 'INS-$sufijo-${idx++}',
                nombre: item.nombreInsumo,
                tipo: item.tipo,
                unidad: item.unidad,
                precioNeto: item.precioNetoCongelado,
              ),
            );
          }

          await into(apuMaestro).insert(
            ApuMaestroCompanion.insert(
              partidaId: partidaId,
              insumoId: insumoId,
              rendimiento: item.rendimiento,
              perdidaPorcentaje: Value(item.perdidaPorcentaje),
            ),
          );
        }
      } else if (precioUnitarioManual != null && precioUnitarioManual > 0) {
        final insumoId = await into(insumos).insert(
          InsumosCompanion.insert(
            codigo: 'INS-M-$sufijo',
            nombre: nombre,
            tipo: tipoManual,
            unidad: unidad,
            precioNeto: precioUnitarioManual,
          ),
        );
        await into(apuMaestro).insert(
          ApuMaestroCompanion.insert(
            partidaId: partidaId,
            insumoId: insumoId,
            rendimiento: 1.0,
            perdidaPorcentaje: const Value(0.0),
          ),
        );
      }

      return partidaId;
    });
  }

  Stream<List<PartidaMaestro>> watchPartidasPorCategoria(int categoriaId) {
    return (select(partidasMaestro)
      ..where((t) => t.categoriaId.equals(categoriaId))
      ..orderBy([(t) => OrderingTerm.asc(t.codigo)]))
        .watch();
  }

  Future<List<PartidaMaestro>> buscarPartidasMaestro(String filtro) {
    final pattern = '%${filtro.trim()}%';
    return (select(partidasMaestro)
      ..where((t) => t.nombre.like(pattern) | t.codigo.like(pattern))
      ..orderBy([(t) => OrderingTerm.asc(t.nombre)]))
        .get();
  }

  Stream<List<Insumo>> watchInsumos() {
    return (select(insumos)
      ..orderBy([
            (t) => OrderingTerm.asc(t.tipo),
            (t) => OrderingTerm.asc(t.nombre),
      ]))
        .watch();
  }

  Future<int> crearInsumoMaestro({
    required String codigo,
    required String nombre,
    required String tipo,
    required String unidad,
    required int precioNeto,
  }) {
    return into(insumos).insert(
      InsumosCompanion.insert(
        codigo: codigo,
        nombre: nombre,
        tipo: tipo,
        unidad: unidad,
        precioNeto: precioNeto,
      ),
    );
  }

  Future<void> actualizarPrecioInsumo(int insumoId, int nuevoPrecioNeto) {
    return (update(insumos)..where((t) => t.id.equals(insumoId))).write(
      InsumosCompanion(
        precioNeto: Value(nuevoPrecioNeto),
        fechaActualizacion: Value(DateTime.now()),
      ),
    );
  }

  // ---------- PARTIDAS Y APU DE PROYECTO ----------

  Future<int> agregarPartidaAProyecto({
    required int proyectoId,
    required int partidaMaestroId,
  }) {
    return transaction(() async {
      final partida = await (select(partidasMaestro)
        ..where((t) => t.id.equals(partidaMaestroId)))
          .getSingle();

      final existentes = await (select(proyectoPartidas)
        ..where((t) => t.proyectoId.equals(proyectoId)))
          .get();

      final numeroItem = '${existentes.length + 1}';

      final proyectoPartidaId = await into(proyectoPartidas).insert(
        ProyectoPartidasCompanion.insert(
          proyectoId: proyectoId,
          partidaMaestroId: Value(partida.id),
          item: numeroItem,
          nombre: partida.nombre,
          unidad: partida.unidad,
        ),
      );

      final apuRows = await (select(apuMaestro).join([
        innerJoin(insumos, insumos.id.equalsExp(apuMaestro.insumoId)),
      ])
        ..where(apuMaestro.partidaId.equals(partidaMaestroId)))
          .get();

      for (final row in apuRows) {
        final apu = row.readTable(apuMaestro);
        final insumo = row.readTable(insumos);
        await into(proyectoApuItems).insert(
          ProyectoApuItemsCompanion.insert(
            proyectoPartidaId: proyectoPartidaId,
            insumoOriginalId: Value(insumo.id),
            nombreInsumo: insumo.nombre,
            tipo: insumo.tipo,
            unidad: insumo.unidad,
            precioNetoCongelado: insumo.precioNeto,
            rendimiento: apu.rendimiento,
            perdidaPorcentaje: Value(apu.perdidaPorcentaje),
          ),
        );
      }

      return proyectoPartidaId;
    });
  }

  Future<int> crearPartidaPersonalizadaEnProyecto({
    required int proyectoId,
    required String nombre,
    required String unidad,
    int? precioUnitarioManual,
  }) {
    return transaction(() async {
      final existentes = await (select(proyectoPartidas)
        ..where((t) => t.proyectoId.equals(proyectoId)))
          .get();

      final numeroItem = '${existentes.length + 1}';

      return into(proyectoPartidas).insert(
        ProyectoPartidasCompanion.insert(
          proyectoId: proyectoId,
          item: numeroItem,
          nombre: nombre,
          unidad: unidad,
          precioUnitarioManual: Value(precioUnitarioManual),
        ),
      );
    });
  }

  Future<void> actualizarPrecioUnitarioManualPartida(
      int proyectoPartidaId,
      int? puManual,
      ) {
    return (update(proyectoPartidas)
      ..where((t) => t.id.equals(proyectoPartidaId)))
        .write(
      ProyectoPartidasCompanion(
        precioUnitarioManual: Value(puManual),
      ),
    );
  }

  Stream<List<ProyectoPartida>> watchPartidasDeProyecto(int proyectoId) {
    return (select(proyectoPartidas)
      ..where((t) => t.proyectoId.equals(proyectoId))
      ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .watch();
  }

  Future<void> eliminarPartidaDeProyecto(int proyectoPartidaId) {
    return transaction(() async {
      final partida = await (select(proyectoPartidas)
        ..where((t) => t.id.equals(proyectoPartidaId)))
          .getSingleOrNull();
      if (partida == null) return;

      await (delete(proyectoPartidas)
        ..where((t) => t.id.equals(proyectoPartidaId)))
          .go();

      final restantes = await (select(proyectoPartidas)
        ..where((t) => t.proyectoId.equals(partida.proyectoId))
        ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

      for (int i = 0; i < restantes.length; i++) {
        await (update(proyectoPartidas)
          ..where((t) => t.id.equals(restantes[i].id)))
            .write(ProyectoPartidasCompanion(item: Value('${i + 1}')));
      }
    });
  }

  Stream<List<ProyectoApuItem>> watchApuDePartida(int proyectoPartidaId) {
    return (select(proyectoApuItems)
      ..where((t) => t.proyectoPartidaId.equals(proyectoPartidaId)))
        .watch();
  }

  Stream<List<ProyectoApuItem>> watchApuDeProyecto(int proyectoId) {
    final query = select(proyectoApuItems).join([
      innerJoin(
        proyectoPartidas,
        proyectoPartidas.id.equalsExp(proyectoApuItems.proyectoPartidaId),
      ),
    ])
      ..where(proyectoPartidas.proyectoId.equals(proyectoId));

    return query.watch().map(
          (rows) => rows.map((row) => row.readTable(proyectoApuItems)).toList(),
    );
  }

  Future<int> agregarInsumoAProyectoPartida({
    required int proyectoPartidaId,
    int? insumoOriginalId,
    required String nombreInsumo,
    required String tipo,
    required String unidad,
    required int precioNeto,
    required double rendimiento,
    double perdidaPorcentaje = 0.0,
  }) {
    return into(proyectoApuItems).insert(
      ProyectoApuItemsCompanion.insert(
        proyectoPartidaId: proyectoPartidaId,
        insumoOriginalId: Value(insumoOriginalId),
        nombreInsumo: nombreInsumo,
        tipo: tipo,
        unidad: unidad,
        precioNetoCongelado: precioNeto,
        rendimiento: rendimiento,
        perdidaPorcentaje: Value(perdidaPorcentaje),
      ),
    );
  }

  Future<void> actualizarApuItemProyecto({
    required int apuItemId,
    required int precioNeto,
    required double rendimiento,
    required double perdidaPorcentaje,
  }) {
    return (update(proyectoApuItems)..where((t) => t.id.equals(apuItemId)))
        .write(
      ProyectoApuItemsCompanion(
        precioNetoCongelado: Value(precioNeto),
        rendimiento: Value(rendimiento),
        perdidaPorcentaje: Value(perdidaPorcentaje),
      ),
    );
  }

  Future<int> eliminarApuItemProyecto(int apuItemId) {
    return (delete(proyectoApuItems)..where((t) => t.id.equals(apuItemId)))
        .go();
  }

  // ---------- MEDICIONES (CUBICACIÓN NCh 353) ----------

  Stream<List<Medicion>> watchMedicionesDePartida(int proyectoPartidaId) {
    return (select(mediciones)
      ..where((t) => t.proyectoPartidaId.equals(proyectoPartidaId))
      ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .watch();
  }

  Stream<List<Medicion>> watchMedicionesDeProyecto(int proyectoId) {
    final query = select(mediciones).join([
      innerJoin(
        proyectoPartidas,
        proyectoPartidas.id.equalsExp(mediciones.proyectoPartidaId),
      ),
    ])
      ..where(proyectoPartidas.proyectoId.equals(proyectoId));

    return query.watch().map(
          (rows) => rows.map((row) => row.readTable(mediciones)).toList(),
    );
  }

  Future<int> agregarMedicion({
    required int proyectoPartidaId,
    required String sector,
    required double veces,
    double? largo,
    double? ancho,
    double? alto,
    bool esDescuento = false,
    String? fotoPath,
    String? nota,
  }) {
    return into(mediciones).insert(
      MedicionesCompanion.insert(
        proyectoPartidaId: proyectoPartidaId,
        sector: sector,
        veces: Value(veces),
        largo: Value(largo),
        ancho: Value(ancho),
        alto: Value(alto),
        esDescuento: Value(esDescuento),
        fotoPath: Value(fotoPath),
        nota: Value(nota),
      ),
    );
  }

  Future<int> eliminarMedicion(int medicionId) {
    return (delete(mediciones)..where((t) => t.id.equals(medicionId))).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'cubrika.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}