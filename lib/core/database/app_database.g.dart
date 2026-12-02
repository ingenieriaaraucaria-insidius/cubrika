// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $InsumosTable extends Insumos with TableInfo<$InsumosTable, Insumo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsumosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
      'codigo', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
      'tipo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unidadMeta = const VerificationMeta('unidad');
  @override
  late final GeneratedColumn<String> unidad = GeneratedColumn<String>(
      'unidad', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _precioNetoMeta =
      const VerificationMeta('precioNeto');
  @override
  late final GeneratedColumn<int> precioNeto = GeneratedColumn<int>(
      'precio_neto', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>('fecha_actualizacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, codigo, nombre, tipo, unidad, precioNeto, fechaActualizacion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insumos';
  @override
  VerificationContext validateIntegrity(Insertable<Insumo> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('codigo')) {
      context.handle(_codigoMeta,
          codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta));
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
          _tipoMeta, tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta));
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('unidad')) {
      context.handle(_unidadMeta,
          unidad.isAcceptableOrUnknown(data['unidad']!, _unidadMeta));
    } else if (isInserting) {
      context.missing(_unidadMeta);
    }
    if (data.containsKey('precio_neto')) {
      context.handle(
          _precioNetoMeta,
          precioNeto.isAcceptableOrUnknown(
              data['precio_neto']!, _precioNetoMeta));
    } else if (isInserting) {
      context.missing(_precioNetoMeta);
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
          _fechaActualizacionMeta,
          fechaActualizacion.isAcceptableOrUnknown(
              data['fecha_actualizacion']!, _fechaActualizacionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Insumo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Insumo(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      codigo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}codigo'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      tipo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      unidad: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unidad'])!,
      precioNeto: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}precio_neto'])!,
      fechaActualizacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}fecha_actualizacion'])!,
    );
  }

  @override
  $InsumosTable createAlias(String alias) {
    return $InsumosTable(attachedDatabase, alias);
  }
}

class Insumo extends DataClass implements Insertable<Insumo> {
  final int id;
  final String codigo;
  final String nombre;

  /// Valores: 'MATERIAL', 'MANO_OBRA', 'EQUIPO', 'SUBCONTRATO'
  final String tipo;
  final String unidad;
  final int precioNeto;
  final DateTime fechaActualizacion;
  const Insumo(
      {required this.id,
      required this.codigo,
      required this.nombre,
      required this.tipo,
      required this.unidad,
      required this.precioNeto,
      required this.fechaActualizacion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['codigo'] = Variable<String>(codigo);
    map['nombre'] = Variable<String>(nombre);
    map['tipo'] = Variable<String>(tipo);
    map['unidad'] = Variable<String>(unidad);
    map['precio_neto'] = Variable<int>(precioNeto);
    map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    return map;
  }

  InsumosCompanion toCompanion(bool nullToAbsent) {
    return InsumosCompanion(
      id: Value(id),
      codigo: Value(codigo),
      nombre: Value(nombre),
      tipo: Value(tipo),
      unidad: Value(unidad),
      precioNeto: Value(precioNeto),
      fechaActualizacion: Value(fechaActualizacion),
    );
  }

  factory Insumo.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Insumo(
      id: serializer.fromJson<int>(json['id']),
      codigo: serializer.fromJson<String>(json['codigo']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<String>(json['tipo']),
      unidad: serializer.fromJson<String>(json['unidad']),
      precioNeto: serializer.fromJson<int>(json['precioNeto']),
      fechaActualizacion:
          serializer.fromJson<DateTime>(json['fechaActualizacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'codigo': serializer.toJson<String>(codigo),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<String>(tipo),
      'unidad': serializer.toJson<String>(unidad),
      'precioNeto': serializer.toJson<int>(precioNeto),
      'fechaActualizacion': serializer.toJson<DateTime>(fechaActualizacion),
    };
  }

  Insumo copyWith(
          {int? id,
          String? codigo,
          String? nombre,
          String? tipo,
          String? unidad,
          int? precioNeto,
          DateTime? fechaActualizacion}) =>
      Insumo(
        id: id ?? this.id,
        codigo: codigo ?? this.codigo,
        nombre: nombre ?? this.nombre,
        tipo: tipo ?? this.tipo,
        unidad: unidad ?? this.unidad,
        precioNeto: precioNeto ?? this.precioNeto,
        fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      );
  Insumo copyWithCompanion(InsumosCompanion data) {
    return Insumo(
      id: data.id.present ? data.id.value : this.id,
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      precioNeto:
          data.precioNeto.present ? data.precioNeto.value : this.precioNeto,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Insumo(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('unidad: $unidad, ')
          ..write('precioNeto: $precioNeto, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, codigo, nombre, tipo, unidad, precioNeto, fechaActualizacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Insumo &&
          other.id == this.id &&
          other.codigo == this.codigo &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.unidad == this.unidad &&
          other.precioNeto == this.precioNeto &&
          other.fechaActualizacion == this.fechaActualizacion);
}

class InsumosCompanion extends UpdateCompanion<Insumo> {
  final Value<int> id;
  final Value<String> codigo;
  final Value<String> nombre;
  final Value<String> tipo;
  final Value<String> unidad;
  final Value<int> precioNeto;
  final Value<DateTime> fechaActualizacion;
  const InsumosCompanion({
    this.id = const Value.absent(),
    this.codigo = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.unidad = const Value.absent(),
    this.precioNeto = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
  });
  InsumosCompanion.insert({
    this.id = const Value.absent(),
    required String codigo,
    required String nombre,
    required String tipo,
    required String unidad,
    required int precioNeto,
    this.fechaActualizacion = const Value.absent(),
  })  : codigo = Value(codigo),
        nombre = Value(nombre),
        tipo = Value(tipo),
        unidad = Value(unidad),
        precioNeto = Value(precioNeto);
  static Insertable<Insumo> custom({
    Expression<int>? id,
    Expression<String>? codigo,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<String>? unidad,
    Expression<int>? precioNeto,
    Expression<DateTime>? fechaActualizacion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (codigo != null) 'codigo': codigo,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (unidad != null) 'unidad': unidad,
      if (precioNeto != null) 'precio_neto': precioNeto,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
    });
  }

  InsumosCompanion copyWith(
      {Value<int>? id,
      Value<String>? codigo,
      Value<String>? nombre,
      Value<String>? tipo,
      Value<String>? unidad,
      Value<int>? precioNeto,
      Value<DateTime>? fechaActualizacion}) {
    return InsumosCompanion(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      unidad: unidad ?? this.unidad,
      precioNeto: precioNeto ?? this.precioNeto,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(unidad.value);
    }
    if (precioNeto.present) {
      map['precio_neto'] = Variable<int>(precioNeto.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsumosCompanion(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('unidad: $unidad, ')
          ..write('precioNeto: $precioNeto, ')
          ..write('fechaActualizacion: $fechaActualizacion')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _parentIdMeta =
      const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
      'parent_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES categorias (id)'));
  static const VerificationMeta _iconoMeta = const VerificationMeta('icono');
  @override
  late final GeneratedColumn<String> icono = GeneratedColumn<String>(
      'icono', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [id, nombre, parentId, icono];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(Insertable<Categoria> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta));
    }
    if (data.containsKey('icono')) {
      context.handle(
          _iconoMeta, icono.isAcceptableOrUnknown(data['icono']!, _iconoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      parentId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}parent_id']),
      icono: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icono']),
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final int id;
  final String nombre;
  final int? parentId;
  final String? icono;
  const Categoria(
      {required this.id, required this.nombre, this.parentId, this.icono});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    if (!nullToAbsent || icono != null) {
      map['icono'] = Variable<String>(icono);
    }
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      icono:
          icono == null && nullToAbsent ? const Value.absent() : Value(icono),
    );
  }

  factory Categoria.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      icono: serializer.fromJson<String?>(json['icono']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'parentId': serializer.toJson<int?>(parentId),
      'icono': serializer.toJson<String?>(icono),
    };
  }

  Categoria copyWith(
          {int? id,
          String? nombre,
          Value<int?> parentId = const Value.absent(),
          Value<String?> icono = const Value.absent()}) =>
      Categoria(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        parentId: parentId.present ? parentId.value : this.parentId,
        icono: icono.present ? icono.value : this.icono,
      );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      icono: data.icono.present ? data.icono.value : this.icono,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('parentId: $parentId, ')
          ..write('icono: $icono')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, parentId, icono);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.parentId == this.parentId &&
          other.icono == this.icono);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<int?> parentId;
  final Value<String?> icono;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.parentId = const Value.absent(),
    this.icono = const Value.absent(),
  });
  CategoriasCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.parentId = const Value.absent(),
    this.icono = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<Categoria> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<int>? parentId,
    Expression<String>? icono,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (parentId != null) 'parent_id': parentId,
      if (icono != null) 'icono': icono,
    });
  }

  CategoriasCompanion copyWith(
      {Value<int>? id,
      Value<String>? nombre,
      Value<int?>? parentId,
      Value<String?>? icono}) {
    return CategoriasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      parentId: parentId ?? this.parentId,
      icono: icono ?? this.icono,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (icono.present) {
      map['icono'] = Variable<String>(icono.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('parentId: $parentId, ')
          ..write('icono: $icono')
          ..write(')'))
        .toString();
  }
}

class $PartidasMaestroTable extends PartidasMaestro
    with TableInfo<$PartidasMaestroTable, PartidaMaestro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartidasMaestroTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _categoriaIdMeta =
      const VerificationMeta('categoriaId');
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
      'categoria_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES categorias (id)'));
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
      'codigo', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unidadMeta = const VerificationMeta('unidad');
  @override
  late final GeneratedColumn<String> unidad = GeneratedColumn<String>(
      'unidad', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descripcionTecnicaMeta =
      const VerificationMeta('descripcionTecnica');
  @override
  late final GeneratedColumn<String> descripcionTecnica =
      GeneratedColumn<String>('descripcion_tecnica', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, categoriaId, codigo, nombre, unidad, descripcionTecnica];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partidas_maestro';
  @override
  VerificationContext validateIntegrity(Insertable<PartidaMaestro> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
          _categoriaIdMeta,
          categoriaId.isAcceptableOrUnknown(
              data['categoria_id']!, _categoriaIdMeta));
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('codigo')) {
      context.handle(_codigoMeta,
          codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta));
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('unidad')) {
      context.handle(_unidadMeta,
          unidad.isAcceptableOrUnknown(data['unidad']!, _unidadMeta));
    } else if (isInserting) {
      context.missing(_unidadMeta);
    }
    if (data.containsKey('descripcion_tecnica')) {
      context.handle(
          _descripcionTecnicaMeta,
          descripcionTecnica.isAcceptableOrUnknown(
              data['descripcion_tecnica']!, _descripcionTecnicaMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartidaMaestro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartidaMaestro(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      categoriaId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}categoria_id'])!,
      codigo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}codigo'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      unidad: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unidad'])!,
      descripcionTecnica: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}descripcion_tecnica']),
    );
  }

  @override
  $PartidasMaestroTable createAlias(String alias) {
    return $PartidasMaestroTable(attachedDatabase, alias);
  }
}

class PartidaMaestro extends DataClass implements Insertable<PartidaMaestro> {
  final int id;
  final int categoriaId;
  final String codigo;
  final String nombre;
  final String unidad;
  final String? descripcionTecnica;
  const PartidaMaestro(
      {required this.id,
      required this.categoriaId,
      required this.codigo,
      required this.nombre,
      required this.unidad,
      this.descripcionTecnica});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['categoria_id'] = Variable<int>(categoriaId);
    map['codigo'] = Variable<String>(codigo);
    map['nombre'] = Variable<String>(nombre);
    map['unidad'] = Variable<String>(unidad);
    if (!nullToAbsent || descripcionTecnica != null) {
      map['descripcion_tecnica'] = Variable<String>(descripcionTecnica);
    }
    return map;
  }

  PartidasMaestroCompanion toCompanion(bool nullToAbsent) {
    return PartidasMaestroCompanion(
      id: Value(id),
      categoriaId: Value(categoriaId),
      codigo: Value(codigo),
      nombre: Value(nombre),
      unidad: Value(unidad),
      descripcionTecnica: descripcionTecnica == null && nullToAbsent
          ? const Value.absent()
          : Value(descripcionTecnica),
    );
  }

  factory PartidaMaestro.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartidaMaestro(
      id: serializer.fromJson<int>(json['id']),
      categoriaId: serializer.fromJson<int>(json['categoriaId']),
      codigo: serializer.fromJson<String>(json['codigo']),
      nombre: serializer.fromJson<String>(json['nombre']),
      unidad: serializer.fromJson<String>(json['unidad']),
      descripcionTecnica:
          serializer.fromJson<String?>(json['descripcionTecnica']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoriaId': serializer.toJson<int>(categoriaId),
      'codigo': serializer.toJson<String>(codigo),
      'nombre': serializer.toJson<String>(nombre),
      'unidad': serializer.toJson<String>(unidad),
      'descripcionTecnica': serializer.toJson<String?>(descripcionTecnica),
    };
  }

  PartidaMaestro copyWith(
          {int? id,
          int? categoriaId,
          String? codigo,
          String? nombre,
          String? unidad,
          Value<String?> descripcionTecnica = const Value.absent()}) =>
      PartidaMaestro(
        id: id ?? this.id,
        categoriaId: categoriaId ?? this.categoriaId,
        codigo: codigo ?? this.codigo,
        nombre: nombre ?? this.nombre,
        unidad: unidad ?? this.unidad,
        descripcionTecnica: descripcionTecnica.present
            ? descripcionTecnica.value
            : this.descripcionTecnica,
      );
  PartidaMaestro copyWithCompanion(PartidasMaestroCompanion data) {
    return PartidaMaestro(
      id: data.id.present ? data.id.value : this.id,
      categoriaId:
          data.categoriaId.present ? data.categoriaId.value : this.categoriaId,
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      descripcionTecnica: data.descripcionTecnica.present
          ? data.descripcionTecnica.value
          : this.descripcionTecnica,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartidaMaestro(')
          ..write('id: $id, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('codigo: $codigo, ')
          ..write('nombre: $nombre, ')
          ..write('unidad: $unidad, ')
          ..write('descripcionTecnica: $descripcionTecnica')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoriaId, codigo, nombre, unidad, descripcionTecnica);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartidaMaestro &&
          other.id == this.id &&
          other.categoriaId == this.categoriaId &&
          other.codigo == this.codigo &&
          other.nombre == this.nombre &&
          other.unidad == this.unidad &&
          other.descripcionTecnica == this.descripcionTecnica);
}

class PartidasMaestroCompanion extends UpdateCompanion<PartidaMaestro> {
  final Value<int> id;
  final Value<int> categoriaId;
  final Value<String> codigo;
  final Value<String> nombre;
  final Value<String> unidad;
  final Value<String?> descripcionTecnica;
  const PartidasMaestroCompanion({
    this.id = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.codigo = const Value.absent(),
    this.nombre = const Value.absent(),
    this.unidad = const Value.absent(),
    this.descripcionTecnica = const Value.absent(),
  });
  PartidasMaestroCompanion.insert({
    this.id = const Value.absent(),
    required int categoriaId,
    required String codigo,
    required String nombre,
    required String unidad,
    this.descripcionTecnica = const Value.absent(),
  })  : categoriaId = Value(categoriaId),
        codigo = Value(codigo),
        nombre = Value(nombre),
        unidad = Value(unidad);
  static Insertable<PartidaMaestro> custom({
    Expression<int>? id,
    Expression<int>? categoriaId,
    Expression<String>? codigo,
    Expression<String>? nombre,
    Expression<String>? unidad,
    Expression<String>? descripcionTecnica,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (codigo != null) 'codigo': codigo,
      if (nombre != null) 'nombre': nombre,
      if (unidad != null) 'unidad': unidad,
      if (descripcionTecnica != null) 'descripcion_tecnica': descripcionTecnica,
    });
  }

  PartidasMaestroCompanion copyWith(
      {Value<int>? id,
      Value<int>? categoriaId,
      Value<String>? codigo,
      Value<String>? nombre,
      Value<String>? unidad,
      Value<String?>? descripcionTecnica}) {
    return PartidasMaestroCompanion(
      id: id ?? this.id,
      categoriaId: categoriaId ?? this.categoriaId,
      codigo: codigo ?? this.codigo,
      nombre: nombre ?? this.nombre,
      unidad: unidad ?? this.unidad,
      descripcionTecnica: descripcionTecnica ?? this.descripcionTecnica,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(unidad.value);
    }
    if (descripcionTecnica.present) {
      map['descripcion_tecnica'] = Variable<String>(descripcionTecnica.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartidasMaestroCompanion(')
          ..write('id: $id, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('codigo: $codigo, ')
          ..write('nombre: $nombre, ')
          ..write('unidad: $unidad, ')
          ..write('descripcionTecnica: $descripcionTecnica')
          ..write(')'))
        .toString();
  }
}

class $ApuMaestroTable extends ApuMaestro
    with TableInfo<$ApuMaestroTable, ApuMaestroItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ApuMaestroTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _partidaIdMeta =
      const VerificationMeta('partidaId');
  @override
  late final GeneratedColumn<int> partidaId = GeneratedColumn<int>(
      'partida_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES partidas_maestro (id) ON DELETE CASCADE'));
  static const VerificationMeta _insumoIdMeta =
      const VerificationMeta('insumoId');
  @override
  late final GeneratedColumn<int> insumoId = GeneratedColumn<int>(
      'insumo_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES insumos (id)'));
  static const VerificationMeta _rendimientoMeta =
      const VerificationMeta('rendimiento');
  @override
  late final GeneratedColumn<double> rendimiento = GeneratedColumn<double>(
      'rendimiento', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _perdidaPorcentajeMeta =
      const VerificationMeta('perdidaPorcentaje');
  @override
  late final GeneratedColumn<double> perdidaPorcentaje =
      GeneratedColumn<double>('perdida_porcentaje', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, partidaId, insumoId, rendimiento, perdidaPorcentaje];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'apu_maestro';
  @override
  VerificationContext validateIntegrity(Insertable<ApuMaestroItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('partida_id')) {
      context.handle(_partidaIdMeta,
          partidaId.isAcceptableOrUnknown(data['partida_id']!, _partidaIdMeta));
    } else if (isInserting) {
      context.missing(_partidaIdMeta);
    }
    if (data.containsKey('insumo_id')) {
      context.handle(_insumoIdMeta,
          insumoId.isAcceptableOrUnknown(data['insumo_id']!, _insumoIdMeta));
    } else if (isInserting) {
      context.missing(_insumoIdMeta);
    }
    if (data.containsKey('rendimiento')) {
      context.handle(
          _rendimientoMeta,
          rendimiento.isAcceptableOrUnknown(
              data['rendimiento']!, _rendimientoMeta));
    } else if (isInserting) {
      context.missing(_rendimientoMeta);
    }
    if (data.containsKey('perdida_porcentaje')) {
      context.handle(
          _perdidaPorcentajeMeta,
          perdidaPorcentaje.isAcceptableOrUnknown(
              data['perdida_porcentaje']!, _perdidaPorcentajeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ApuMaestroItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ApuMaestroItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      partidaId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}partida_id'])!,
      insumoId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}insumo_id'])!,
      rendimiento: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rendimiento'])!,
      perdidaPorcentaje: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}perdida_porcentaje'])!,
    );
  }

  @override
  $ApuMaestroTable createAlias(String alias) {
    return $ApuMaestroTable(attachedDatabase, alias);
  }
}

class ApuMaestroItem extends DataClass implements Insertable<ApuMaestroItem> {
  final int id;
  final int partidaId;
  final int insumoId;
  final double rendimiento;
  final double perdidaPorcentaje;
  const ApuMaestroItem(
      {required this.id,
      required this.partidaId,
      required this.insumoId,
      required this.rendimiento,
      required this.perdidaPorcentaje});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['partida_id'] = Variable<int>(partidaId);
    map['insumo_id'] = Variable<int>(insumoId);
    map['rendimiento'] = Variable<double>(rendimiento);
    map['perdida_porcentaje'] = Variable<double>(perdidaPorcentaje);
    return map;
  }

  ApuMaestroCompanion toCompanion(bool nullToAbsent) {
    return ApuMaestroCompanion(
      id: Value(id),
      partidaId: Value(partidaId),
      insumoId: Value(insumoId),
      rendimiento: Value(rendimiento),
      perdidaPorcentaje: Value(perdidaPorcentaje),
    );
  }

  factory ApuMaestroItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ApuMaestroItem(
      id: serializer.fromJson<int>(json['id']),
      partidaId: serializer.fromJson<int>(json['partidaId']),
      insumoId: serializer.fromJson<int>(json['insumoId']),
      rendimiento: serializer.fromJson<double>(json['rendimiento']),
      perdidaPorcentaje: serializer.fromJson<double>(json['perdidaPorcentaje']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'partidaId': serializer.toJson<int>(partidaId),
      'insumoId': serializer.toJson<int>(insumoId),
      'rendimiento': serializer.toJson<double>(rendimiento),
      'perdidaPorcentaje': serializer.toJson<double>(perdidaPorcentaje),
    };
  }

  ApuMaestroItem copyWith(
          {int? id,
          int? partidaId,
          int? insumoId,
          double? rendimiento,
          double? perdidaPorcentaje}) =>
      ApuMaestroItem(
        id: id ?? this.id,
        partidaId: partidaId ?? this.partidaId,
        insumoId: insumoId ?? this.insumoId,
        rendimiento: rendimiento ?? this.rendimiento,
        perdidaPorcentaje: perdidaPorcentaje ?? this.perdidaPorcentaje,
      );
  ApuMaestroItem copyWithCompanion(ApuMaestroCompanion data) {
    return ApuMaestroItem(
      id: data.id.present ? data.id.value : this.id,
      partidaId: data.partidaId.present ? data.partidaId.value : this.partidaId,
      insumoId: data.insumoId.present ? data.insumoId.value : this.insumoId,
      rendimiento:
          data.rendimiento.present ? data.rendimiento.value : this.rendimiento,
      perdidaPorcentaje: data.perdidaPorcentaje.present
          ? data.perdidaPorcentaje.value
          : this.perdidaPorcentaje,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ApuMaestroItem(')
          ..write('id: $id, ')
          ..write('partidaId: $partidaId, ')
          ..write('insumoId: $insumoId, ')
          ..write('rendimiento: $rendimiento, ')
          ..write('perdidaPorcentaje: $perdidaPorcentaje')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, partidaId, insumoId, rendimiento, perdidaPorcentaje);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ApuMaestroItem &&
          other.id == this.id &&
          other.partidaId == this.partidaId &&
          other.insumoId == this.insumoId &&
          other.rendimiento == this.rendimiento &&
          other.perdidaPorcentaje == this.perdidaPorcentaje);
}

class ApuMaestroCompanion extends UpdateCompanion<ApuMaestroItem> {
  final Value<int> id;
  final Value<int> partidaId;
  final Value<int> insumoId;
  final Value<double> rendimiento;
  final Value<double> perdidaPorcentaje;
  const ApuMaestroCompanion({
    this.id = const Value.absent(),
    this.partidaId = const Value.absent(),
    this.insumoId = const Value.absent(),
    this.rendimiento = const Value.absent(),
    this.perdidaPorcentaje = const Value.absent(),
  });
  ApuMaestroCompanion.insert({
    this.id = const Value.absent(),
    required int partidaId,
    required int insumoId,
    required double rendimiento,
    this.perdidaPorcentaje = const Value.absent(),
  })  : partidaId = Value(partidaId),
        insumoId = Value(insumoId),
        rendimiento = Value(rendimiento);
  static Insertable<ApuMaestroItem> custom({
    Expression<int>? id,
    Expression<int>? partidaId,
    Expression<int>? insumoId,
    Expression<double>? rendimiento,
    Expression<double>? perdidaPorcentaje,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (partidaId != null) 'partida_id': partidaId,
      if (insumoId != null) 'insumo_id': insumoId,
      if (rendimiento != null) 'rendimiento': rendimiento,
      if (perdidaPorcentaje != null) 'perdida_porcentaje': perdidaPorcentaje,
    });
  }

  ApuMaestroCompanion copyWith(
      {Value<int>? id,
      Value<int>? partidaId,
      Value<int>? insumoId,
      Value<double>? rendimiento,
      Value<double>? perdidaPorcentaje}) {
    return ApuMaestroCompanion(
      id: id ?? this.id,
      partidaId: partidaId ?? this.partidaId,
      insumoId: insumoId ?? this.insumoId,
      rendimiento: rendimiento ?? this.rendimiento,
      perdidaPorcentaje: perdidaPorcentaje ?? this.perdidaPorcentaje,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (partidaId.present) {
      map['partida_id'] = Variable<int>(partidaId.value);
    }
    if (insumoId.present) {
      map['insumo_id'] = Variable<int>(insumoId.value);
    }
    if (rendimiento.present) {
      map['rendimiento'] = Variable<double>(rendimiento.value);
    }
    if (perdidaPorcentaje.present) {
      map['perdida_porcentaje'] = Variable<double>(perdidaPorcentaje.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ApuMaestroCompanion(')
          ..write('id: $id, ')
          ..write('partidaId: $partidaId, ')
          ..write('insumoId: $insumoId, ')
          ..write('rendimiento: $rendimiento, ')
          ..write('perdidaPorcentaje: $perdidaPorcentaje')
          ..write(')'))
        .toString();
  }
}

class $ProyectosTable extends Proyectos
    with TableInfo<$ProyectosTable, Proyecto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProyectosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _clienteMeta =
      const VerificationMeta('cliente');
  @override
  late final GeneratedColumn<String> cliente = GeneratedColumn<String>(
      'cliente', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ubicacionMeta =
      const VerificationMeta('ubicacion');
  @override
  late final GeneratedColumn<String> ubicacion = GeneratedColumn<String>(
      'ubicacion', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _latitudMeta =
      const VerificationMeta('latitud');
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
      'latitud', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _longitudMeta =
      const VerificationMeta('longitud');
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
      'longitud', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _fechaCreacionMeta =
      const VerificationMeta('fechaCreacion');
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>('fecha_creacion', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  static const VerificationMeta _incluirMaterialesMeta =
      const VerificationMeta('incluirMateriales');
  @override
  late final GeneratedColumn<bool> incluirMateriales = GeneratedColumn<bool>(
      'incluir_materiales', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("incluir_materiales" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _incluirManoObraMeta =
      const VerificationMeta('incluirManoObra');
  @override
  late final GeneratedColumn<bool> incluirManoObra = GeneratedColumn<bool>(
      'incluir_mano_obra', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("incluir_mano_obra" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _incluirEquiposMeta =
      const VerificationMeta('incluirEquipos');
  @override
  late final GeneratedColumn<bool> incluirEquipos = GeneratedColumn<bool>(
      'incluir_equipos', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("incluir_equipos" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _incluirSubcontratosMeta =
      const VerificationMeta('incluirSubcontratos');
  @override
  late final GeneratedColumn<bool> incluirSubcontratos = GeneratedColumn<bool>(
      'incluir_subcontratos', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("incluir_subcontratos" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _leyesSocialesPorcentajeMeta =
      const VerificationMeta('leyesSocialesPorcentaje');
  @override
  late final GeneratedColumn<double> leyesSocialesPorcentaje =
      GeneratedColumn<double>('leyes_sociales_porcentaje', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.35));
  static const VerificationMeta _desgasteHerramientasPorcentajeMeta =
      const VerificationMeta('desgasteHerramientasPorcentaje');
  @override
  late final GeneratedColumn<double> desgasteHerramientasPorcentaje =
      GeneratedColumn<double>(
          'desgaste_herramientas_porcentaje', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.05));
  static const VerificationMeta _gastosGeneralesPorcentajeMeta =
      const VerificationMeta('gastosGeneralesPorcentaje');
  @override
  late final GeneratedColumn<double> gastosGeneralesPorcentaje =
      GeneratedColumn<double>('gastos_generales_porcentaje', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.15));
  static const VerificationMeta _utilidadPorcentajeMeta =
      const VerificationMeta('utilidadPorcentaje');
  @override
  late final GeneratedColumn<double> utilidadPorcentaje =
      GeneratedColumn<double>('utilidad_porcentaje', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.10));
  static const VerificationMeta _ivaPorcentajeMeta =
      const VerificationMeta('ivaPorcentaje');
  @override
  late final GeneratedColumn<double> ivaPorcentaje = GeneratedColumn<double>(
      'iva_porcentaje', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.19));
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
      'estado', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('BORRADOR'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        nombre,
        cliente,
        ubicacion,
        latitud,
        longitud,
        fechaCreacion,
        incluirMateriales,
        incluirManoObra,
        incluirEquipos,
        incluirSubcontratos,
        leyesSocialesPorcentaje,
        desgasteHerramientasPorcentaje,
        gastosGeneralesPorcentaje,
        utilidadPorcentaje,
        ivaPorcentaje,
        estado
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proyectos';
  @override
  VerificationContext validateIntegrity(Insertable<Proyecto> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('cliente')) {
      context.handle(_clienteMeta,
          cliente.isAcceptableOrUnknown(data['cliente']!, _clienteMeta));
    }
    if (data.containsKey('ubicacion')) {
      context.handle(_ubicacionMeta,
          ubicacion.isAcceptableOrUnknown(data['ubicacion']!, _ubicacionMeta));
    }
    if (data.containsKey('latitud')) {
      context.handle(_latitudMeta,
          latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta));
    }
    if (data.containsKey('longitud')) {
      context.handle(_longitudMeta,
          longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta));
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
          _fechaCreacionMeta,
          fechaCreacion.isAcceptableOrUnknown(
              data['fecha_creacion']!, _fechaCreacionMeta));
    }
    if (data.containsKey('incluir_materiales')) {
      context.handle(
          _incluirMaterialesMeta,
          incluirMateriales.isAcceptableOrUnknown(
              data['incluir_materiales']!, _incluirMaterialesMeta));
    }
    if (data.containsKey('incluir_mano_obra')) {
      context.handle(
          _incluirManoObraMeta,
          incluirManoObra.isAcceptableOrUnknown(
              data['incluir_mano_obra']!, _incluirManoObraMeta));
    }
    if (data.containsKey('incluir_equipos')) {
      context.handle(
          _incluirEquiposMeta,
          incluirEquipos.isAcceptableOrUnknown(
              data['incluir_equipos']!, _incluirEquiposMeta));
    }
    if (data.containsKey('incluir_subcontratos')) {
      context.handle(
          _incluirSubcontratosMeta,
          incluirSubcontratos.isAcceptableOrUnknown(
              data['incluir_subcontratos']!, _incluirSubcontratosMeta));
    }
    if (data.containsKey('leyes_sociales_porcentaje')) {
      context.handle(
          _leyesSocialesPorcentajeMeta,
          leyesSocialesPorcentaje.isAcceptableOrUnknown(
              data['leyes_sociales_porcentaje']!,
              _leyesSocialesPorcentajeMeta));
    }
    if (data.containsKey('desgaste_herramientas_porcentaje')) {
      context.handle(
          _desgasteHerramientasPorcentajeMeta,
          desgasteHerramientasPorcentaje.isAcceptableOrUnknown(
              data['desgaste_herramientas_porcentaje']!,
              _desgasteHerramientasPorcentajeMeta));
    }
    if (data.containsKey('gastos_generales_porcentaje')) {
      context.handle(
          _gastosGeneralesPorcentajeMeta,
          gastosGeneralesPorcentaje.isAcceptableOrUnknown(
              data['gastos_generales_porcentaje']!,
              _gastosGeneralesPorcentajeMeta));
    }
    if (data.containsKey('utilidad_porcentaje')) {
      context.handle(
          _utilidadPorcentajeMeta,
          utilidadPorcentaje.isAcceptableOrUnknown(
              data['utilidad_porcentaje']!, _utilidadPorcentajeMeta));
    }
    if (data.containsKey('iva_porcentaje')) {
      context.handle(
          _ivaPorcentajeMeta,
          ivaPorcentaje.isAcceptableOrUnknown(
              data['iva_porcentaje']!, _ivaPorcentajeMeta));
    }
    if (data.containsKey('estado')) {
      context.handle(_estadoMeta,
          estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Proyecto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Proyecto(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      cliente: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cliente']),
      ubicacion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ubicacion']),
      latitud: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitud']),
      longitud: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitud']),
      fechaCreacion: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}fecha_creacion'])!,
      incluirMateriales: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}incluir_materiales'])!,
      incluirManoObra: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}incluir_mano_obra'])!,
      incluirEquipos: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}incluir_equipos'])!,
      incluirSubcontratos: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}incluir_subcontratos'])!,
      leyesSocialesPorcentaje: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}leyes_sociales_porcentaje'])!,
      desgasteHerramientasPorcentaje: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}desgaste_herramientas_porcentaje'])!,
      gastosGeneralesPorcentaje: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}gastos_generales_porcentaje'])!,
      utilidadPorcentaje: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}utilidad_porcentaje'])!,
      ivaPorcentaje: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}iva_porcentaje'])!,
      estado: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}estado'])!,
    );
  }

  @override
  $ProyectosTable createAlias(String alias) {
    return $ProyectosTable(attachedDatabase, alias);
  }
}

class Proyecto extends DataClass implements Insertable<Proyecto> {
  final int id;
  final String nombre;
  final String? cliente;
  final String? ubicacion;
  final double? latitud;
  final double? longitud;
  final DateTime fechaCreacion;
  final bool incluirMateriales;
  final bool incluirManoObra;
  final bool incluirEquipos;
  final bool incluirSubcontratos;
  final double leyesSocialesPorcentaje;
  final double desgasteHerramientasPorcentaje;
  final double gastosGeneralesPorcentaje;
  final double utilidadPorcentaje;
  final double ivaPorcentaje;
  final String estado;
  const Proyecto(
      {required this.id,
      required this.nombre,
      this.cliente,
      this.ubicacion,
      this.latitud,
      this.longitud,
      required this.fechaCreacion,
      required this.incluirMateriales,
      required this.incluirManoObra,
      required this.incluirEquipos,
      required this.incluirSubcontratos,
      required this.leyesSocialesPorcentaje,
      required this.desgasteHerramientasPorcentaje,
      required this.gastosGeneralesPorcentaje,
      required this.utilidadPorcentaje,
      required this.ivaPorcentaje,
      required this.estado});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || cliente != null) {
      map['cliente'] = Variable<String>(cliente);
    }
    if (!nullToAbsent || ubicacion != null) {
      map['ubicacion'] = Variable<String>(ubicacion);
    }
    if (!nullToAbsent || latitud != null) {
      map['latitud'] = Variable<double>(latitud);
    }
    if (!nullToAbsent || longitud != null) {
      map['longitud'] = Variable<double>(longitud);
    }
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['incluir_materiales'] = Variable<bool>(incluirMateriales);
    map['incluir_mano_obra'] = Variable<bool>(incluirManoObra);
    map['incluir_equipos'] = Variable<bool>(incluirEquipos);
    map['incluir_subcontratos'] = Variable<bool>(incluirSubcontratos);
    map['leyes_sociales_porcentaje'] =
        Variable<double>(leyesSocialesPorcentaje);
    map['desgaste_herramientas_porcentaje'] =
        Variable<double>(desgasteHerramientasPorcentaje);
    map['gastos_generales_porcentaje'] =
        Variable<double>(gastosGeneralesPorcentaje);
    map['utilidad_porcentaje'] = Variable<double>(utilidadPorcentaje);
    map['iva_porcentaje'] = Variable<double>(ivaPorcentaje);
    map['estado'] = Variable<String>(estado);
    return map;
  }

  ProyectosCompanion toCompanion(bool nullToAbsent) {
    return ProyectosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      cliente: cliente == null && nullToAbsent
          ? const Value.absent()
          : Value(cliente),
      ubicacion: ubicacion == null && nullToAbsent
          ? const Value.absent()
          : Value(ubicacion),
      latitud: latitud == null && nullToAbsent
          ? const Value.absent()
          : Value(latitud),
      longitud: longitud == null && nullToAbsent
          ? const Value.absent()
          : Value(longitud),
      fechaCreacion: Value(fechaCreacion),
      incluirMateriales: Value(incluirMateriales),
      incluirManoObra: Value(incluirManoObra),
      incluirEquipos: Value(incluirEquipos),
      incluirSubcontratos: Value(incluirSubcontratos),
      leyesSocialesPorcentaje: Value(leyesSocialesPorcentaje),
      desgasteHerramientasPorcentaje: Value(desgasteHerramientasPorcentaje),
      gastosGeneralesPorcentaje: Value(gastosGeneralesPorcentaje),
      utilidadPorcentaje: Value(utilidadPorcentaje),
      ivaPorcentaje: Value(ivaPorcentaje),
      estado: Value(estado),
    );
  }

  factory Proyecto.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Proyecto(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      cliente: serializer.fromJson<String?>(json['cliente']),
      ubicacion: serializer.fromJson<String?>(json['ubicacion']),
      latitud: serializer.fromJson<double?>(json['latitud']),
      longitud: serializer.fromJson<double?>(json['longitud']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      incluirMateriales: serializer.fromJson<bool>(json['incluirMateriales']),
      incluirManoObra: serializer.fromJson<bool>(json['incluirManoObra']),
      incluirEquipos: serializer.fromJson<bool>(json['incluirEquipos']),
      incluirSubcontratos:
          serializer.fromJson<bool>(json['incluirSubcontratos']),
      leyesSocialesPorcentaje:
          serializer.fromJson<double>(json['leyesSocialesPorcentaje']),
      desgasteHerramientasPorcentaje:
          serializer.fromJson<double>(json['desgasteHerramientasPorcentaje']),
      gastosGeneralesPorcentaje:
          serializer.fromJson<double>(json['gastosGeneralesPorcentaje']),
      utilidadPorcentaje:
          serializer.fromJson<double>(json['utilidadPorcentaje']),
      ivaPorcentaje: serializer.fromJson<double>(json['ivaPorcentaje']),
      estado: serializer.fromJson<String>(json['estado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'cliente': serializer.toJson<String?>(cliente),
      'ubicacion': serializer.toJson<String?>(ubicacion),
      'latitud': serializer.toJson<double?>(latitud),
      'longitud': serializer.toJson<double?>(longitud),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'incluirMateriales': serializer.toJson<bool>(incluirMateriales),
      'incluirManoObra': serializer.toJson<bool>(incluirManoObra),
      'incluirEquipos': serializer.toJson<bool>(incluirEquipos),
      'incluirSubcontratos': serializer.toJson<bool>(incluirSubcontratos),
      'leyesSocialesPorcentaje':
          serializer.toJson<double>(leyesSocialesPorcentaje),
      'desgasteHerramientasPorcentaje':
          serializer.toJson<double>(desgasteHerramientasPorcentaje),
      'gastosGeneralesPorcentaje':
          serializer.toJson<double>(gastosGeneralesPorcentaje),
      'utilidadPorcentaje': serializer.toJson<double>(utilidadPorcentaje),
      'ivaPorcentaje': serializer.toJson<double>(ivaPorcentaje),
      'estado': serializer.toJson<String>(estado),
    };
  }

  Proyecto copyWith(
          {int? id,
          String? nombre,
          Value<String?> cliente = const Value.absent(),
          Value<String?> ubicacion = const Value.absent(),
          Value<double?> latitud = const Value.absent(),
          Value<double?> longitud = const Value.absent(),
          DateTime? fechaCreacion,
          bool? incluirMateriales,
          bool? incluirManoObra,
          bool? incluirEquipos,
          bool? incluirSubcontratos,
          double? leyesSocialesPorcentaje,
          double? desgasteHerramientasPorcentaje,
          double? gastosGeneralesPorcentaje,
          double? utilidadPorcentaje,
          double? ivaPorcentaje,
          String? estado}) =>
      Proyecto(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        cliente: cliente.present ? cliente.value : this.cliente,
        ubicacion: ubicacion.present ? ubicacion.value : this.ubicacion,
        latitud: latitud.present ? latitud.value : this.latitud,
        longitud: longitud.present ? longitud.value : this.longitud,
        fechaCreacion: fechaCreacion ?? this.fechaCreacion,
        incluirMateriales: incluirMateriales ?? this.incluirMateriales,
        incluirManoObra: incluirManoObra ?? this.incluirManoObra,
        incluirEquipos: incluirEquipos ?? this.incluirEquipos,
        incluirSubcontratos: incluirSubcontratos ?? this.incluirSubcontratos,
        leyesSocialesPorcentaje:
            leyesSocialesPorcentaje ?? this.leyesSocialesPorcentaje,
        desgasteHerramientasPorcentaje: desgasteHerramientasPorcentaje ??
            this.desgasteHerramientasPorcentaje,
        gastosGeneralesPorcentaje:
            gastosGeneralesPorcentaje ?? this.gastosGeneralesPorcentaje,
        utilidadPorcentaje: utilidadPorcentaje ?? this.utilidadPorcentaje,
        ivaPorcentaje: ivaPorcentaje ?? this.ivaPorcentaje,
        estado: estado ?? this.estado,
      );
  Proyecto copyWithCompanion(ProyectosCompanion data) {
    return Proyecto(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      cliente: data.cliente.present ? data.cliente.value : this.cliente,
      ubicacion: data.ubicacion.present ? data.ubicacion.value : this.ubicacion,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      incluirMateriales: data.incluirMateriales.present
          ? data.incluirMateriales.value
          : this.incluirMateriales,
      incluirManoObra: data.incluirManoObra.present
          ? data.incluirManoObra.value
          : this.incluirManoObra,
      incluirEquipos: data.incluirEquipos.present
          ? data.incluirEquipos.value
          : this.incluirEquipos,
      incluirSubcontratos: data.incluirSubcontratos.present
          ? data.incluirSubcontratos.value
          : this.incluirSubcontratos,
      leyesSocialesPorcentaje: data.leyesSocialesPorcentaje.present
          ? data.leyesSocialesPorcentaje.value
          : this.leyesSocialesPorcentaje,
      desgasteHerramientasPorcentaje:
          data.desgasteHerramientasPorcentaje.present
              ? data.desgasteHerramientasPorcentaje.value
              : this.desgasteHerramientasPorcentaje,
      gastosGeneralesPorcentaje: data.gastosGeneralesPorcentaje.present
          ? data.gastosGeneralesPorcentaje.value
          : this.gastosGeneralesPorcentaje,
      utilidadPorcentaje: data.utilidadPorcentaje.present
          ? data.utilidadPorcentaje.value
          : this.utilidadPorcentaje,
      ivaPorcentaje: data.ivaPorcentaje.present
          ? data.ivaPorcentaje.value
          : this.ivaPorcentaje,
      estado: data.estado.present ? data.estado.value : this.estado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Proyecto(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('cliente: $cliente, ')
          ..write('ubicacion: $ubicacion, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('incluirMateriales: $incluirMateriales, ')
          ..write('incluirManoObra: $incluirManoObra, ')
          ..write('incluirEquipos: $incluirEquipos, ')
          ..write('incluirSubcontratos: $incluirSubcontratos, ')
          ..write('leyesSocialesPorcentaje: $leyesSocialesPorcentaje, ')
          ..write(
              'desgasteHerramientasPorcentaje: $desgasteHerramientasPorcentaje, ')
          ..write('gastosGeneralesPorcentaje: $gastosGeneralesPorcentaje, ')
          ..write('utilidadPorcentaje: $utilidadPorcentaje, ')
          ..write('ivaPorcentaje: $ivaPorcentaje, ')
          ..write('estado: $estado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      nombre,
      cliente,
      ubicacion,
      latitud,
      longitud,
      fechaCreacion,
      incluirMateriales,
      incluirManoObra,
      incluirEquipos,
      incluirSubcontratos,
      leyesSocialesPorcentaje,
      desgasteHerramientasPorcentaje,
      gastosGeneralesPorcentaje,
      utilidadPorcentaje,
      ivaPorcentaje,
      estado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Proyecto &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.cliente == this.cliente &&
          other.ubicacion == this.ubicacion &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud &&
          other.fechaCreacion == this.fechaCreacion &&
          other.incluirMateriales == this.incluirMateriales &&
          other.incluirManoObra == this.incluirManoObra &&
          other.incluirEquipos == this.incluirEquipos &&
          other.incluirSubcontratos == this.incluirSubcontratos &&
          other.leyesSocialesPorcentaje == this.leyesSocialesPorcentaje &&
          other.desgasteHerramientasPorcentaje ==
              this.desgasteHerramientasPorcentaje &&
          other.gastosGeneralesPorcentaje == this.gastosGeneralesPorcentaje &&
          other.utilidadPorcentaje == this.utilidadPorcentaje &&
          other.ivaPorcentaje == this.ivaPorcentaje &&
          other.estado == this.estado);
}

class ProyectosCompanion extends UpdateCompanion<Proyecto> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String?> cliente;
  final Value<String?> ubicacion;
  final Value<double?> latitud;
  final Value<double?> longitud;
  final Value<DateTime> fechaCreacion;
  final Value<bool> incluirMateriales;
  final Value<bool> incluirManoObra;
  final Value<bool> incluirEquipos;
  final Value<bool> incluirSubcontratos;
  final Value<double> leyesSocialesPorcentaje;
  final Value<double> desgasteHerramientasPorcentaje;
  final Value<double> gastosGeneralesPorcentaje;
  final Value<double> utilidadPorcentaje;
  final Value<double> ivaPorcentaje;
  final Value<String> estado;
  const ProyectosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.cliente = const Value.absent(),
    this.ubicacion = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.incluirMateriales = const Value.absent(),
    this.incluirManoObra = const Value.absent(),
    this.incluirEquipos = const Value.absent(),
    this.incluirSubcontratos = const Value.absent(),
    this.leyesSocialesPorcentaje = const Value.absent(),
    this.desgasteHerramientasPorcentaje = const Value.absent(),
    this.gastosGeneralesPorcentaje = const Value.absent(),
    this.utilidadPorcentaje = const Value.absent(),
    this.ivaPorcentaje = const Value.absent(),
    this.estado = const Value.absent(),
  });
  ProyectosCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.cliente = const Value.absent(),
    this.ubicacion = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.incluirMateriales = const Value.absent(),
    this.incluirManoObra = const Value.absent(),
    this.incluirEquipos = const Value.absent(),
    this.incluirSubcontratos = const Value.absent(),
    this.leyesSocialesPorcentaje = const Value.absent(),
    this.desgasteHerramientasPorcentaje = const Value.absent(),
    this.gastosGeneralesPorcentaje = const Value.absent(),
    this.utilidadPorcentaje = const Value.absent(),
    this.ivaPorcentaje = const Value.absent(),
    this.estado = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<Proyecto> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? cliente,
    Expression<String>? ubicacion,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<DateTime>? fechaCreacion,
    Expression<bool>? incluirMateriales,
    Expression<bool>? incluirManoObra,
    Expression<bool>? incluirEquipos,
    Expression<bool>? incluirSubcontratos,
    Expression<double>? leyesSocialesPorcentaje,
    Expression<double>? desgasteHerramientasPorcentaje,
    Expression<double>? gastosGeneralesPorcentaje,
    Expression<double>? utilidadPorcentaje,
    Expression<double>? ivaPorcentaje,
    Expression<String>? estado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (cliente != null) 'cliente': cliente,
      if (ubicacion != null) 'ubicacion': ubicacion,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (incluirMateriales != null) 'incluir_materiales': incluirMateriales,
      if (incluirManoObra != null) 'incluir_mano_obra': incluirManoObra,
      if (incluirEquipos != null) 'incluir_equipos': incluirEquipos,
      if (incluirSubcontratos != null)
        'incluir_subcontratos': incluirSubcontratos,
      if (leyesSocialesPorcentaje != null)
        'leyes_sociales_porcentaje': leyesSocialesPorcentaje,
      if (desgasteHerramientasPorcentaje != null)
        'desgaste_herramientas_porcentaje': desgasteHerramientasPorcentaje,
      if (gastosGeneralesPorcentaje != null)
        'gastos_generales_porcentaje': gastosGeneralesPorcentaje,
      if (utilidadPorcentaje != null) 'utilidad_porcentaje': utilidadPorcentaje,
      if (ivaPorcentaje != null) 'iva_porcentaje': ivaPorcentaje,
      if (estado != null) 'estado': estado,
    });
  }

  ProyectosCompanion copyWith(
      {Value<int>? id,
      Value<String>? nombre,
      Value<String?>? cliente,
      Value<String?>? ubicacion,
      Value<double?>? latitud,
      Value<double?>? longitud,
      Value<DateTime>? fechaCreacion,
      Value<bool>? incluirMateriales,
      Value<bool>? incluirManoObra,
      Value<bool>? incluirEquipos,
      Value<bool>? incluirSubcontratos,
      Value<double>? leyesSocialesPorcentaje,
      Value<double>? desgasteHerramientasPorcentaje,
      Value<double>? gastosGeneralesPorcentaje,
      Value<double>? utilidadPorcentaje,
      Value<double>? ivaPorcentaje,
      Value<String>? estado}) {
    return ProyectosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      cliente: cliente ?? this.cliente,
      ubicacion: ubicacion ?? this.ubicacion,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      incluirMateriales: incluirMateriales ?? this.incluirMateriales,
      incluirManoObra: incluirManoObra ?? this.incluirManoObra,
      incluirEquipos: incluirEquipos ?? this.incluirEquipos,
      incluirSubcontratos: incluirSubcontratos ?? this.incluirSubcontratos,
      leyesSocialesPorcentaje:
          leyesSocialesPorcentaje ?? this.leyesSocialesPorcentaje,
      desgasteHerramientasPorcentaje:
          desgasteHerramientasPorcentaje ?? this.desgasteHerramientasPorcentaje,
      gastosGeneralesPorcentaje:
          gastosGeneralesPorcentaje ?? this.gastosGeneralesPorcentaje,
      utilidadPorcentaje: utilidadPorcentaje ?? this.utilidadPorcentaje,
      ivaPorcentaje: ivaPorcentaje ?? this.ivaPorcentaje,
      estado: estado ?? this.estado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (cliente.present) {
      map['cliente'] = Variable<String>(cliente.value);
    }
    if (ubicacion.present) {
      map['ubicacion'] = Variable<String>(ubicacion.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (incluirMateriales.present) {
      map['incluir_materiales'] = Variable<bool>(incluirMateriales.value);
    }
    if (incluirManoObra.present) {
      map['incluir_mano_obra'] = Variable<bool>(incluirManoObra.value);
    }
    if (incluirEquipos.present) {
      map['incluir_equipos'] = Variable<bool>(incluirEquipos.value);
    }
    if (incluirSubcontratos.present) {
      map['incluir_subcontratos'] = Variable<bool>(incluirSubcontratos.value);
    }
    if (leyesSocialesPorcentaje.present) {
      map['leyes_sociales_porcentaje'] =
          Variable<double>(leyesSocialesPorcentaje.value);
    }
    if (desgasteHerramientasPorcentaje.present) {
      map['desgaste_herramientas_porcentaje'] =
          Variable<double>(desgasteHerramientasPorcentaje.value);
    }
    if (gastosGeneralesPorcentaje.present) {
      map['gastos_generales_porcentaje'] =
          Variable<double>(gastosGeneralesPorcentaje.value);
    }
    if (utilidadPorcentaje.present) {
      map['utilidad_porcentaje'] = Variable<double>(utilidadPorcentaje.value);
    }
    if (ivaPorcentaje.present) {
      map['iva_porcentaje'] = Variable<double>(ivaPorcentaje.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProyectosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('cliente: $cliente, ')
          ..write('ubicacion: $ubicacion, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('incluirMateriales: $incluirMateriales, ')
          ..write('incluirManoObra: $incluirManoObra, ')
          ..write('incluirEquipos: $incluirEquipos, ')
          ..write('incluirSubcontratos: $incluirSubcontratos, ')
          ..write('leyesSocialesPorcentaje: $leyesSocialesPorcentaje, ')
          ..write(
              'desgasteHerramientasPorcentaje: $desgasteHerramientasPorcentaje, ')
          ..write('gastosGeneralesPorcentaje: $gastosGeneralesPorcentaje, ')
          ..write('utilidadPorcentaje: $utilidadPorcentaje, ')
          ..write('ivaPorcentaje: $ivaPorcentaje, ')
          ..write('estado: $estado')
          ..write(')'))
        .toString();
  }
}

class $ProyectoPartidasTable extends ProyectoPartidas
    with TableInfo<$ProyectoPartidasTable, ProyectoPartida> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProyectoPartidasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _proyectoIdMeta =
      const VerificationMeta('proyectoId');
  @override
  late final GeneratedColumn<int> proyectoId = GeneratedColumn<int>(
      'proyecto_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES proyectos (id) ON DELETE CASCADE'));
  static const VerificationMeta _partidaMaestroIdMeta =
      const VerificationMeta('partidaMaestroId');
  @override
  late final GeneratedColumn<int> partidaMaestroId = GeneratedColumn<int>(
      'partida_maestro_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES partidas_maestro (id)'));
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
      'item', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unidadMeta = const VerificationMeta('unidad');
  @override
  late final GeneratedColumn<String> unidad = GeneratedColumn<String>(
      'unidad', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _precioUnitarioManualMeta =
      const VerificationMeta('precioUnitarioManual');
  @override
  late final GeneratedColumn<int> precioUnitarioManual = GeneratedColumn<int>(
      'precio_unitario_manual', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        proyectoId,
        partidaMaestroId,
        item,
        nombre,
        unidad,
        precioUnitarioManual
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proyecto_partidas';
  @override
  VerificationContext validateIntegrity(Insertable<ProyectoPartida> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('proyecto_id')) {
      context.handle(
          _proyectoIdMeta,
          proyectoId.isAcceptableOrUnknown(
              data['proyecto_id']!, _proyectoIdMeta));
    } else if (isInserting) {
      context.missing(_proyectoIdMeta);
    }
    if (data.containsKey('partida_maestro_id')) {
      context.handle(
          _partidaMaestroIdMeta,
          partidaMaestroId.isAcceptableOrUnknown(
              data['partida_maestro_id']!, _partidaMaestroIdMeta));
    }
    if (data.containsKey('item')) {
      context.handle(
          _itemMeta, item.isAcceptableOrUnknown(data['item']!, _itemMeta));
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('unidad')) {
      context.handle(_unidadMeta,
          unidad.isAcceptableOrUnknown(data['unidad']!, _unidadMeta));
    } else if (isInserting) {
      context.missing(_unidadMeta);
    }
    if (data.containsKey('precio_unitario_manual')) {
      context.handle(
          _precioUnitarioManualMeta,
          precioUnitarioManual.isAcceptableOrUnknown(
              data['precio_unitario_manual']!, _precioUnitarioManualMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProyectoPartida map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProyectoPartida(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      proyectoId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}proyecto_id'])!,
      partidaMaestroId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}partida_maestro_id']),
      item: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}item'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      unidad: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unidad'])!,
      precioUnitarioManual: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}precio_unitario_manual']),
    );
  }

  @override
  $ProyectoPartidasTable createAlias(String alias) {
    return $ProyectoPartidasTable(attachedDatabase, alias);
  }
}

class ProyectoPartida extends DataClass implements Insertable<ProyectoPartida> {
  final int id;
  final int proyectoId;
  final int? partidaMaestroId;
  final String item;
  final String nombre;
  final String unidad;
  final int? precioUnitarioManual;
  const ProyectoPartida(
      {required this.id,
      required this.proyectoId,
      this.partidaMaestroId,
      required this.item,
      required this.nombre,
      required this.unidad,
      this.precioUnitarioManual});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['proyecto_id'] = Variable<int>(proyectoId);
    if (!nullToAbsent || partidaMaestroId != null) {
      map['partida_maestro_id'] = Variable<int>(partidaMaestroId);
    }
    map['item'] = Variable<String>(item);
    map['nombre'] = Variable<String>(nombre);
    map['unidad'] = Variable<String>(unidad);
    if (!nullToAbsent || precioUnitarioManual != null) {
      map['precio_unitario_manual'] = Variable<int>(precioUnitarioManual);
    }
    return map;
  }

  ProyectoPartidasCompanion toCompanion(bool nullToAbsent) {
    return ProyectoPartidasCompanion(
      id: Value(id),
      proyectoId: Value(proyectoId),
      partidaMaestroId: partidaMaestroId == null && nullToAbsent
          ? const Value.absent()
          : Value(partidaMaestroId),
      item: Value(item),
      nombre: Value(nombre),
      unidad: Value(unidad),
      precioUnitarioManual: precioUnitarioManual == null && nullToAbsent
          ? const Value.absent()
          : Value(precioUnitarioManual),
    );
  }

  factory ProyectoPartida.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProyectoPartida(
      id: serializer.fromJson<int>(json['id']),
      proyectoId: serializer.fromJson<int>(json['proyectoId']),
      partidaMaestroId: serializer.fromJson<int?>(json['partidaMaestroId']),
      item: serializer.fromJson<String>(json['item']),
      nombre: serializer.fromJson<String>(json['nombre']),
      unidad: serializer.fromJson<String>(json['unidad']),
      precioUnitarioManual:
          serializer.fromJson<int?>(json['precioUnitarioManual']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'proyectoId': serializer.toJson<int>(proyectoId),
      'partidaMaestroId': serializer.toJson<int?>(partidaMaestroId),
      'item': serializer.toJson<String>(item),
      'nombre': serializer.toJson<String>(nombre),
      'unidad': serializer.toJson<String>(unidad),
      'precioUnitarioManual': serializer.toJson<int?>(precioUnitarioManual),
    };
  }

  ProyectoPartida copyWith(
          {int? id,
          int? proyectoId,
          Value<int?> partidaMaestroId = const Value.absent(),
          String? item,
          String? nombre,
          String? unidad,
          Value<int?> precioUnitarioManual = const Value.absent()}) =>
      ProyectoPartida(
        id: id ?? this.id,
        proyectoId: proyectoId ?? this.proyectoId,
        partidaMaestroId: partidaMaestroId.present
            ? partidaMaestroId.value
            : this.partidaMaestroId,
        item: item ?? this.item,
        nombre: nombre ?? this.nombre,
        unidad: unidad ?? this.unidad,
        precioUnitarioManual: precioUnitarioManual.present
            ? precioUnitarioManual.value
            : this.precioUnitarioManual,
      );
  ProyectoPartida copyWithCompanion(ProyectoPartidasCompanion data) {
    return ProyectoPartida(
      id: data.id.present ? data.id.value : this.id,
      proyectoId:
          data.proyectoId.present ? data.proyectoId.value : this.proyectoId,
      partidaMaestroId: data.partidaMaestroId.present
          ? data.partidaMaestroId.value
          : this.partidaMaestroId,
      item: data.item.present ? data.item.value : this.item,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      precioUnitarioManual: data.precioUnitarioManual.present
          ? data.precioUnitarioManual.value
          : this.precioUnitarioManual,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProyectoPartida(')
          ..write('id: $id, ')
          ..write('proyectoId: $proyectoId, ')
          ..write('partidaMaestroId: $partidaMaestroId, ')
          ..write('item: $item, ')
          ..write('nombre: $nombre, ')
          ..write('unidad: $unidad, ')
          ..write('precioUnitarioManual: $precioUnitarioManual')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, proyectoId, partidaMaestroId, item,
      nombre, unidad, precioUnitarioManual);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProyectoPartida &&
          other.id == this.id &&
          other.proyectoId == this.proyectoId &&
          other.partidaMaestroId == this.partidaMaestroId &&
          other.item == this.item &&
          other.nombre == this.nombre &&
          other.unidad == this.unidad &&
          other.precioUnitarioManual == this.precioUnitarioManual);
}

class ProyectoPartidasCompanion extends UpdateCompanion<ProyectoPartida> {
  final Value<int> id;
  final Value<int> proyectoId;
  final Value<int?> partidaMaestroId;
  final Value<String> item;
  final Value<String> nombre;
  final Value<String> unidad;
  final Value<int?> precioUnitarioManual;
  const ProyectoPartidasCompanion({
    this.id = const Value.absent(),
    this.proyectoId = const Value.absent(),
    this.partidaMaestroId = const Value.absent(),
    this.item = const Value.absent(),
    this.nombre = const Value.absent(),
    this.unidad = const Value.absent(),
    this.precioUnitarioManual = const Value.absent(),
  });
  ProyectoPartidasCompanion.insert({
    this.id = const Value.absent(),
    required int proyectoId,
    this.partidaMaestroId = const Value.absent(),
    required String item,
    required String nombre,
    required String unidad,
    this.precioUnitarioManual = const Value.absent(),
  })  : proyectoId = Value(proyectoId),
        item = Value(item),
        nombre = Value(nombre),
        unidad = Value(unidad);
  static Insertable<ProyectoPartida> custom({
    Expression<int>? id,
    Expression<int>? proyectoId,
    Expression<int>? partidaMaestroId,
    Expression<String>? item,
    Expression<String>? nombre,
    Expression<String>? unidad,
    Expression<int>? precioUnitarioManual,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (proyectoId != null) 'proyecto_id': proyectoId,
      if (partidaMaestroId != null) 'partida_maestro_id': partidaMaestroId,
      if (item != null) 'item': item,
      if (nombre != null) 'nombre': nombre,
      if (unidad != null) 'unidad': unidad,
      if (precioUnitarioManual != null)
        'precio_unitario_manual': precioUnitarioManual,
    });
  }

  ProyectoPartidasCompanion copyWith(
      {Value<int>? id,
      Value<int>? proyectoId,
      Value<int?>? partidaMaestroId,
      Value<String>? item,
      Value<String>? nombre,
      Value<String>? unidad,
      Value<int?>? precioUnitarioManual}) {
    return ProyectoPartidasCompanion(
      id: id ?? this.id,
      proyectoId: proyectoId ?? this.proyectoId,
      partidaMaestroId: partidaMaestroId ?? this.partidaMaestroId,
      item: item ?? this.item,
      nombre: nombre ?? this.nombre,
      unidad: unidad ?? this.unidad,
      precioUnitarioManual: precioUnitarioManual ?? this.precioUnitarioManual,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (proyectoId.present) {
      map['proyecto_id'] = Variable<int>(proyectoId.value);
    }
    if (partidaMaestroId.present) {
      map['partida_maestro_id'] = Variable<int>(partidaMaestroId.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(unidad.value);
    }
    if (precioUnitarioManual.present) {
      map['precio_unitario_manual'] = Variable<int>(precioUnitarioManual.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProyectoPartidasCompanion(')
          ..write('id: $id, ')
          ..write('proyectoId: $proyectoId, ')
          ..write('partidaMaestroId: $partidaMaestroId, ')
          ..write('item: $item, ')
          ..write('nombre: $nombre, ')
          ..write('unidad: $unidad, ')
          ..write('precioUnitarioManual: $precioUnitarioManual')
          ..write(')'))
        .toString();
  }
}

class $ProyectoApuItemsTable extends ProyectoApuItems
    with TableInfo<$ProyectoApuItemsTable, ProyectoApuItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProyectoApuItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _proyectoPartidaIdMeta =
      const VerificationMeta('proyectoPartidaId');
  @override
  late final GeneratedColumn<int> proyectoPartidaId = GeneratedColumn<int>(
      'proyecto_partida_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES proyecto_partidas (id) ON DELETE CASCADE'));
  static const VerificationMeta _insumoOriginalIdMeta =
      const VerificationMeta('insumoOriginalId');
  @override
  late final GeneratedColumn<int> insumoOriginalId = GeneratedColumn<int>(
      'insumo_original_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _nombreInsumoMeta =
      const VerificationMeta('nombreInsumo');
  @override
  late final GeneratedColumn<String> nombreInsumo = GeneratedColumn<String>(
      'nombre_insumo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
      'tipo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unidadMeta = const VerificationMeta('unidad');
  @override
  late final GeneratedColumn<String> unidad = GeneratedColumn<String>(
      'unidad', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _precioNetoCongeladoMeta =
      const VerificationMeta('precioNetoCongelado');
  @override
  late final GeneratedColumn<int> precioNetoCongelado = GeneratedColumn<int>(
      'precio_neto_congelado', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _rendimientoMeta =
      const VerificationMeta('rendimiento');
  @override
  late final GeneratedColumn<double> rendimiento = GeneratedColumn<double>(
      'rendimiento', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _perdidaPorcentajeMeta =
      const VerificationMeta('perdidaPorcentaje');
  @override
  late final GeneratedColumn<double> perdidaPorcentaje =
      GeneratedColumn<double>('perdida_porcentaje', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        proyectoPartidaId,
        insumoOriginalId,
        nombreInsumo,
        tipo,
        unidad,
        precioNetoCongelado,
        rendimiento,
        perdidaPorcentaje
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proyecto_apu_items';
  @override
  VerificationContext validateIntegrity(Insertable<ProyectoApuItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('proyecto_partida_id')) {
      context.handle(
          _proyectoPartidaIdMeta,
          proyectoPartidaId.isAcceptableOrUnknown(
              data['proyecto_partida_id']!, _proyectoPartidaIdMeta));
    } else if (isInserting) {
      context.missing(_proyectoPartidaIdMeta);
    }
    if (data.containsKey('insumo_original_id')) {
      context.handle(
          _insumoOriginalIdMeta,
          insumoOriginalId.isAcceptableOrUnknown(
              data['insumo_original_id']!, _insumoOriginalIdMeta));
    }
    if (data.containsKey('nombre_insumo')) {
      context.handle(
          _nombreInsumoMeta,
          nombreInsumo.isAcceptableOrUnknown(
              data['nombre_insumo']!, _nombreInsumoMeta));
    } else if (isInserting) {
      context.missing(_nombreInsumoMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
          _tipoMeta, tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta));
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('unidad')) {
      context.handle(_unidadMeta,
          unidad.isAcceptableOrUnknown(data['unidad']!, _unidadMeta));
    } else if (isInserting) {
      context.missing(_unidadMeta);
    }
    if (data.containsKey('precio_neto_congelado')) {
      context.handle(
          _precioNetoCongeladoMeta,
          precioNetoCongelado.isAcceptableOrUnknown(
              data['precio_neto_congelado']!, _precioNetoCongeladoMeta));
    } else if (isInserting) {
      context.missing(_precioNetoCongeladoMeta);
    }
    if (data.containsKey('rendimiento')) {
      context.handle(
          _rendimientoMeta,
          rendimiento.isAcceptableOrUnknown(
              data['rendimiento']!, _rendimientoMeta));
    } else if (isInserting) {
      context.missing(_rendimientoMeta);
    }
    if (data.containsKey('perdida_porcentaje')) {
      context.handle(
          _perdidaPorcentajeMeta,
          perdidaPorcentaje.isAcceptableOrUnknown(
              data['perdida_porcentaje']!, _perdidaPorcentajeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProyectoApuItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProyectoApuItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      proyectoPartidaId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}proyecto_partida_id'])!,
      insumoOriginalId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}insumo_original_id']),
      nombreInsumo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre_insumo'])!,
      tipo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      unidad: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unidad'])!,
      precioNetoCongelado: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}precio_neto_congelado'])!,
      rendimiento: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rendimiento'])!,
      perdidaPorcentaje: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}perdida_porcentaje'])!,
    );
  }

  @override
  $ProyectoApuItemsTable createAlias(String alias) {
    return $ProyectoApuItemsTable(attachedDatabase, alias);
  }
}

class ProyectoApuItem extends DataClass implements Insertable<ProyectoApuItem> {
  final int id;
  final int proyectoPartidaId;
  final int? insumoOriginalId;
  final String nombreInsumo;
  final String tipo;
  final String unidad;
  final int precioNetoCongelado;
  final double rendimiento;
  final double perdidaPorcentaje;
  const ProyectoApuItem(
      {required this.id,
      required this.proyectoPartidaId,
      this.insumoOriginalId,
      required this.nombreInsumo,
      required this.tipo,
      required this.unidad,
      required this.precioNetoCongelado,
      required this.rendimiento,
      required this.perdidaPorcentaje});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['proyecto_partida_id'] = Variable<int>(proyectoPartidaId);
    if (!nullToAbsent || insumoOriginalId != null) {
      map['insumo_original_id'] = Variable<int>(insumoOriginalId);
    }
    map['nombre_insumo'] = Variable<String>(nombreInsumo);
    map['tipo'] = Variable<String>(tipo);
    map['unidad'] = Variable<String>(unidad);
    map['precio_neto_congelado'] = Variable<int>(precioNetoCongelado);
    map['rendimiento'] = Variable<double>(rendimiento);
    map['perdida_porcentaje'] = Variable<double>(perdidaPorcentaje);
    return map;
  }

  ProyectoApuItemsCompanion toCompanion(bool nullToAbsent) {
    return ProyectoApuItemsCompanion(
      id: Value(id),
      proyectoPartidaId: Value(proyectoPartidaId),
      insumoOriginalId: insumoOriginalId == null && nullToAbsent
          ? const Value.absent()
          : Value(insumoOriginalId),
      nombreInsumo: Value(nombreInsumo),
      tipo: Value(tipo),
      unidad: Value(unidad),
      precioNetoCongelado: Value(precioNetoCongelado),
      rendimiento: Value(rendimiento),
      perdidaPorcentaje: Value(perdidaPorcentaje),
    );
  }

  factory ProyectoApuItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProyectoApuItem(
      id: serializer.fromJson<int>(json['id']),
      proyectoPartidaId: serializer.fromJson<int>(json['proyectoPartidaId']),
      insumoOriginalId: serializer.fromJson<int?>(json['insumoOriginalId']),
      nombreInsumo: serializer.fromJson<String>(json['nombreInsumo']),
      tipo: serializer.fromJson<String>(json['tipo']),
      unidad: serializer.fromJson<String>(json['unidad']),
      precioNetoCongelado:
          serializer.fromJson<int>(json['precioNetoCongelado']),
      rendimiento: serializer.fromJson<double>(json['rendimiento']),
      perdidaPorcentaje: serializer.fromJson<double>(json['perdidaPorcentaje']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'proyectoPartidaId': serializer.toJson<int>(proyectoPartidaId),
      'insumoOriginalId': serializer.toJson<int?>(insumoOriginalId),
      'nombreInsumo': serializer.toJson<String>(nombreInsumo),
      'tipo': serializer.toJson<String>(tipo),
      'unidad': serializer.toJson<String>(unidad),
      'precioNetoCongelado': serializer.toJson<int>(precioNetoCongelado),
      'rendimiento': serializer.toJson<double>(rendimiento),
      'perdidaPorcentaje': serializer.toJson<double>(perdidaPorcentaje),
    };
  }

  ProyectoApuItem copyWith(
          {int? id,
          int? proyectoPartidaId,
          Value<int?> insumoOriginalId = const Value.absent(),
          String? nombreInsumo,
          String? tipo,
          String? unidad,
          int? precioNetoCongelado,
          double? rendimiento,
          double? perdidaPorcentaje}) =>
      ProyectoApuItem(
        id: id ?? this.id,
        proyectoPartidaId: proyectoPartidaId ?? this.proyectoPartidaId,
        insumoOriginalId: insumoOriginalId.present
            ? insumoOriginalId.value
            : this.insumoOriginalId,
        nombreInsumo: nombreInsumo ?? this.nombreInsumo,
        tipo: tipo ?? this.tipo,
        unidad: unidad ?? this.unidad,
        precioNetoCongelado: precioNetoCongelado ?? this.precioNetoCongelado,
        rendimiento: rendimiento ?? this.rendimiento,
        perdidaPorcentaje: perdidaPorcentaje ?? this.perdidaPorcentaje,
      );
  ProyectoApuItem copyWithCompanion(ProyectoApuItemsCompanion data) {
    return ProyectoApuItem(
      id: data.id.present ? data.id.value : this.id,
      proyectoPartidaId: data.proyectoPartidaId.present
          ? data.proyectoPartidaId.value
          : this.proyectoPartidaId,
      insumoOriginalId: data.insumoOriginalId.present
          ? data.insumoOriginalId.value
          : this.insumoOriginalId,
      nombreInsumo: data.nombreInsumo.present
          ? data.nombreInsumo.value
          : this.nombreInsumo,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      precioNetoCongelado: data.precioNetoCongelado.present
          ? data.precioNetoCongelado.value
          : this.precioNetoCongelado,
      rendimiento:
          data.rendimiento.present ? data.rendimiento.value : this.rendimiento,
      perdidaPorcentaje: data.perdidaPorcentaje.present
          ? data.perdidaPorcentaje.value
          : this.perdidaPorcentaje,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProyectoApuItem(')
          ..write('id: $id, ')
          ..write('proyectoPartidaId: $proyectoPartidaId, ')
          ..write('insumoOriginalId: $insumoOriginalId, ')
          ..write('nombreInsumo: $nombreInsumo, ')
          ..write('tipo: $tipo, ')
          ..write('unidad: $unidad, ')
          ..write('precioNetoCongelado: $precioNetoCongelado, ')
          ..write('rendimiento: $rendimiento, ')
          ..write('perdidaPorcentaje: $perdidaPorcentaje')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      proyectoPartidaId,
      insumoOriginalId,
      nombreInsumo,
      tipo,
      unidad,
      precioNetoCongelado,
      rendimiento,
      perdidaPorcentaje);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProyectoApuItem &&
          other.id == this.id &&
          other.proyectoPartidaId == this.proyectoPartidaId &&
          other.insumoOriginalId == this.insumoOriginalId &&
          other.nombreInsumo == this.nombreInsumo &&
          other.tipo == this.tipo &&
          other.unidad == this.unidad &&
          other.precioNetoCongelado == this.precioNetoCongelado &&
          other.rendimiento == this.rendimiento &&
          other.perdidaPorcentaje == this.perdidaPorcentaje);
}

class ProyectoApuItemsCompanion extends UpdateCompanion<ProyectoApuItem> {
  final Value<int> id;
  final Value<int> proyectoPartidaId;
  final Value<int?> insumoOriginalId;
  final Value<String> nombreInsumo;
  final Value<String> tipo;
  final Value<String> unidad;
  final Value<int> precioNetoCongelado;
  final Value<double> rendimiento;
  final Value<double> perdidaPorcentaje;
  const ProyectoApuItemsCompanion({
    this.id = const Value.absent(),
    this.proyectoPartidaId = const Value.absent(),
    this.insumoOriginalId = const Value.absent(),
    this.nombreInsumo = const Value.absent(),
    this.tipo = const Value.absent(),
    this.unidad = const Value.absent(),
    this.precioNetoCongelado = const Value.absent(),
    this.rendimiento = const Value.absent(),
    this.perdidaPorcentaje = const Value.absent(),
  });
  ProyectoApuItemsCompanion.insert({
    this.id = const Value.absent(),
    required int proyectoPartidaId,
    this.insumoOriginalId = const Value.absent(),
    required String nombreInsumo,
    required String tipo,
    required String unidad,
    required int precioNetoCongelado,
    required double rendimiento,
    this.perdidaPorcentaje = const Value.absent(),
  })  : proyectoPartidaId = Value(proyectoPartidaId),
        nombreInsumo = Value(nombreInsumo),
        tipo = Value(tipo),
        unidad = Value(unidad),
        precioNetoCongelado = Value(precioNetoCongelado),
        rendimiento = Value(rendimiento);
  static Insertable<ProyectoApuItem> custom({
    Expression<int>? id,
    Expression<int>? proyectoPartidaId,
    Expression<int>? insumoOriginalId,
    Expression<String>? nombreInsumo,
    Expression<String>? tipo,
    Expression<String>? unidad,
    Expression<int>? precioNetoCongelado,
    Expression<double>? rendimiento,
    Expression<double>? perdidaPorcentaje,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (proyectoPartidaId != null) 'proyecto_partida_id': proyectoPartidaId,
      if (insumoOriginalId != null) 'insumo_original_id': insumoOriginalId,
      if (nombreInsumo != null) 'nombre_insumo': nombreInsumo,
      if (tipo != null) 'tipo': tipo,
      if (unidad != null) 'unidad': unidad,
      if (precioNetoCongelado != null)
        'precio_neto_congelado': precioNetoCongelado,
      if (rendimiento != null) 'rendimiento': rendimiento,
      if (perdidaPorcentaje != null) 'perdida_porcentaje': perdidaPorcentaje,
    });
  }

  ProyectoApuItemsCompanion copyWith(
      {Value<int>? id,
      Value<int>? proyectoPartidaId,
      Value<int?>? insumoOriginalId,
      Value<String>? nombreInsumo,
      Value<String>? tipo,
      Value<String>? unidad,
      Value<int>? precioNetoCongelado,
      Value<double>? rendimiento,
      Value<double>? perdidaPorcentaje}) {
    return ProyectoApuItemsCompanion(
      id: id ?? this.id,
      proyectoPartidaId: proyectoPartidaId ?? this.proyectoPartidaId,
      insumoOriginalId: insumoOriginalId ?? this.insumoOriginalId,
      nombreInsumo: nombreInsumo ?? this.nombreInsumo,
      tipo: tipo ?? this.tipo,
      unidad: unidad ?? this.unidad,
      precioNetoCongelado: precioNetoCongelado ?? this.precioNetoCongelado,
      rendimiento: rendimiento ?? this.rendimiento,
      perdidaPorcentaje: perdidaPorcentaje ?? this.perdidaPorcentaje,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (proyectoPartidaId.present) {
      map['proyecto_partida_id'] = Variable<int>(proyectoPartidaId.value);
    }
    if (insumoOriginalId.present) {
      map['insumo_original_id'] = Variable<int>(insumoOriginalId.value);
    }
    if (nombreInsumo.present) {
      map['nombre_insumo'] = Variable<String>(nombreInsumo.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(unidad.value);
    }
    if (precioNetoCongelado.present) {
      map['precio_neto_congelado'] = Variable<int>(precioNetoCongelado.value);
    }
    if (rendimiento.present) {
      map['rendimiento'] = Variable<double>(rendimiento.value);
    }
    if (perdidaPorcentaje.present) {
      map['perdida_porcentaje'] = Variable<double>(perdidaPorcentaje.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProyectoApuItemsCompanion(')
          ..write('id: $id, ')
          ..write('proyectoPartidaId: $proyectoPartidaId, ')
          ..write('insumoOriginalId: $insumoOriginalId, ')
          ..write('nombreInsumo: $nombreInsumo, ')
          ..write('tipo: $tipo, ')
          ..write('unidad: $unidad, ')
          ..write('precioNetoCongelado: $precioNetoCongelado, ')
          ..write('rendimiento: $rendimiento, ')
          ..write('perdidaPorcentaje: $perdidaPorcentaje')
          ..write(')'))
        .toString();
  }
}

class $MedicionesTable extends Mediciones
    with TableInfo<$MedicionesTable, Medicion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _proyectoPartidaIdMeta =
      const VerificationMeta('proyectoPartidaId');
  @override
  late final GeneratedColumn<int> proyectoPartidaId = GeneratedColumn<int>(
      'proyecto_partida_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES proyecto_partidas (id) ON DELETE CASCADE'));
  static const VerificationMeta _sectorMeta = const VerificationMeta('sector');
  @override
  late final GeneratedColumn<String> sector = GeneratedColumn<String>(
      'sector', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vecesMeta = const VerificationMeta('veces');
  @override
  late final GeneratedColumn<double> veces = GeneratedColumn<double>(
      'veces', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _largoMeta = const VerificationMeta('largo');
  @override
  late final GeneratedColumn<double> largo = GeneratedColumn<double>(
      'largo', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _anchoMeta = const VerificationMeta('ancho');
  @override
  late final GeneratedColumn<double> ancho = GeneratedColumn<double>(
      'ancho', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _altoMeta = const VerificationMeta('alto');
  @override
  late final GeneratedColumn<double> alto = GeneratedColumn<double>(
      'alto', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _esDescuentoMeta =
      const VerificationMeta('esDescuento');
  @override
  late final GeneratedColumn<bool> esDescuento = GeneratedColumn<bool>(
      'es_descuento', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("es_descuento" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _fotoPathMeta =
      const VerificationMeta('fotoPath');
  @override
  late final GeneratedColumn<String> fotoPath = GeneratedColumn<String>(
      'foto_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
      'nota', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        proyectoPartidaId,
        sector,
        veces,
        largo,
        ancho,
        alto,
        esDescuento,
        fotoPath,
        nota
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mediciones';
  @override
  VerificationContext validateIntegrity(Insertable<Medicion> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('proyecto_partida_id')) {
      context.handle(
          _proyectoPartidaIdMeta,
          proyectoPartidaId.isAcceptableOrUnknown(
              data['proyecto_partida_id']!, _proyectoPartidaIdMeta));
    } else if (isInserting) {
      context.missing(_proyectoPartidaIdMeta);
    }
    if (data.containsKey('sector')) {
      context.handle(_sectorMeta,
          sector.isAcceptableOrUnknown(data['sector']!, _sectorMeta));
    } else if (isInserting) {
      context.missing(_sectorMeta);
    }
    if (data.containsKey('veces')) {
      context.handle(
          _vecesMeta, veces.isAcceptableOrUnknown(data['veces']!, _vecesMeta));
    }
    if (data.containsKey('largo')) {
      context.handle(
          _largoMeta, largo.isAcceptableOrUnknown(data['largo']!, _largoMeta));
    }
    if (data.containsKey('ancho')) {
      context.handle(
          _anchoMeta, ancho.isAcceptableOrUnknown(data['ancho']!, _anchoMeta));
    }
    if (data.containsKey('alto')) {
      context.handle(
          _altoMeta, alto.isAcceptableOrUnknown(data['alto']!, _altoMeta));
    }
    if (data.containsKey('es_descuento')) {
      context.handle(
          _esDescuentoMeta,
          esDescuento.isAcceptableOrUnknown(
              data['es_descuento']!, _esDescuentoMeta));
    }
    if (data.containsKey('foto_path')) {
      context.handle(_fotoPathMeta,
          fotoPath.isAcceptableOrUnknown(data['foto_path']!, _fotoPathMeta));
    }
    if (data.containsKey('nota')) {
      context.handle(
          _notaMeta, nota.isAcceptableOrUnknown(data['nota']!, _notaMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medicion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medicion(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      proyectoPartidaId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}proyecto_partida_id'])!,
      sector: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sector'])!,
      veces: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}veces'])!,
      largo: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}largo']),
      ancho: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}ancho']),
      alto: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}alto']),
      esDescuento: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}es_descuento'])!,
      fotoPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}foto_path']),
      nota: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nota']),
    );
  }

  @override
  $MedicionesTable createAlias(String alias) {
    return $MedicionesTable(attachedDatabase, alias);
  }
}

class Medicion extends DataClass implements Insertable<Medicion> {
  final int id;
  final int proyectoPartidaId;
  final String sector;
  final double veces;
  final double? largo;
  final double? ancho;
  final double? alto;
  final bool esDescuento;
  final String? fotoPath;
  final String? nota;
  const Medicion(
      {required this.id,
      required this.proyectoPartidaId,
      required this.sector,
      required this.veces,
      this.largo,
      this.ancho,
      this.alto,
      required this.esDescuento,
      this.fotoPath,
      this.nota});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['proyecto_partida_id'] = Variable<int>(proyectoPartidaId);
    map['sector'] = Variable<String>(sector);
    map['veces'] = Variable<double>(veces);
    if (!nullToAbsent || largo != null) {
      map['largo'] = Variable<double>(largo);
    }
    if (!nullToAbsent || ancho != null) {
      map['ancho'] = Variable<double>(ancho);
    }
    if (!nullToAbsent || alto != null) {
      map['alto'] = Variable<double>(alto);
    }
    map['es_descuento'] = Variable<bool>(esDescuento);
    if (!nullToAbsent || fotoPath != null) {
      map['foto_path'] = Variable<String>(fotoPath);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    return map;
  }

  MedicionesCompanion toCompanion(bool nullToAbsent) {
    return MedicionesCompanion(
      id: Value(id),
      proyectoPartidaId: Value(proyectoPartidaId),
      sector: Value(sector),
      veces: Value(veces),
      largo:
          largo == null && nullToAbsent ? const Value.absent() : Value(largo),
      ancho:
          ancho == null && nullToAbsent ? const Value.absent() : Value(ancho),
      alto: alto == null && nullToAbsent ? const Value.absent() : Value(alto),
      esDescuento: Value(esDescuento),
      fotoPath: fotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoPath),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
    );
  }

  factory Medicion.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medicion(
      id: serializer.fromJson<int>(json['id']),
      proyectoPartidaId: serializer.fromJson<int>(json['proyectoPartidaId']),
      sector: serializer.fromJson<String>(json['sector']),
      veces: serializer.fromJson<double>(json['veces']),
      largo: serializer.fromJson<double?>(json['largo']),
      ancho: serializer.fromJson<double?>(json['ancho']),
      alto: serializer.fromJson<double?>(json['alto']),
      esDescuento: serializer.fromJson<bool>(json['esDescuento']),
      fotoPath: serializer.fromJson<String?>(json['fotoPath']),
      nota: serializer.fromJson<String?>(json['nota']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'proyectoPartidaId': serializer.toJson<int>(proyectoPartidaId),
      'sector': serializer.toJson<String>(sector),
      'veces': serializer.toJson<double>(veces),
      'largo': serializer.toJson<double?>(largo),
      'ancho': serializer.toJson<double?>(ancho),
      'alto': serializer.toJson<double?>(alto),
      'esDescuento': serializer.toJson<bool>(esDescuento),
      'fotoPath': serializer.toJson<String?>(fotoPath),
      'nota': serializer.toJson<String?>(nota),
    };
  }

  Medicion copyWith(
          {int? id,
          int? proyectoPartidaId,
          String? sector,
          double? veces,
          Value<double?> largo = const Value.absent(),
          Value<double?> ancho = const Value.absent(),
          Value<double?> alto = const Value.absent(),
          bool? esDescuento,
          Value<String?> fotoPath = const Value.absent(),
          Value<String?> nota = const Value.absent()}) =>
      Medicion(
        id: id ?? this.id,
        proyectoPartidaId: proyectoPartidaId ?? this.proyectoPartidaId,
        sector: sector ?? this.sector,
        veces: veces ?? this.veces,
        largo: largo.present ? largo.value : this.largo,
        ancho: ancho.present ? ancho.value : this.ancho,
        alto: alto.present ? alto.value : this.alto,
        esDescuento: esDescuento ?? this.esDescuento,
        fotoPath: fotoPath.present ? fotoPath.value : this.fotoPath,
        nota: nota.present ? nota.value : this.nota,
      );
  Medicion copyWithCompanion(MedicionesCompanion data) {
    return Medicion(
      id: data.id.present ? data.id.value : this.id,
      proyectoPartidaId: data.proyectoPartidaId.present
          ? data.proyectoPartidaId.value
          : this.proyectoPartidaId,
      sector: data.sector.present ? data.sector.value : this.sector,
      veces: data.veces.present ? data.veces.value : this.veces,
      largo: data.largo.present ? data.largo.value : this.largo,
      ancho: data.ancho.present ? data.ancho.value : this.ancho,
      alto: data.alto.present ? data.alto.value : this.alto,
      esDescuento:
          data.esDescuento.present ? data.esDescuento.value : this.esDescuento,
      fotoPath: data.fotoPath.present ? data.fotoPath.value : this.fotoPath,
      nota: data.nota.present ? data.nota.value : this.nota,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medicion(')
          ..write('id: $id, ')
          ..write('proyectoPartidaId: $proyectoPartidaId, ')
          ..write('sector: $sector, ')
          ..write('veces: $veces, ')
          ..write('largo: $largo, ')
          ..write('ancho: $ancho, ')
          ..write('alto: $alto, ')
          ..write('esDescuento: $esDescuento, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, proyectoPartidaId, sector, veces, largo,
      ancho, alto, esDescuento, fotoPath, nota);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medicion &&
          other.id == this.id &&
          other.proyectoPartidaId == this.proyectoPartidaId &&
          other.sector == this.sector &&
          other.veces == this.veces &&
          other.largo == this.largo &&
          other.ancho == this.ancho &&
          other.alto == this.alto &&
          other.esDescuento == this.esDescuento &&
          other.fotoPath == this.fotoPath &&
          other.nota == this.nota);
}

class MedicionesCompanion extends UpdateCompanion<Medicion> {
  final Value<int> id;
  final Value<int> proyectoPartidaId;
  final Value<String> sector;
  final Value<double> veces;
  final Value<double?> largo;
  final Value<double?> ancho;
  final Value<double?> alto;
  final Value<bool> esDescuento;
  final Value<String?> fotoPath;
  final Value<String?> nota;
  const MedicionesCompanion({
    this.id = const Value.absent(),
    this.proyectoPartidaId = const Value.absent(),
    this.sector = const Value.absent(),
    this.veces = const Value.absent(),
    this.largo = const Value.absent(),
    this.ancho = const Value.absent(),
    this.alto = const Value.absent(),
    this.esDescuento = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.nota = const Value.absent(),
  });
  MedicionesCompanion.insert({
    this.id = const Value.absent(),
    required int proyectoPartidaId,
    required String sector,
    this.veces = const Value.absent(),
    this.largo = const Value.absent(),
    this.ancho = const Value.absent(),
    this.alto = const Value.absent(),
    this.esDescuento = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.nota = const Value.absent(),
  })  : proyectoPartidaId = Value(proyectoPartidaId),
        sector = Value(sector);
  static Insertable<Medicion> custom({
    Expression<int>? id,
    Expression<int>? proyectoPartidaId,
    Expression<String>? sector,
    Expression<double>? veces,
    Expression<double>? largo,
    Expression<double>? ancho,
    Expression<double>? alto,
    Expression<bool>? esDescuento,
    Expression<String>? fotoPath,
    Expression<String>? nota,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (proyectoPartidaId != null) 'proyecto_partida_id': proyectoPartidaId,
      if (sector != null) 'sector': sector,
      if (veces != null) 'veces': veces,
      if (largo != null) 'largo': largo,
      if (ancho != null) 'ancho': ancho,
      if (alto != null) 'alto': alto,
      if (esDescuento != null) 'es_descuento': esDescuento,
      if (fotoPath != null) 'foto_path': fotoPath,
      if (nota != null) 'nota': nota,
    });
  }

  MedicionesCompanion copyWith(
      {Value<int>? id,
      Value<int>? proyectoPartidaId,
      Value<String>? sector,
      Value<double>? veces,
      Value<double?>? largo,
      Value<double?>? ancho,
      Value<double?>? alto,
      Value<bool>? esDescuento,
      Value<String?>? fotoPath,
      Value<String?>? nota}) {
    return MedicionesCompanion(
      id: id ?? this.id,
      proyectoPartidaId: proyectoPartidaId ?? this.proyectoPartidaId,
      sector: sector ?? this.sector,
      veces: veces ?? this.veces,
      largo: largo ?? this.largo,
      ancho: ancho ?? this.ancho,
      alto: alto ?? this.alto,
      esDescuento: esDescuento ?? this.esDescuento,
      fotoPath: fotoPath ?? this.fotoPath,
      nota: nota ?? this.nota,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (proyectoPartidaId.present) {
      map['proyecto_partida_id'] = Variable<int>(proyectoPartidaId.value);
    }
    if (sector.present) {
      map['sector'] = Variable<String>(sector.value);
    }
    if (veces.present) {
      map['veces'] = Variable<double>(veces.value);
    }
    if (largo.present) {
      map['largo'] = Variable<double>(largo.value);
    }
    if (ancho.present) {
      map['ancho'] = Variable<double>(ancho.value);
    }
    if (alto.present) {
      map['alto'] = Variable<double>(alto.value);
    }
    if (esDescuento.present) {
      map['es_descuento'] = Variable<bool>(esDescuento.value);
    }
    if (fotoPath.present) {
      map['foto_path'] = Variable<String>(fotoPath.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicionesCompanion(')
          ..write('id: $id, ')
          ..write('proyectoPartidaId: $proyectoPartidaId, ')
          ..write('sector: $sector, ')
          ..write('veces: $veces, ')
          ..write('largo: $largo, ')
          ..write('ancho: $ancho, ')
          ..write('alto: $alto, ')
          ..write('esDescuento: $esDescuento, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $InsumosTable insumos = $InsumosTable(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $PartidasMaestroTable partidasMaestro =
      $PartidasMaestroTable(this);
  late final $ApuMaestroTable apuMaestro = $ApuMaestroTable(this);
  late final $ProyectosTable proyectos = $ProyectosTable(this);
  late final $ProyectoPartidasTable proyectoPartidas =
      $ProyectoPartidasTable(this);
  late final $ProyectoApuItemsTable proyectoApuItems =
      $ProyectoApuItemsTable(this);
  late final $MedicionesTable mediciones = $MedicionesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        insumos,
        categorias,
        partidasMaestro,
        apuMaestro,
        proyectos,
        proyectoPartidas,
        proyectoApuItems,
        mediciones
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('partidas_maestro',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('apu_maestro', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('proyectos',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('proyecto_partidas', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('proyecto_partidas',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('proyecto_apu_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('proyecto_partidas',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('mediciones', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$InsumosTableCreateCompanionBuilder = InsumosCompanion Function({
  Value<int> id,
  required String codigo,
  required String nombre,
  required String tipo,
  required String unidad,
  required int precioNeto,
  Value<DateTime> fechaActualizacion,
});
typedef $$InsumosTableUpdateCompanionBuilder = InsumosCompanion Function({
  Value<int> id,
  Value<String> codigo,
  Value<String> nombre,
  Value<String> tipo,
  Value<String> unidad,
  Value<int> precioNeto,
  Value<DateTime> fechaActualizacion,
});

final class $$InsumosTableReferences
    extends BaseReferences<_$AppDatabase, $InsumosTable, Insumo> {
  $$InsumosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ApuMaestroTable, List<ApuMaestroItem>>
      _apuMaestroRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.apuMaestro,
              aliasName: 'insumos__id__apu_maestro__insumo_id');

  $$ApuMaestroTableProcessedTableManager get apuMaestroRefs {
    final manager = $$ApuMaestroTableTableManager($_db, $_db.apuMaestro)
        .filter((f) => f.insumoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_apuMaestroRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$InsumosTableFilterComposer
    extends Composer<_$AppDatabase, $InsumosTable> {
  $$InsumosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get codigo => $composableBuilder(
      column: $table.codigo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unidad => $composableBuilder(
      column: $table.unidad, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get precioNeto => $composableBuilder(
      column: $table.precioNeto, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnFilters(column));

  Expression<bool> apuMaestroRefs(
      Expression<bool> Function($$ApuMaestroTableFilterComposer f) f) {
    final $$ApuMaestroTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.apuMaestro,
        getReferencedColumn: (t) => t.insumoId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ApuMaestroTableFilterComposer(
              $db: $db,
              $table: $db.apuMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$InsumosTableOrderingComposer
    extends Composer<_$AppDatabase, $InsumosTable> {
  $$InsumosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get codigo => $composableBuilder(
      column: $table.codigo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unidad => $composableBuilder(
      column: $table.unidad, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get precioNeto => $composableBuilder(
      column: $table.precioNeto, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion,
      builder: (column) => ColumnOrderings(column));
}

class $$InsumosTableAnnotationComposer
    extends Composer<_$AppDatabase, $InsumosTable> {
  $$InsumosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<int> get precioNeto => $composableBuilder(
      column: $table.precioNeto, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
      column: $table.fechaActualizacion, builder: (column) => column);

  Expression<T> apuMaestroRefs<T extends Object>(
      Expression<T> Function($$ApuMaestroTableAnnotationComposer a) f) {
    final $$ApuMaestroTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.apuMaestro,
        getReferencedColumn: (t) => t.insumoId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ApuMaestroTableAnnotationComposer(
              $db: $db,
              $table: $db.apuMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$InsumosTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InsumosTable,
    Insumo,
    $$InsumosTableFilterComposer,
    $$InsumosTableOrderingComposer,
    $$InsumosTableAnnotationComposer,
    $$InsumosTableCreateCompanionBuilder,
    $$InsumosTableUpdateCompanionBuilder,
    (Insumo, $$InsumosTableReferences),
    Insumo,
    PrefetchHooks Function({bool apuMaestroRefs})> {
  $$InsumosTableTableManager(_$AppDatabase db, $InsumosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InsumosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InsumosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InsumosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> codigo = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<String> tipo = const Value.absent(),
            Value<String> unidad = const Value.absent(),
            Value<int> precioNeto = const Value.absent(),
            Value<DateTime> fechaActualizacion = const Value.absent(),
          }) =>
              InsumosCompanion(
            id: id,
            codigo: codigo,
            nombre: nombre,
            tipo: tipo,
            unidad: unidad,
            precioNeto: precioNeto,
            fechaActualizacion: fechaActualizacion,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String codigo,
            required String nombre,
            required String tipo,
            required String unidad,
            required int precioNeto,
            Value<DateTime> fechaActualizacion = const Value.absent(),
          }) =>
              InsumosCompanion.insert(
            id: id,
            codigo: codigo,
            nombre: nombre,
            tipo: tipo,
            unidad: unidad,
            precioNeto: precioNeto,
            fechaActualizacion: fechaActualizacion,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$InsumosTable, Insumo>(table),
                    $$InsumosTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({apuMaestroRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (apuMaestroRefs) db.apuMaestro],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (apuMaestroRefs)
                    await $_getPrefetchedDataByColumns<Insumo, $InsumosTable,
                            ApuMaestroItem, $ApuMaestroTable>(
                        currentTable: table,
                        referencedTable:
                            $$InsumosTableReferences._apuMaestroRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$InsumosTableReferences(db, table, p0)
                                .apuMaestroRefs,
                        currentColumn: 'id',
                        referencedColumn: 'insumo_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$InsumosTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InsumosTable,
    Insumo,
    $$InsumosTableFilterComposer,
    $$InsumosTableOrderingComposer,
    $$InsumosTableAnnotationComposer,
    $$InsumosTableCreateCompanionBuilder,
    $$InsumosTableUpdateCompanionBuilder,
    (Insumo, $$InsumosTableReferences),
    Insumo,
    PrefetchHooks Function({bool apuMaestroRefs})>;
typedef $$CategoriasTableCreateCompanionBuilder = CategoriasCompanion Function({
  Value<int> id,
  required String nombre,
  Value<int?> parentId,
  Value<String?> icono,
});
typedef $$CategoriasTableUpdateCompanionBuilder = CategoriasCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<int?> parentId,
  Value<String?> icono,
});

final class $$CategoriasTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriasTable _parentIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('categorias__parent_id__categorias__id');

  $$CategoriasTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<int>('parent_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager($_db, $_db.categorias)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$PartidasMaestroTable, List<PartidaMaestro>>
      _partidasMaestroRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.partidasMaestro,
              aliasName: 'categorias__id__partidas_maestro__categoria_id');

  $$PartidasMaestroTableProcessedTableManager get partidasMaestroRefs {
    final manager = $$PartidasMaestroTableTableManager(
            $_db, $_db.partidasMaestro)
        .filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_partidasMaestroRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icono => $composableBuilder(
      column: $table.icono, builder: (column) => ColumnFilters(column));

  $$CategoriasTableFilterComposer get parentId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.parentId,
        referencedTable: $db.categorias,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriasTableFilterComposer(
              $db: $db,
              $table: $db.categorias,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> partidasMaestroRefs(
      Expression<bool> Function($$PartidasMaestroTableFilterComposer f) f) {
    final $$PartidasMaestroTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.partidasMaestro,
        getReferencedColumn: (t) => t.categoriaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PartidasMaestroTableFilterComposer(
              $db: $db,
              $table: $db.partidasMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icono => $composableBuilder(
      column: $table.icono, builder: (column) => ColumnOrderings(column));

  $$CategoriasTableOrderingComposer get parentId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.parentId,
        referencedTable: $db.categorias,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriasTableOrderingComposer(
              $db: $db,
              $table: $db.categorias,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get icono =>
      $composableBuilder(column: $table.icono, builder: (column) => column);

  $$CategoriasTableAnnotationComposer get parentId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.parentId,
        referencedTable: $db.categorias,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriasTableAnnotationComposer(
              $db: $db,
              $table: $db.categorias,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> partidasMaestroRefs<T extends Object>(
      Expression<T> Function($$PartidasMaestroTableAnnotationComposer a) f) {
    final $$PartidasMaestroTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.partidasMaestro,
        getReferencedColumn: (t) => t.categoriaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PartidasMaestroTableAnnotationComposer(
              $db: $db,
              $table: $db.partidasMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriasTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CategoriasTable,
    Categoria,
    $$CategoriasTableFilterComposer,
    $$CategoriasTableOrderingComposer,
    $$CategoriasTableAnnotationComposer,
    $$CategoriasTableCreateCompanionBuilder,
    $$CategoriasTableUpdateCompanionBuilder,
    (Categoria, $$CategoriasTableReferences),
    Categoria,
    PrefetchHooks Function({bool parentId, bool partidasMaestroRefs})> {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<int?> parentId = const Value.absent(),
            Value<String?> icono = const Value.absent(),
          }) =>
              CategoriasCompanion(
            id: id,
            nombre: nombre,
            parentId: parentId,
            icono: icono,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nombre,
            Value<int?> parentId = const Value.absent(),
            Value<String?> icono = const Value.absent(),
          }) =>
              CategoriasCompanion.insert(
            id: id,
            nombre: nombre,
            parentId: parentId,
            icono: icono,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CategoriasTable, Categoria>(table),
                    $$CategoriasTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {parentId = false, partidasMaestroRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (partidasMaestroRefs) db.partidasMaestro
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (parentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.parentId,
                    referencedTable:
                        $$CategoriasTableReferences._parentIdTable(db),
                    referencedColumn:
                        $$CategoriasTableReferences._parentIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (partidasMaestroRefs)
                    await $_getPrefetchedDataByColumns<
                            Categoria,
                            $CategoriasTable,
                            PartidaMaestro,
                            $PartidasMaestroTable>(
                        currentTable: table,
                        referencedTable: $$CategoriasTableReferences
                            ._partidasMaestroRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriasTableReferences(db, table, p0)
                                .partidasMaestroRefs,
                        currentColumn: 'id',
                        referencedColumn: 'categoria_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CategoriasTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CategoriasTable,
    Categoria,
    $$CategoriasTableFilterComposer,
    $$CategoriasTableOrderingComposer,
    $$CategoriasTableAnnotationComposer,
    $$CategoriasTableCreateCompanionBuilder,
    $$CategoriasTableUpdateCompanionBuilder,
    (Categoria, $$CategoriasTableReferences),
    Categoria,
    PrefetchHooks Function({bool parentId, bool partidasMaestroRefs})>;
typedef $$PartidasMaestroTableCreateCompanionBuilder = PartidasMaestroCompanion
    Function({
  Value<int> id,
  required int categoriaId,
  required String codigo,
  required String nombre,
  required String unidad,
  Value<String?> descripcionTecnica,
});
typedef $$PartidasMaestroTableUpdateCompanionBuilder = PartidasMaestroCompanion
    Function({
  Value<int> id,
  Value<int> categoriaId,
  Value<String> codigo,
  Value<String> nombre,
  Value<String> unidad,
  Value<String?> descripcionTecnica,
});

final class $$PartidasMaestroTableReferences extends BaseReferences<
    _$AppDatabase, $PartidasMaestroTable, PartidaMaestro> {
  $$PartidasMaestroTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) => db.categorias
      .createAlias('partidas_maestro__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id')!;

    final manager = $$CategoriasTableTableManager($_db, $_db.categorias)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$ApuMaestroTable, List<ApuMaestroItem>>
      _apuMaestroRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.apuMaestro,
              aliasName: 'partidas_maestro__id__apu_maestro__partida_id');

  $$ApuMaestroTableProcessedTableManager get apuMaestroRefs {
    final manager = $$ApuMaestroTableTableManager($_db, $_db.apuMaestro)
        .filter((f) => f.partidaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_apuMaestroRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ProyectoPartidasTable,
      List<ProyectoPartida>> _proyectoPartidasRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.proyectoPartidas,
          aliasName:
              'partidas_maestro__id__proyecto_partidas__partida_maestro_id');

  $$ProyectoPartidasTableProcessedTableManager get proyectoPartidasRefs {
    final manager =
        $$ProyectoPartidasTableTableManager($_db, $_db.proyectoPartidas).filter(
            (f) => f.partidaMaestroId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_proyectoPartidasRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PartidasMaestroTableFilterComposer
    extends Composer<_$AppDatabase, $PartidasMaestroTable> {
  $$PartidasMaestroTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get codigo => $composableBuilder(
      column: $table.codigo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unidad => $composableBuilder(
      column: $table.unidad, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descripcionTecnica => $composableBuilder(
      column: $table.descripcionTecnica,
      builder: (column) => ColumnFilters(column));

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoriaId,
        referencedTable: $db.categorias,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriasTableFilterComposer(
              $db: $db,
              $table: $db.categorias,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> apuMaestroRefs(
      Expression<bool> Function($$ApuMaestroTableFilterComposer f) f) {
    final $$ApuMaestroTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.apuMaestro,
        getReferencedColumn: (t) => t.partidaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ApuMaestroTableFilterComposer(
              $db: $db,
              $table: $db.apuMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> proyectoPartidasRefs(
      Expression<bool> Function($$ProyectoPartidasTableFilterComposer f) f) {
    final $$ProyectoPartidasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.partidaMaestroId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableFilterComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PartidasMaestroTableOrderingComposer
    extends Composer<_$AppDatabase, $PartidasMaestroTable> {
  $$PartidasMaestroTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get codigo => $composableBuilder(
      column: $table.codigo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unidad => $composableBuilder(
      column: $table.unidad, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descripcionTecnica => $composableBuilder(
      column: $table.descripcionTecnica,
      builder: (column) => ColumnOrderings(column));

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoriaId,
        referencedTable: $db.categorias,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriasTableOrderingComposer(
              $db: $db,
              $table: $db.categorias,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PartidasMaestroTableAnnotationComposer
    extends Composer<_$AppDatabase, $PartidasMaestroTable> {
  $$PartidasMaestroTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<String> get descripcionTecnica => $composableBuilder(
      column: $table.descripcionTecnica, builder: (column) => column);

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoriaId,
        referencedTable: $db.categorias,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriasTableAnnotationComposer(
              $db: $db,
              $table: $db.categorias,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> apuMaestroRefs<T extends Object>(
      Expression<T> Function($$ApuMaestroTableAnnotationComposer a) f) {
    final $$ApuMaestroTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.apuMaestro,
        getReferencedColumn: (t) => t.partidaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ApuMaestroTableAnnotationComposer(
              $db: $db,
              $table: $db.apuMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> proyectoPartidasRefs<T extends Object>(
      Expression<T> Function($$ProyectoPartidasTableAnnotationComposer a) f) {
    final $$ProyectoPartidasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.partidaMaestroId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableAnnotationComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PartidasMaestroTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PartidasMaestroTable,
    PartidaMaestro,
    $$PartidasMaestroTableFilterComposer,
    $$PartidasMaestroTableOrderingComposer,
    $$PartidasMaestroTableAnnotationComposer,
    $$PartidasMaestroTableCreateCompanionBuilder,
    $$PartidasMaestroTableUpdateCompanionBuilder,
    (PartidaMaestro, $$PartidasMaestroTableReferences),
    PartidaMaestro,
    PrefetchHooks Function(
        {bool categoriaId, bool apuMaestroRefs, bool proyectoPartidasRefs})> {
  $$PartidasMaestroTableTableManager(
      _$AppDatabase db, $PartidasMaestroTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartidasMaestroTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartidasMaestroTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartidasMaestroTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> categoriaId = const Value.absent(),
            Value<String> codigo = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<String> unidad = const Value.absent(),
            Value<String?> descripcionTecnica = const Value.absent(),
          }) =>
              PartidasMaestroCompanion(
            id: id,
            categoriaId: categoriaId,
            codigo: codigo,
            nombre: nombre,
            unidad: unidad,
            descripcionTecnica: descripcionTecnica,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int categoriaId,
            required String codigo,
            required String nombre,
            required String unidad,
            Value<String?> descripcionTecnica = const Value.absent(),
          }) =>
              PartidasMaestroCompanion.insert(
            id: id,
            categoriaId: categoriaId,
            codigo: codigo,
            nombre: nombre,
            unidad: unidad,
            descripcionTecnica: descripcionTecnica,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PartidasMaestroTable, PartidaMaestro>(table),
                    $$PartidasMaestroTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {categoriaId = false,
              apuMaestroRefs = false,
              proyectoPartidasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (apuMaestroRefs) db.apuMaestro,
                if (proyectoPartidasRefs) db.proyectoPartidas
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (categoriaId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoriaId,
                    referencedTable:
                        $$PartidasMaestroTableReferences._categoriaIdTable(db),
                    referencedColumn: $$PartidasMaestroTableReferences
                        ._categoriaIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (apuMaestroRefs)
                    await $_getPrefetchedDataByColumns<
                            PartidaMaestro,
                            $PartidasMaestroTable,
                            ApuMaestroItem,
                            $ApuMaestroTable>(
                        currentTable: table,
                        referencedTable: $$PartidasMaestroTableReferences
                            ._apuMaestroRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PartidasMaestroTableReferences(db, table, p0)
                                .apuMaestroRefs,
                        currentColumn: 'id',
                        referencedColumn: 'partida_id',
                        typedResults: items),
                  if (proyectoPartidasRefs)
                    await $_getPrefetchedDataByColumns<
                            PartidaMaestro,
                            $PartidasMaestroTable,
                            ProyectoPartida,
                            $ProyectoPartidasTable>(
                        currentTable: table,
                        referencedTable: $$PartidasMaestroTableReferences
                            ._proyectoPartidasRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PartidasMaestroTableReferences(db, table, p0)
                                .proyectoPartidasRefs,
                        currentColumn: 'id',
                        referencedColumn: 'partida_maestro_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$PartidasMaestroTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PartidasMaestroTable,
    PartidaMaestro,
    $$PartidasMaestroTableFilterComposer,
    $$PartidasMaestroTableOrderingComposer,
    $$PartidasMaestroTableAnnotationComposer,
    $$PartidasMaestroTableCreateCompanionBuilder,
    $$PartidasMaestroTableUpdateCompanionBuilder,
    (PartidaMaestro, $$PartidasMaestroTableReferences),
    PartidaMaestro,
    PrefetchHooks Function(
        {bool categoriaId, bool apuMaestroRefs, bool proyectoPartidasRefs})>;
typedef $$ApuMaestroTableCreateCompanionBuilder = ApuMaestroCompanion Function({
  Value<int> id,
  required int partidaId,
  required int insumoId,
  required double rendimiento,
  Value<double> perdidaPorcentaje,
});
typedef $$ApuMaestroTableUpdateCompanionBuilder = ApuMaestroCompanion Function({
  Value<int> id,
  Value<int> partidaId,
  Value<int> insumoId,
  Value<double> rendimiento,
  Value<double> perdidaPorcentaje,
});

final class $$ApuMaestroTableReferences
    extends BaseReferences<_$AppDatabase, $ApuMaestroTable, ApuMaestroItem> {
  $$ApuMaestroTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PartidasMaestroTable _partidaIdTable(_$AppDatabase db) =>
      db.partidasMaestro
          .createAlias('apu_maestro__partida_id__partidas_maestro__id');

  $$PartidasMaestroTableProcessedTableManager get partidaId {
    final $_column = $_itemColumn<int>('partida_id')!;

    final manager =
        $$PartidasMaestroTableTableManager($_db, $_db.partidasMaestro)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partidaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $InsumosTable _insumoIdTable(_$AppDatabase db) =>
      db.insumos.createAlias('apu_maestro__insumo_id__insumos__id');

  $$InsumosTableProcessedTableManager get insumoId {
    final $_column = $_itemColumn<int>('insumo_id')!;

    final manager = $$InsumosTableTableManager($_db, $_db.insumos)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_insumoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ApuMaestroTableFilterComposer
    extends Composer<_$AppDatabase, $ApuMaestroTable> {
  $$ApuMaestroTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rendimiento => $composableBuilder(
      column: $table.rendimiento, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get perdidaPorcentaje => $composableBuilder(
      column: $table.perdidaPorcentaje,
      builder: (column) => ColumnFilters(column));

  $$PartidasMaestroTableFilterComposer get partidaId {
    final $$PartidasMaestroTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partidaId,
        referencedTable: $db.partidasMaestro,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PartidasMaestroTableFilterComposer(
              $db: $db,
              $table: $db.partidasMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$InsumosTableFilterComposer get insumoId {
    final $$InsumosTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.insumoId,
        referencedTable: $db.insumos,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InsumosTableFilterComposer(
              $db: $db,
              $table: $db.insumos,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ApuMaestroTableOrderingComposer
    extends Composer<_$AppDatabase, $ApuMaestroTable> {
  $$ApuMaestroTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rendimiento => $composableBuilder(
      column: $table.rendimiento, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get perdidaPorcentaje => $composableBuilder(
      column: $table.perdidaPorcentaje,
      builder: (column) => ColumnOrderings(column));

  $$PartidasMaestroTableOrderingComposer get partidaId {
    final $$PartidasMaestroTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partidaId,
        referencedTable: $db.partidasMaestro,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PartidasMaestroTableOrderingComposer(
              $db: $db,
              $table: $db.partidasMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$InsumosTableOrderingComposer get insumoId {
    final $$InsumosTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.insumoId,
        referencedTable: $db.insumos,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InsumosTableOrderingComposer(
              $db: $db,
              $table: $db.insumos,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ApuMaestroTableAnnotationComposer
    extends Composer<_$AppDatabase, $ApuMaestroTable> {
  $$ApuMaestroTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get rendimiento => $composableBuilder(
      column: $table.rendimiento, builder: (column) => column);

  GeneratedColumn<double> get perdidaPorcentaje => $composableBuilder(
      column: $table.perdidaPorcentaje, builder: (column) => column);

  $$PartidasMaestroTableAnnotationComposer get partidaId {
    final $$PartidasMaestroTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partidaId,
        referencedTable: $db.partidasMaestro,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PartidasMaestroTableAnnotationComposer(
              $db: $db,
              $table: $db.partidasMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$InsumosTableAnnotationComposer get insumoId {
    final $$InsumosTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.insumoId,
        referencedTable: $db.insumos,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InsumosTableAnnotationComposer(
              $db: $db,
              $table: $db.insumos,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ApuMaestroTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ApuMaestroTable,
    ApuMaestroItem,
    $$ApuMaestroTableFilterComposer,
    $$ApuMaestroTableOrderingComposer,
    $$ApuMaestroTableAnnotationComposer,
    $$ApuMaestroTableCreateCompanionBuilder,
    $$ApuMaestroTableUpdateCompanionBuilder,
    (ApuMaestroItem, $$ApuMaestroTableReferences),
    ApuMaestroItem,
    PrefetchHooks Function({bool partidaId, bool insumoId})> {
  $$ApuMaestroTableTableManager(_$AppDatabase db, $ApuMaestroTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ApuMaestroTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ApuMaestroTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ApuMaestroTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> partidaId = const Value.absent(),
            Value<int> insumoId = const Value.absent(),
            Value<double> rendimiento = const Value.absent(),
            Value<double> perdidaPorcentaje = const Value.absent(),
          }) =>
              ApuMaestroCompanion(
            id: id,
            partidaId: partidaId,
            insumoId: insumoId,
            rendimiento: rendimiento,
            perdidaPorcentaje: perdidaPorcentaje,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int partidaId,
            required int insumoId,
            required double rendimiento,
            Value<double> perdidaPorcentaje = const Value.absent(),
          }) =>
              ApuMaestroCompanion.insert(
            id: id,
            partidaId: partidaId,
            insumoId: insumoId,
            rendimiento: rendimiento,
            perdidaPorcentaje: perdidaPorcentaje,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ApuMaestroTable, ApuMaestroItem>(table),
                    $$ApuMaestroTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({partidaId = false, insumoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (partidaId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.partidaId,
                    referencedTable:
                        $$ApuMaestroTableReferences._partidaIdTable(db),
                    referencedColumn:
                        $$ApuMaestroTableReferences._partidaIdTable(db).id,
                  ) as T;
                }
                if (insumoId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.insumoId,
                    referencedTable:
                        $$ApuMaestroTableReferences._insumoIdTable(db),
                    referencedColumn:
                        $$ApuMaestroTableReferences._insumoIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ApuMaestroTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ApuMaestroTable,
    ApuMaestroItem,
    $$ApuMaestroTableFilterComposer,
    $$ApuMaestroTableOrderingComposer,
    $$ApuMaestroTableAnnotationComposer,
    $$ApuMaestroTableCreateCompanionBuilder,
    $$ApuMaestroTableUpdateCompanionBuilder,
    (ApuMaestroItem, $$ApuMaestroTableReferences),
    ApuMaestroItem,
    PrefetchHooks Function({bool partidaId, bool insumoId})>;
typedef $$ProyectosTableCreateCompanionBuilder = ProyectosCompanion Function({
  Value<int> id,
  required String nombre,
  Value<String?> cliente,
  Value<String?> ubicacion,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<DateTime> fechaCreacion,
  Value<bool> incluirMateriales,
  Value<bool> incluirManoObra,
  Value<bool> incluirEquipos,
  Value<bool> incluirSubcontratos,
  Value<double> leyesSocialesPorcentaje,
  Value<double> desgasteHerramientasPorcentaje,
  Value<double> gastosGeneralesPorcentaje,
  Value<double> utilidadPorcentaje,
  Value<double> ivaPorcentaje,
  Value<String> estado,
});
typedef $$ProyectosTableUpdateCompanionBuilder = ProyectosCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String?> cliente,
  Value<String?> ubicacion,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<DateTime> fechaCreacion,
  Value<bool> incluirMateriales,
  Value<bool> incluirManoObra,
  Value<bool> incluirEquipos,
  Value<bool> incluirSubcontratos,
  Value<double> leyesSocialesPorcentaje,
  Value<double> desgasteHerramientasPorcentaje,
  Value<double> gastosGeneralesPorcentaje,
  Value<double> utilidadPorcentaje,
  Value<double> ivaPorcentaje,
  Value<String> estado,
});

final class $$ProyectosTableReferences
    extends BaseReferences<_$AppDatabase, $ProyectosTable, Proyecto> {
  $$ProyectosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProyectoPartidasTable, List<ProyectoPartida>>
      _proyectoPartidasRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.proyectoPartidas,
              aliasName: 'proyectos__id__proyecto_partidas__proyecto_id');

  $$ProyectoPartidasTableProcessedTableManager get proyectoPartidasRefs {
    final manager =
        $$ProyectoPartidasTableTableManager($_db, $_db.proyectoPartidas)
            .filter((f) => f.proyectoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_proyectoPartidasRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ProyectosTableFilterComposer
    extends Composer<_$AppDatabase, $ProyectosTable> {
  $$ProyectosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cliente => $composableBuilder(
      column: $table.cliente, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ubicacion => $composableBuilder(
      column: $table.ubicacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitud => $composableBuilder(
      column: $table.latitud, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitud => $composableBuilder(
      column: $table.longitud, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get incluirMateriales => $composableBuilder(
      column: $table.incluirMateriales,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get incluirManoObra => $composableBuilder(
      column: $table.incluirManoObra,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get incluirEquipos => $composableBuilder(
      column: $table.incluirEquipos,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get incluirSubcontratos => $composableBuilder(
      column: $table.incluirSubcontratos,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get leyesSocialesPorcentaje => $composableBuilder(
      column: $table.leyesSocialesPorcentaje,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get desgasteHerramientasPorcentaje =>
      $composableBuilder(
          column: $table.desgasteHerramientasPorcentaje,
          builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get gastosGeneralesPorcentaje => $composableBuilder(
      column: $table.gastosGeneralesPorcentaje,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get utilidadPorcentaje => $composableBuilder(
      column: $table.utilidadPorcentaje,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get ivaPorcentaje => $composableBuilder(
      column: $table.ivaPorcentaje, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estado => $composableBuilder(
      column: $table.estado, builder: (column) => ColumnFilters(column));

  Expression<bool> proyectoPartidasRefs(
      Expression<bool> Function($$ProyectoPartidasTableFilterComposer f) f) {
    final $$ProyectoPartidasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.proyectoId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableFilterComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ProyectosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProyectosTable> {
  $$ProyectosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cliente => $composableBuilder(
      column: $table.cliente, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ubicacion => $composableBuilder(
      column: $table.ubicacion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitud => $composableBuilder(
      column: $table.latitud, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitud => $composableBuilder(
      column: $table.longitud, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get incluirMateriales => $composableBuilder(
      column: $table.incluirMateriales,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get incluirManoObra => $composableBuilder(
      column: $table.incluirManoObra,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get incluirEquipos => $composableBuilder(
      column: $table.incluirEquipos,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get incluirSubcontratos => $composableBuilder(
      column: $table.incluirSubcontratos,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get leyesSocialesPorcentaje => $composableBuilder(
      column: $table.leyesSocialesPorcentaje,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get desgasteHerramientasPorcentaje =>
      $composableBuilder(
          column: $table.desgasteHerramientasPorcentaje,
          builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get gastosGeneralesPorcentaje => $composableBuilder(
      column: $table.gastosGeneralesPorcentaje,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get utilidadPorcentaje => $composableBuilder(
      column: $table.utilidadPorcentaje,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get ivaPorcentaje => $composableBuilder(
      column: $table.ivaPorcentaje,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estado => $composableBuilder(
      column: $table.estado, builder: (column) => ColumnOrderings(column));
}

class $$ProyectosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProyectosTable> {
  $$ProyectosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get cliente =>
      $composableBuilder(column: $table.cliente, builder: (column) => column);

  GeneratedColumn<String> get ubicacion =>
      $composableBuilder(column: $table.ubicacion, builder: (column) => column);

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
      column: $table.fechaCreacion, builder: (column) => column);

  GeneratedColumn<bool> get incluirMateriales => $composableBuilder(
      column: $table.incluirMateriales, builder: (column) => column);

  GeneratedColumn<bool> get incluirManoObra => $composableBuilder(
      column: $table.incluirManoObra, builder: (column) => column);

  GeneratedColumn<bool> get incluirEquipos => $composableBuilder(
      column: $table.incluirEquipos, builder: (column) => column);

  GeneratedColumn<bool> get incluirSubcontratos => $composableBuilder(
      column: $table.incluirSubcontratos, builder: (column) => column);

  GeneratedColumn<double> get leyesSocialesPorcentaje => $composableBuilder(
      column: $table.leyesSocialesPorcentaje, builder: (column) => column);

  GeneratedColumn<double> get desgasteHerramientasPorcentaje =>
      $composableBuilder(
          column: $table.desgasteHerramientasPorcentaje,
          builder: (column) => column);

  GeneratedColumn<double> get gastosGeneralesPorcentaje => $composableBuilder(
      column: $table.gastosGeneralesPorcentaje, builder: (column) => column);

  GeneratedColumn<double> get utilidadPorcentaje => $composableBuilder(
      column: $table.utilidadPorcentaje, builder: (column) => column);

  GeneratedColumn<double> get ivaPorcentaje => $composableBuilder(
      column: $table.ivaPorcentaje, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  Expression<T> proyectoPartidasRefs<T extends Object>(
      Expression<T> Function($$ProyectoPartidasTableAnnotationComposer a) f) {
    final $$ProyectoPartidasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.proyectoId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableAnnotationComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ProyectosTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProyectosTable,
    Proyecto,
    $$ProyectosTableFilterComposer,
    $$ProyectosTableOrderingComposer,
    $$ProyectosTableAnnotationComposer,
    $$ProyectosTableCreateCompanionBuilder,
    $$ProyectosTableUpdateCompanionBuilder,
    (Proyecto, $$ProyectosTableReferences),
    Proyecto,
    PrefetchHooks Function({bool proyectoPartidasRefs})> {
  $$ProyectosTableTableManager(_$AppDatabase db, $ProyectosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProyectosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProyectosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProyectosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<String?> cliente = const Value.absent(),
            Value<String?> ubicacion = const Value.absent(),
            Value<double?> latitud = const Value.absent(),
            Value<double?> longitud = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<bool> incluirMateriales = const Value.absent(),
            Value<bool> incluirManoObra = const Value.absent(),
            Value<bool> incluirEquipos = const Value.absent(),
            Value<bool> incluirSubcontratos = const Value.absent(),
            Value<double> leyesSocialesPorcentaje = const Value.absent(),
            Value<double> desgasteHerramientasPorcentaje = const Value.absent(),
            Value<double> gastosGeneralesPorcentaje = const Value.absent(),
            Value<double> utilidadPorcentaje = const Value.absent(),
            Value<double> ivaPorcentaje = const Value.absent(),
            Value<String> estado = const Value.absent(),
          }) =>
              ProyectosCompanion(
            id: id,
            nombre: nombre,
            cliente: cliente,
            ubicacion: ubicacion,
            latitud: latitud,
            longitud: longitud,
            fechaCreacion: fechaCreacion,
            incluirMateriales: incluirMateriales,
            incluirManoObra: incluirManoObra,
            incluirEquipos: incluirEquipos,
            incluirSubcontratos: incluirSubcontratos,
            leyesSocialesPorcentaje: leyesSocialesPorcentaje,
            desgasteHerramientasPorcentaje: desgasteHerramientasPorcentaje,
            gastosGeneralesPorcentaje: gastosGeneralesPorcentaje,
            utilidadPorcentaje: utilidadPorcentaje,
            ivaPorcentaje: ivaPorcentaje,
            estado: estado,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nombre,
            Value<String?> cliente = const Value.absent(),
            Value<String?> ubicacion = const Value.absent(),
            Value<double?> latitud = const Value.absent(),
            Value<double?> longitud = const Value.absent(),
            Value<DateTime> fechaCreacion = const Value.absent(),
            Value<bool> incluirMateriales = const Value.absent(),
            Value<bool> incluirManoObra = const Value.absent(),
            Value<bool> incluirEquipos = const Value.absent(),
            Value<bool> incluirSubcontratos = const Value.absent(),
            Value<double> leyesSocialesPorcentaje = const Value.absent(),
            Value<double> desgasteHerramientasPorcentaje = const Value.absent(),
            Value<double> gastosGeneralesPorcentaje = const Value.absent(),
            Value<double> utilidadPorcentaje = const Value.absent(),
            Value<double> ivaPorcentaje = const Value.absent(),
            Value<String> estado = const Value.absent(),
          }) =>
              ProyectosCompanion.insert(
            id: id,
            nombre: nombre,
            cliente: cliente,
            ubicacion: ubicacion,
            latitud: latitud,
            longitud: longitud,
            fechaCreacion: fechaCreacion,
            incluirMateriales: incluirMateriales,
            incluirManoObra: incluirManoObra,
            incluirEquipos: incluirEquipos,
            incluirSubcontratos: incluirSubcontratos,
            leyesSocialesPorcentaje: leyesSocialesPorcentaje,
            desgasteHerramientasPorcentaje: desgasteHerramientasPorcentaje,
            gastosGeneralesPorcentaje: gastosGeneralesPorcentaje,
            utilidadPorcentaje: utilidadPorcentaje,
            ivaPorcentaje: ivaPorcentaje,
            estado: estado,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ProyectosTable, Proyecto>(table),
                    $$ProyectosTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({proyectoPartidasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (proyectoPartidasRefs) db.proyectoPartidas
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (proyectoPartidasRefs)
                    await $_getPrefetchedDataByColumns<
                            Proyecto,
                            $ProyectosTable,
                            ProyectoPartida,
                            $ProyectoPartidasTable>(
                        currentTable: table,
                        referencedTable: $$ProyectosTableReferences
                            ._proyectoPartidasRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProyectosTableReferences(db, table, p0)
                                .proyectoPartidasRefs,
                        currentColumn: 'id',
                        referencedColumn: 'proyecto_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ProyectosTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProyectosTable,
    Proyecto,
    $$ProyectosTableFilterComposer,
    $$ProyectosTableOrderingComposer,
    $$ProyectosTableAnnotationComposer,
    $$ProyectosTableCreateCompanionBuilder,
    $$ProyectosTableUpdateCompanionBuilder,
    (Proyecto, $$ProyectosTableReferences),
    Proyecto,
    PrefetchHooks Function({bool proyectoPartidasRefs})>;
typedef $$ProyectoPartidasTableCreateCompanionBuilder
    = ProyectoPartidasCompanion Function({
  Value<int> id,
  required int proyectoId,
  Value<int?> partidaMaestroId,
  required String item,
  required String nombre,
  required String unidad,
  Value<int?> precioUnitarioManual,
});
typedef $$ProyectoPartidasTableUpdateCompanionBuilder
    = ProyectoPartidasCompanion Function({
  Value<int> id,
  Value<int> proyectoId,
  Value<int?> partidaMaestroId,
  Value<String> item,
  Value<String> nombre,
  Value<String> unidad,
  Value<int?> precioUnitarioManual,
});

final class $$ProyectoPartidasTableReferences extends BaseReferences<
    _$AppDatabase, $ProyectoPartidasTable, ProyectoPartida> {
  $$ProyectoPartidasTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ProyectosTable _proyectoIdTable(_$AppDatabase db) =>
      db.proyectos.createAlias('proyecto_partidas__proyecto_id__proyectos__id');

  $$ProyectosTableProcessedTableManager get proyectoId {
    final $_column = $_itemColumn<int>('proyecto_id')!;

    final manager = $$ProyectosTableTableManager($_db, $_db.proyectos)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_proyectoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $PartidasMaestroTable _partidaMaestroIdTable(_$AppDatabase db) =>
      db.partidasMaestro.createAlias(
          'proyecto_partidas__partida_maestro_id__partidas_maestro__id');

  $$PartidasMaestroTableProcessedTableManager? get partidaMaestroId {
    final $_column = $_itemColumn<int>('partida_maestro_id');
    if ($_column == null) return null;
    final manager =
        $$PartidasMaestroTableTableManager($_db, $_db.partidasMaestro)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partidaMaestroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$ProyectoApuItemsTable,
      List<ProyectoApuItem>> _proyectoApuItemsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.proyectoApuItems,
          aliasName:
              'proyecto_partidas__id__proyecto_apu_items__proyecto_partida_id');

  $$ProyectoApuItemsTableProcessedTableManager get proyectoApuItemsRefs {
    final manager =
        $$ProyectoApuItemsTableTableManager($_db, $_db.proyectoApuItems).filter(
            (f) => f.proyectoPartidaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_proyectoApuItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MedicionesTable, List<Medicion>>
      _medicionesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.mediciones,
          aliasName: 'proyecto_partidas__id__mediciones__proyecto_partida_id');

  $$MedicionesTableProcessedTableManager get medicionesRefs {
    final manager = $$MedicionesTableTableManager($_db, $_db.mediciones).filter(
        (f) => f.proyectoPartidaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_medicionesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ProyectoPartidasTableFilterComposer
    extends Composer<_$AppDatabase, $ProyectoPartidasTable> {
  $$ProyectoPartidasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get item => $composableBuilder(
      column: $table.item, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unidad => $composableBuilder(
      column: $table.unidad, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get precioUnitarioManual => $composableBuilder(
      column: $table.precioUnitarioManual,
      builder: (column) => ColumnFilters(column));

  $$ProyectosTableFilterComposer get proyectoId {
    final $$ProyectosTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.proyectoId,
        referencedTable: $db.proyectos,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectosTableFilterComposer(
              $db: $db,
              $table: $db.proyectos,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PartidasMaestroTableFilterComposer get partidaMaestroId {
    final $$PartidasMaestroTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partidaMaestroId,
        referencedTable: $db.partidasMaestro,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PartidasMaestroTableFilterComposer(
              $db: $db,
              $table: $db.partidasMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> proyectoApuItemsRefs(
      Expression<bool> Function($$ProyectoApuItemsTableFilterComposer f) f) {
    final $$ProyectoApuItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.proyectoApuItems,
        getReferencedColumn: (t) => t.proyectoPartidaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoApuItemsTableFilterComposer(
              $db: $db,
              $table: $db.proyectoApuItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> medicionesRefs(
      Expression<bool> Function($$MedicionesTableFilterComposer f) f) {
    final $$MedicionesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mediciones,
        getReferencedColumn: (t) => t.proyectoPartidaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicionesTableFilterComposer(
              $db: $db,
              $table: $db.mediciones,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ProyectoPartidasTableOrderingComposer
    extends Composer<_$AppDatabase, $ProyectoPartidasTable> {
  $$ProyectoPartidasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get item => $composableBuilder(
      column: $table.item, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unidad => $composableBuilder(
      column: $table.unidad, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get precioUnitarioManual => $composableBuilder(
      column: $table.precioUnitarioManual,
      builder: (column) => ColumnOrderings(column));

  $$ProyectosTableOrderingComposer get proyectoId {
    final $$ProyectosTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.proyectoId,
        referencedTable: $db.proyectos,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectosTableOrderingComposer(
              $db: $db,
              $table: $db.proyectos,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PartidasMaestroTableOrderingComposer get partidaMaestroId {
    final $$PartidasMaestroTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partidaMaestroId,
        referencedTable: $db.partidasMaestro,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PartidasMaestroTableOrderingComposer(
              $db: $db,
              $table: $db.partidasMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ProyectoPartidasTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProyectoPartidasTable> {
  $$ProyectoPartidasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<int> get precioUnitarioManual => $composableBuilder(
      column: $table.precioUnitarioManual, builder: (column) => column);

  $$ProyectosTableAnnotationComposer get proyectoId {
    final $$ProyectosTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.proyectoId,
        referencedTable: $db.proyectos,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectosTableAnnotationComposer(
              $db: $db,
              $table: $db.proyectos,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PartidasMaestroTableAnnotationComposer get partidaMaestroId {
    final $$PartidasMaestroTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partidaMaestroId,
        referencedTable: $db.partidasMaestro,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PartidasMaestroTableAnnotationComposer(
              $db: $db,
              $table: $db.partidasMaestro,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> proyectoApuItemsRefs<T extends Object>(
      Expression<T> Function($$ProyectoApuItemsTableAnnotationComposer a) f) {
    final $$ProyectoApuItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.proyectoApuItems,
        getReferencedColumn: (t) => t.proyectoPartidaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoApuItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.proyectoApuItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> medicionesRefs<T extends Object>(
      Expression<T> Function($$MedicionesTableAnnotationComposer a) f) {
    final $$MedicionesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mediciones,
        getReferencedColumn: (t) => t.proyectoPartidaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicionesTableAnnotationComposer(
              $db: $db,
              $table: $db.mediciones,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ProyectoPartidasTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProyectoPartidasTable,
    ProyectoPartida,
    $$ProyectoPartidasTableFilterComposer,
    $$ProyectoPartidasTableOrderingComposer,
    $$ProyectoPartidasTableAnnotationComposer,
    $$ProyectoPartidasTableCreateCompanionBuilder,
    $$ProyectoPartidasTableUpdateCompanionBuilder,
    (ProyectoPartida, $$ProyectoPartidasTableReferences),
    ProyectoPartida,
    PrefetchHooks Function(
        {bool proyectoId,
        bool partidaMaestroId,
        bool proyectoApuItemsRefs,
        bool medicionesRefs})> {
  $$ProyectoPartidasTableTableManager(
      _$AppDatabase db, $ProyectoPartidasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProyectoPartidasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProyectoPartidasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProyectoPartidasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> proyectoId = const Value.absent(),
            Value<int?> partidaMaestroId = const Value.absent(),
            Value<String> item = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<String> unidad = const Value.absent(),
            Value<int?> precioUnitarioManual = const Value.absent(),
          }) =>
              ProyectoPartidasCompanion(
            id: id,
            proyectoId: proyectoId,
            partidaMaestroId: partidaMaestroId,
            item: item,
            nombre: nombre,
            unidad: unidad,
            precioUnitarioManual: precioUnitarioManual,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int proyectoId,
            Value<int?> partidaMaestroId = const Value.absent(),
            required String item,
            required String nombre,
            required String unidad,
            Value<int?> precioUnitarioManual = const Value.absent(),
          }) =>
              ProyectoPartidasCompanion.insert(
            id: id,
            proyectoId: proyectoId,
            partidaMaestroId: partidaMaestroId,
            item: item,
            nombre: nombre,
            unidad: unidad,
            precioUnitarioManual: precioUnitarioManual,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ProyectoPartidasTable, ProyectoPartida>(table),
                    $$ProyectoPartidasTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {proyectoId = false,
              partidaMaestroId = false,
              proyectoApuItemsRefs = false,
              medicionesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (proyectoApuItemsRefs) db.proyectoApuItems,
                if (medicionesRefs) db.mediciones
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (proyectoId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.proyectoId,
                    referencedTable:
                        $$ProyectoPartidasTableReferences._proyectoIdTable(db),
                    referencedColumn: $$ProyectoPartidasTableReferences
                        ._proyectoIdTable(db)
                        .id,
                  ) as T;
                }
                if (partidaMaestroId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.partidaMaestroId,
                    referencedTable: $$ProyectoPartidasTableReferences
                        ._partidaMaestroIdTable(db),
                    referencedColumn: $$ProyectoPartidasTableReferences
                        ._partidaMaestroIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (proyectoApuItemsRefs)
                    await $_getPrefetchedDataByColumns<
                            ProyectoPartida,
                            $ProyectoPartidasTable,
                            ProyectoApuItem,
                            $ProyectoApuItemsTable>(
                        currentTable: table,
                        referencedTable: $$ProyectoPartidasTableReferences
                            ._proyectoApuItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProyectoPartidasTableReferences(db, table, p0)
                                .proyectoApuItemsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'proyecto_partida_id',
                        typedResults: items),
                  if (medicionesRefs)
                    await $_getPrefetchedDataByColumns<ProyectoPartida,
                            $ProyectoPartidasTable, Medicion, $MedicionesTable>(
                        currentTable: table,
                        referencedTable: $$ProyectoPartidasTableReferences
                            ._medicionesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProyectoPartidasTableReferences(db, table, p0)
                                .medicionesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'proyecto_partida_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ProyectoPartidasTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProyectoPartidasTable,
    ProyectoPartida,
    $$ProyectoPartidasTableFilterComposer,
    $$ProyectoPartidasTableOrderingComposer,
    $$ProyectoPartidasTableAnnotationComposer,
    $$ProyectoPartidasTableCreateCompanionBuilder,
    $$ProyectoPartidasTableUpdateCompanionBuilder,
    (ProyectoPartida, $$ProyectoPartidasTableReferences),
    ProyectoPartida,
    PrefetchHooks Function(
        {bool proyectoId,
        bool partidaMaestroId,
        bool proyectoApuItemsRefs,
        bool medicionesRefs})>;
typedef $$ProyectoApuItemsTableCreateCompanionBuilder
    = ProyectoApuItemsCompanion Function({
  Value<int> id,
  required int proyectoPartidaId,
  Value<int?> insumoOriginalId,
  required String nombreInsumo,
  required String tipo,
  required String unidad,
  required int precioNetoCongelado,
  required double rendimiento,
  Value<double> perdidaPorcentaje,
});
typedef $$ProyectoApuItemsTableUpdateCompanionBuilder
    = ProyectoApuItemsCompanion Function({
  Value<int> id,
  Value<int> proyectoPartidaId,
  Value<int?> insumoOriginalId,
  Value<String> nombreInsumo,
  Value<String> tipo,
  Value<String> unidad,
  Value<int> precioNetoCongelado,
  Value<double> rendimiento,
  Value<double> perdidaPorcentaje,
});

final class $$ProyectoApuItemsTableReferences extends BaseReferences<
    _$AppDatabase, $ProyectoApuItemsTable, ProyectoApuItem> {
  $$ProyectoApuItemsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ProyectoPartidasTable _proyectoPartidaIdTable(_$AppDatabase db) =>
      db.proyectoPartidas.createAlias(
          'proyecto_apu_items__proyecto_partida_id__proyecto_partidas__id');

  $$ProyectoPartidasTableProcessedTableManager get proyectoPartidaId {
    final $_column = $_itemColumn<int>('proyecto_partida_id')!;

    final manager =
        $$ProyectoPartidasTableTableManager($_db, $_db.proyectoPartidas)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_proyectoPartidaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ProyectoApuItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ProyectoApuItemsTable> {
  $$ProyectoApuItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get insumoOriginalId => $composableBuilder(
      column: $table.insumoOriginalId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombreInsumo => $composableBuilder(
      column: $table.nombreInsumo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unidad => $composableBuilder(
      column: $table.unidad, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get precioNetoCongelado => $composableBuilder(
      column: $table.precioNetoCongelado,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rendimiento => $composableBuilder(
      column: $table.rendimiento, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get perdidaPorcentaje => $composableBuilder(
      column: $table.perdidaPorcentaje,
      builder: (column) => ColumnFilters(column));

  $$ProyectoPartidasTableFilterComposer get proyectoPartidaId {
    final $$ProyectoPartidasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.proyectoPartidaId,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableFilterComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ProyectoApuItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProyectoApuItemsTable> {
  $$ProyectoApuItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get insumoOriginalId => $composableBuilder(
      column: $table.insumoOriginalId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombreInsumo => $composableBuilder(
      column: $table.nombreInsumo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unidad => $composableBuilder(
      column: $table.unidad, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get precioNetoCongelado => $composableBuilder(
      column: $table.precioNetoCongelado,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rendimiento => $composableBuilder(
      column: $table.rendimiento, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get perdidaPorcentaje => $composableBuilder(
      column: $table.perdidaPorcentaje,
      builder: (column) => ColumnOrderings(column));

  $$ProyectoPartidasTableOrderingComposer get proyectoPartidaId {
    final $$ProyectoPartidasTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.proyectoPartidaId,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableOrderingComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ProyectoApuItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProyectoApuItemsTable> {
  $$ProyectoApuItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get insumoOriginalId => $composableBuilder(
      column: $table.insumoOriginalId, builder: (column) => column);

  GeneratedColumn<String> get nombreInsumo => $composableBuilder(
      column: $table.nombreInsumo, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<int> get precioNetoCongelado => $composableBuilder(
      column: $table.precioNetoCongelado, builder: (column) => column);

  GeneratedColumn<double> get rendimiento => $composableBuilder(
      column: $table.rendimiento, builder: (column) => column);

  GeneratedColumn<double> get perdidaPorcentaje => $composableBuilder(
      column: $table.perdidaPorcentaje, builder: (column) => column);

  $$ProyectoPartidasTableAnnotationComposer get proyectoPartidaId {
    final $$ProyectoPartidasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.proyectoPartidaId,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableAnnotationComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ProyectoApuItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProyectoApuItemsTable,
    ProyectoApuItem,
    $$ProyectoApuItemsTableFilterComposer,
    $$ProyectoApuItemsTableOrderingComposer,
    $$ProyectoApuItemsTableAnnotationComposer,
    $$ProyectoApuItemsTableCreateCompanionBuilder,
    $$ProyectoApuItemsTableUpdateCompanionBuilder,
    (ProyectoApuItem, $$ProyectoApuItemsTableReferences),
    ProyectoApuItem,
    PrefetchHooks Function({bool proyectoPartidaId})> {
  $$ProyectoApuItemsTableTableManager(
      _$AppDatabase db, $ProyectoApuItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProyectoApuItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProyectoApuItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProyectoApuItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> proyectoPartidaId = const Value.absent(),
            Value<int?> insumoOriginalId = const Value.absent(),
            Value<String> nombreInsumo = const Value.absent(),
            Value<String> tipo = const Value.absent(),
            Value<String> unidad = const Value.absent(),
            Value<int> precioNetoCongelado = const Value.absent(),
            Value<double> rendimiento = const Value.absent(),
            Value<double> perdidaPorcentaje = const Value.absent(),
          }) =>
              ProyectoApuItemsCompanion(
            id: id,
            proyectoPartidaId: proyectoPartidaId,
            insumoOriginalId: insumoOriginalId,
            nombreInsumo: nombreInsumo,
            tipo: tipo,
            unidad: unidad,
            precioNetoCongelado: precioNetoCongelado,
            rendimiento: rendimiento,
            perdidaPorcentaje: perdidaPorcentaje,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int proyectoPartidaId,
            Value<int?> insumoOriginalId = const Value.absent(),
            required String nombreInsumo,
            required String tipo,
            required String unidad,
            required int precioNetoCongelado,
            required double rendimiento,
            Value<double> perdidaPorcentaje = const Value.absent(),
          }) =>
              ProyectoApuItemsCompanion.insert(
            id: id,
            proyectoPartidaId: proyectoPartidaId,
            insumoOriginalId: insumoOriginalId,
            nombreInsumo: nombreInsumo,
            tipo: tipo,
            unidad: unidad,
            precioNetoCongelado: precioNetoCongelado,
            rendimiento: rendimiento,
            perdidaPorcentaje: perdidaPorcentaje,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ProyectoApuItemsTable, ProyectoApuItem>(table),
                    $$ProyectoApuItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({proyectoPartidaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (proyectoPartidaId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.proyectoPartidaId,
                    referencedTable: $$ProyectoApuItemsTableReferences
                        ._proyectoPartidaIdTable(db),
                    referencedColumn: $$ProyectoApuItemsTableReferences
                        ._proyectoPartidaIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ProyectoApuItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProyectoApuItemsTable,
    ProyectoApuItem,
    $$ProyectoApuItemsTableFilterComposer,
    $$ProyectoApuItemsTableOrderingComposer,
    $$ProyectoApuItemsTableAnnotationComposer,
    $$ProyectoApuItemsTableCreateCompanionBuilder,
    $$ProyectoApuItemsTableUpdateCompanionBuilder,
    (ProyectoApuItem, $$ProyectoApuItemsTableReferences),
    ProyectoApuItem,
    PrefetchHooks Function({bool proyectoPartidaId})>;
typedef $$MedicionesTableCreateCompanionBuilder = MedicionesCompanion Function({
  Value<int> id,
  required int proyectoPartidaId,
  required String sector,
  Value<double> veces,
  Value<double?> largo,
  Value<double?> ancho,
  Value<double?> alto,
  Value<bool> esDescuento,
  Value<String?> fotoPath,
  Value<String?> nota,
});
typedef $$MedicionesTableUpdateCompanionBuilder = MedicionesCompanion Function({
  Value<int> id,
  Value<int> proyectoPartidaId,
  Value<String> sector,
  Value<double> veces,
  Value<double?> largo,
  Value<double?> ancho,
  Value<double?> alto,
  Value<bool> esDescuento,
  Value<String?> fotoPath,
  Value<String?> nota,
});

final class $$MedicionesTableReferences
    extends BaseReferences<_$AppDatabase, $MedicionesTable, Medicion> {
  $$MedicionesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProyectoPartidasTable _proyectoPartidaIdTable(_$AppDatabase db) => db
      .proyectoPartidas
      .createAlias('mediciones__proyecto_partida_id__proyecto_partidas__id');

  $$ProyectoPartidasTableProcessedTableManager get proyectoPartidaId {
    final $_column = $_itemColumn<int>('proyecto_partida_id')!;

    final manager =
        $$ProyectoPartidasTableTableManager($_db, $_db.proyectoPartidas)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_proyectoPartidaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MedicionesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicionesTable> {
  $$MedicionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sector => $composableBuilder(
      column: $table.sector, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get veces => $composableBuilder(
      column: $table.veces, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get largo => $composableBuilder(
      column: $table.largo, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get ancho => $composableBuilder(
      column: $table.ancho, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get alto => $composableBuilder(
      column: $table.alto, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get esDescuento => $composableBuilder(
      column: $table.esDescuento, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fotoPath => $composableBuilder(
      column: $table.fotoPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nota => $composableBuilder(
      column: $table.nota, builder: (column) => ColumnFilters(column));

  $$ProyectoPartidasTableFilterComposer get proyectoPartidaId {
    final $$ProyectoPartidasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.proyectoPartidaId,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableFilterComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MedicionesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicionesTable> {
  $$MedicionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sector => $composableBuilder(
      column: $table.sector, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get veces => $composableBuilder(
      column: $table.veces, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get largo => $composableBuilder(
      column: $table.largo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get ancho => $composableBuilder(
      column: $table.ancho, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get alto => $composableBuilder(
      column: $table.alto, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get esDescuento => $composableBuilder(
      column: $table.esDescuento, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fotoPath => $composableBuilder(
      column: $table.fotoPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nota => $composableBuilder(
      column: $table.nota, builder: (column) => ColumnOrderings(column));

  $$ProyectoPartidasTableOrderingComposer get proyectoPartidaId {
    final $$ProyectoPartidasTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.proyectoPartidaId,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableOrderingComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MedicionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicionesTable> {
  $$MedicionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sector =>
      $composableBuilder(column: $table.sector, builder: (column) => column);

  GeneratedColumn<double> get veces =>
      $composableBuilder(column: $table.veces, builder: (column) => column);

  GeneratedColumn<double> get largo =>
      $composableBuilder(column: $table.largo, builder: (column) => column);

  GeneratedColumn<double> get ancho =>
      $composableBuilder(column: $table.ancho, builder: (column) => column);

  GeneratedColumn<double> get alto =>
      $composableBuilder(column: $table.alto, builder: (column) => column);

  GeneratedColumn<bool> get esDescuento => $composableBuilder(
      column: $table.esDescuento, builder: (column) => column);

  GeneratedColumn<String> get fotoPath =>
      $composableBuilder(column: $table.fotoPath, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  $$ProyectoPartidasTableAnnotationComposer get proyectoPartidaId {
    final $$ProyectoPartidasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.proyectoPartidaId,
        referencedTable: $db.proyectoPartidas,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProyectoPartidasTableAnnotationComposer(
              $db: $db,
              $table: $db.proyectoPartidas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MedicionesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MedicionesTable,
    Medicion,
    $$MedicionesTableFilterComposer,
    $$MedicionesTableOrderingComposer,
    $$MedicionesTableAnnotationComposer,
    $$MedicionesTableCreateCompanionBuilder,
    $$MedicionesTableUpdateCompanionBuilder,
    (Medicion, $$MedicionesTableReferences),
    Medicion,
    PrefetchHooks Function({bool proyectoPartidaId})> {
  $$MedicionesTableTableManager(_$AppDatabase db, $MedicionesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> proyectoPartidaId = const Value.absent(),
            Value<String> sector = const Value.absent(),
            Value<double> veces = const Value.absent(),
            Value<double?> largo = const Value.absent(),
            Value<double?> ancho = const Value.absent(),
            Value<double?> alto = const Value.absent(),
            Value<bool> esDescuento = const Value.absent(),
            Value<String?> fotoPath = const Value.absent(),
            Value<String?> nota = const Value.absent(),
          }) =>
              MedicionesCompanion(
            id: id,
            proyectoPartidaId: proyectoPartidaId,
            sector: sector,
            veces: veces,
            largo: largo,
            ancho: ancho,
            alto: alto,
            esDescuento: esDescuento,
            fotoPath: fotoPath,
            nota: nota,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int proyectoPartidaId,
            required String sector,
            Value<double> veces = const Value.absent(),
            Value<double?> largo = const Value.absent(),
            Value<double?> ancho = const Value.absent(),
            Value<double?> alto = const Value.absent(),
            Value<bool> esDescuento = const Value.absent(),
            Value<String?> fotoPath = const Value.absent(),
            Value<String?> nota = const Value.absent(),
          }) =>
              MedicionesCompanion.insert(
            id: id,
            proyectoPartidaId: proyectoPartidaId,
            sector: sector,
            veces: veces,
            largo: largo,
            ancho: ancho,
            alto: alto,
            esDescuento: esDescuento,
            fotoPath: fotoPath,
            nota: nota,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MedicionesTable, Medicion>(table),
                    $$MedicionesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({proyectoPartidaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (proyectoPartidaId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.proyectoPartidaId,
                    referencedTable:
                        $$MedicionesTableReferences._proyectoPartidaIdTable(db),
                    referencedColumn: $$MedicionesTableReferences
                        ._proyectoPartidaIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MedicionesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MedicionesTable,
    Medicion,
    $$MedicionesTableFilterComposer,
    $$MedicionesTableOrderingComposer,
    $$MedicionesTableAnnotationComposer,
    $$MedicionesTableCreateCompanionBuilder,
    $$MedicionesTableUpdateCompanionBuilder,
    (Medicion, $$MedicionesTableReferences),
    Medicion,
    PrefetchHooks Function({bool proyectoPartidaId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$InsumosTableTableManager get insumos =>
      $$InsumosTableTableManager(_db, _db.insumos);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$PartidasMaestroTableTableManager get partidasMaestro =>
      $$PartidasMaestroTableTableManager(_db, _db.partidasMaestro);
  $$ApuMaestroTableTableManager get apuMaestro =>
      $$ApuMaestroTableTableManager(_db, _db.apuMaestro);
  $$ProyectosTableTableManager get proyectos =>
      $$ProyectosTableTableManager(_db, _db.proyectos);
  $$ProyectoPartidasTableTableManager get proyectoPartidas =>
      $$ProyectoPartidasTableTableManager(_db, _db.proyectoPartidas);
  $$ProyectoApuItemsTableTableManager get proyectoApuItems =>
      $$ProyectoApuItemsTableTableManager(_db, _db.proyectoApuItems);
  $$MedicionesTableTableManager get mediciones =>
      $$MedicionesTableTableManager(_db, _db.mediciones);
}
