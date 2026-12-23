// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meowoirs_database.dart';

// ignore_for_file: type=lint
class $CatsTableTable extends CatsTable
    with TableInfo<$CatsTableTable, CatEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoUriMeta = const VerificationMeta(
    'photoUri',
  );
  @override
  late final GeneratedColumn<String> photoUri = GeneratedColumn<String>(
    'photo_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    photoUri,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cats';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('photo_uri')) {
      context.handle(
        _photoUriMeta,
        photoUri.isAcceptableOrUnknown(data['photo_uri']!, _photoUriMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CatEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      photoUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_uri'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CatsTableTable createAlias(String alias) {
    return $CatsTableTable(attachedDatabase, alias);
  }
}

class CatEntry extends DataClass implements Insertable<CatEntry> {
  final String id;
  final String name;
  final String type;
  final String? photoUri;
  final String? note;
  final int createdAt;
  const CatEntry({
    required this.id,
    required this.name,
    required this.type,
    this.photoUri,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || photoUri != null) {
      map['photo_uri'] = Variable<String>(photoUri);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CatsTableCompanion toCompanion(bool nullToAbsent) {
    return CatsTableCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      photoUri: photoUri == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUri),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory CatEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      photoUri: serializer.fromJson<String?>(json['photoUri']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'photoUri': serializer.toJson<String?>(photoUri),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CatEntry copyWith({
    String? id,
    String? name,
    String? type,
    Value<String?> photoUri = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? createdAt,
  }) => CatEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    photoUri: photoUri.present ? photoUri.value : this.photoUri,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  CatEntry copyWithCompanion(CatsTableCompanion data) {
    return CatEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      photoUri: data.photoUri.present ? data.photoUri.value : this.photoUri,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('photoUri: $photoUri, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, type, photoUri, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.photoUri == this.photoUri &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class CatsTableCompanion extends UpdateCompanion<CatEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String?> photoUri;
  final Value<String?> note;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CatsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.photoUri = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatsTableCompanion.insert({
    required String id,
    required String name,
    required String type,
    this.photoUri = const Value.absent(),
    this.note = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type),
       createdAt = Value(createdAt);
  static Insertable<CatEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? photoUri,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (photoUri != null) 'photo_uri': photoUri,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? type,
    Value<String?>? photoUri,
    Value<String?>? note,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CatsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      photoUri: photoUri ?? this.photoUri,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (photoUri.present) {
      map['photo_uri'] = Variable<String>(photoUri.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('photoUri: $photoUri, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemoriesTableTable extends MemoriesTable
    with TableInfo<$MemoriesTableTable, MemoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catIdMeta = const VerificationMeta('catId');
  @override
  late final GeneratedColumn<String> catId = GeneratedColumn<String>(
    'cat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catNameMeta = const VerificationMeta(
    'catName',
  );
  @override
  late final GeneratedColumn<String> catName = GeneratedColumn<String>(
    'cat_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoUriMeta = const VerificationMeta(
    'photoUri',
  );
  @override
  late final GeneratedColumn<String> photoUri = GeneratedColumn<String>(
    'photo_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catMoodMeta = const VerificationMeta(
    'catMood',
  );
  @override
  late final GeneratedColumn<String> catMood = GeneratedColumn<String>(
    'cat_mood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userMoodMeta = const VerificationMeta(
    'userMood',
  );
  @override
  late final GeneratedColumn<String> userMood = GeneratedColumn<String>(
    'user_mood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    catId,
    catName,
    note,
    photoUri,
    catMood,
    userMood,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memories';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('cat_id')) {
      context.handle(
        _catIdMeta,
        catId.isAcceptableOrUnknown(data['cat_id']!, _catIdMeta),
      );
    } else if (isInserting) {
      context.missing(_catIdMeta);
    }
    if (data.containsKey('cat_name')) {
      context.handle(
        _catNameMeta,
        catName.isAcceptableOrUnknown(data['cat_name']!, _catNameMeta),
      );
    } else if (isInserting) {
      context.missing(_catNameMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('photo_uri')) {
      context.handle(
        _photoUriMeta,
        photoUri.isAcceptableOrUnknown(data['photo_uri']!, _photoUriMeta),
      );
    }
    if (data.containsKey('cat_mood')) {
      context.handle(
        _catMoodMeta,
        catMood.isAcceptableOrUnknown(data['cat_mood']!, _catMoodMeta),
      );
    }
    if (data.containsKey('user_mood')) {
      context.handle(
        _userMoodMeta,
        userMood.isAcceptableOrUnknown(data['user_mood']!, _userMoodMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      catId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cat_id'],
      )!,
      catName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cat_name'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      photoUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_uri'],
      ),
      catMood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cat_mood'],
      ),
      userMood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_mood'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MemoriesTableTable createAlias(String alias) {
    return $MemoriesTableTable(attachedDatabase, alias);
  }
}

class MemoryEntry extends DataClass implements Insertable<MemoryEntry> {
  final String id;
  final String catId;
  final String catName;
  final String note;
  final String? photoUri;
  final String? catMood;
  final String? userMood;
  final int createdAt;
  const MemoryEntry({
    required this.id,
    required this.catId,
    required this.catName,
    required this.note,
    this.photoUri,
    this.catMood,
    this.userMood,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['cat_id'] = Variable<String>(catId);
    map['cat_name'] = Variable<String>(catName);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || photoUri != null) {
      map['photo_uri'] = Variable<String>(photoUri);
    }
    if (!nullToAbsent || catMood != null) {
      map['cat_mood'] = Variable<String>(catMood);
    }
    if (!nullToAbsent || userMood != null) {
      map['user_mood'] = Variable<String>(userMood);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  MemoriesTableCompanion toCompanion(bool nullToAbsent) {
    return MemoriesTableCompanion(
      id: Value(id),
      catId: Value(catId),
      catName: Value(catName),
      note: Value(note),
      photoUri: photoUri == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUri),
      catMood: catMood == null && nullToAbsent
          ? const Value.absent()
          : Value(catMood),
      userMood: userMood == null && nullToAbsent
          ? const Value.absent()
          : Value(userMood),
      createdAt: Value(createdAt),
    );
  }

  factory MemoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoryEntry(
      id: serializer.fromJson<String>(json['id']),
      catId: serializer.fromJson<String>(json['catId']),
      catName: serializer.fromJson<String>(json['catName']),
      note: serializer.fromJson<String>(json['note']),
      photoUri: serializer.fromJson<String?>(json['photoUri']),
      catMood: serializer.fromJson<String?>(json['catMood']),
      userMood: serializer.fromJson<String?>(json['userMood']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'catId': serializer.toJson<String>(catId),
      'catName': serializer.toJson<String>(catName),
      'note': serializer.toJson<String>(note),
      'photoUri': serializer.toJson<String?>(photoUri),
      'catMood': serializer.toJson<String?>(catMood),
      'userMood': serializer.toJson<String?>(userMood),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  MemoryEntry copyWith({
    String? id,
    String? catId,
    String? catName,
    String? note,
    Value<String?> photoUri = const Value.absent(),
    Value<String?> catMood = const Value.absent(),
    Value<String?> userMood = const Value.absent(),
    int? createdAt,
  }) => MemoryEntry(
    id: id ?? this.id,
    catId: catId ?? this.catId,
    catName: catName ?? this.catName,
    note: note ?? this.note,
    photoUri: photoUri.present ? photoUri.value : this.photoUri,
    catMood: catMood.present ? catMood.value : this.catMood,
    userMood: userMood.present ? userMood.value : this.userMood,
    createdAt: createdAt ?? this.createdAt,
  );
  MemoryEntry copyWithCompanion(MemoriesTableCompanion data) {
    return MemoryEntry(
      id: data.id.present ? data.id.value : this.id,
      catId: data.catId.present ? data.catId.value : this.catId,
      catName: data.catName.present ? data.catName.value : this.catName,
      note: data.note.present ? data.note.value : this.note,
      photoUri: data.photoUri.present ? data.photoUri.value : this.photoUri,
      catMood: data.catMood.present ? data.catMood.value : this.catMood,
      userMood: data.userMood.present ? data.userMood.value : this.userMood,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemoryEntry(')
          ..write('id: $id, ')
          ..write('catId: $catId, ')
          ..write('catName: $catName, ')
          ..write('note: $note, ')
          ..write('photoUri: $photoUri, ')
          ..write('catMood: $catMood, ')
          ..write('userMood: $userMood, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    catId,
    catName,
    note,
    photoUri,
    catMood,
    userMood,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoryEntry &&
          other.id == this.id &&
          other.catId == this.catId &&
          other.catName == this.catName &&
          other.note == this.note &&
          other.photoUri == this.photoUri &&
          other.catMood == this.catMood &&
          other.userMood == this.userMood &&
          other.createdAt == this.createdAt);
}

class MemoriesTableCompanion extends UpdateCompanion<MemoryEntry> {
  final Value<String> id;
  final Value<String> catId;
  final Value<String> catName;
  final Value<String> note;
  final Value<String?> photoUri;
  final Value<String?> catMood;
  final Value<String?> userMood;
  final Value<int> createdAt;
  final Value<int> rowid;
  const MemoriesTableCompanion({
    this.id = const Value.absent(),
    this.catId = const Value.absent(),
    this.catName = const Value.absent(),
    this.note = const Value.absent(),
    this.photoUri = const Value.absent(),
    this.catMood = const Value.absent(),
    this.userMood = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemoriesTableCompanion.insert({
    required String id,
    required String catId,
    required String catName,
    required String note,
    this.photoUri = const Value.absent(),
    this.catMood = const Value.absent(),
    this.userMood = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       catId = Value(catId),
       catName = Value(catName),
       note = Value(note),
       createdAt = Value(createdAt);
  static Insertable<MemoryEntry> custom({
    Expression<String>? id,
    Expression<String>? catId,
    Expression<String>? catName,
    Expression<String>? note,
    Expression<String>? photoUri,
    Expression<String>? catMood,
    Expression<String>? userMood,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (catId != null) 'cat_id': catId,
      if (catName != null) 'cat_name': catName,
      if (note != null) 'note': note,
      if (photoUri != null) 'photo_uri': photoUri,
      if (catMood != null) 'cat_mood': catMood,
      if (userMood != null) 'user_mood': userMood,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemoriesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? catId,
    Value<String>? catName,
    Value<String>? note,
    Value<String?>? photoUri,
    Value<String?>? catMood,
    Value<String?>? userMood,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return MemoriesTableCompanion(
      id: id ?? this.id,
      catId: catId ?? this.catId,
      catName: catName ?? this.catName,
      note: note ?? this.note,
      photoUri: photoUri ?? this.photoUri,
      catMood: catMood ?? this.catMood,
      userMood: userMood ?? this.userMood,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (catId.present) {
      map['cat_id'] = Variable<String>(catId.value);
    }
    if (catName.present) {
      map['cat_name'] = Variable<String>(catName.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (photoUri.present) {
      map['photo_uri'] = Variable<String>(photoUri.value);
    }
    if (catMood.present) {
      map['cat_mood'] = Variable<String>(catMood.value);
    }
    if (userMood.present) {
      map['user_mood'] = Variable<String>(userMood.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoriesTableCompanion(')
          ..write('id: $id, ')
          ..write('catId: $catId, ')
          ..write('catName: $catName, ')
          ..write('note: $note, ')
          ..write('photoUri: $photoUri, ')
          ..write('catMood: $catMood, ')
          ..write('userMood: $userMood, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CollagesTableTable extends CollagesTable
    with TableInfo<$CollagesTableTable, CollageEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollagesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourcePhotoUrisJsonMeta =
      const VerificationMeta('sourcePhotoUrisJson');
  @override
  late final GeneratedColumn<String> sourcePhotoUrisJson =
      GeneratedColumn<String>(
        'source_photo_uris_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _includeTextOverlayMeta =
      const VerificationMeta('includeTextOverlay');
  @override
  late final GeneratedColumn<bool> includeTextOverlay = GeneratedColumn<bool>(
    'include_text_overlay',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("include_text_overlay" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _presetQuoteMeta = const VerificationMeta(
    'presetQuote',
  );
  @override
  late final GeneratedColumn<String> presetQuote = GeneratedColumn<String>(
    'preset_quote',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _customCaptionMeta = const VerificationMeta(
    'customCaption',
  );
  @override
  late final GeneratedColumn<String> customCaption = GeneratedColumn<String>(
    'custom_caption',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _catIdMeta = const VerificationMeta('catId');
  @override
  late final GeneratedColumn<String> catId = GeneratedColumn<String>(
    'cat_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catNameMeta = const VerificationMeta(
    'catName',
  );
  @override
  late final GeneratedColumn<String> catName = GeneratedColumn<String>(
    'cat_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _memoryDateIsoMeta = const VerificationMeta(
    'memoryDateIso',
  );
  @override
  late final GeneratedColumn<String> memoryDateIso = GeneratedColumn<String>(
    'memory_date_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _includeAppBrandingMeta =
      const VerificationMeta('includeAppBranding');
  @override
  late final GeneratedColumn<bool> includeAppBranding = GeneratedColumn<bool>(
    'include_app_branding',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("include_app_branding" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _exportedFilePathMeta = const VerificationMeta(
    'exportedFilePath',
  );
  @override
  late final GeneratedColumn<String> exportedFilePath = GeneratedColumn<String>(
    'exported_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editorStateJsonMeta = const VerificationMeta(
    'editorStateJson',
  );
  @override
  late final GeneratedColumn<String> editorStateJson = GeneratedColumn<String>(
    'editor_state_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _thumbnailFilePathMeta = const VerificationMeta(
    'thumbnailFilePath',
  );
  @override
  late final GeneratedColumn<String> thumbnailFilePath =
      GeneratedColumn<String>(
        'thumbnail_file_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _watermarkCornerMeta = const VerificationMeta(
    'watermarkCorner',
  );
  @override
  late final GeneratedColumn<String> watermarkCorner = GeneratedColumn<String>(
    'watermark_corner',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exportMetadataJsonMeta =
      const VerificationMeta('exportMetadataJson');
  @override
  late final GeneratedColumn<String> exportMetadataJson =
      GeneratedColumn<String>(
        'export_metadata_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    sourcePhotoUrisJson,
    includeTextOverlay,
    presetQuote,
    customCaption,
    catId,
    catName,
    memoryDateIso,
    includeAppBranding,
    exportedFilePath,
    editorStateJson,
    title,
    thumbnailFilePath,
    watermarkCorner,
    exportMetadataJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collages';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollageEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('source_photo_uris_json')) {
      context.handle(
        _sourcePhotoUrisJsonMeta,
        sourcePhotoUrisJson.isAcceptableOrUnknown(
          data['source_photo_uris_json']!,
          _sourcePhotoUrisJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourcePhotoUrisJsonMeta);
    }
    if (data.containsKey('include_text_overlay')) {
      context.handle(
        _includeTextOverlayMeta,
        includeTextOverlay.isAcceptableOrUnknown(
          data['include_text_overlay']!,
          _includeTextOverlayMeta,
        ),
      );
    }
    if (data.containsKey('preset_quote')) {
      context.handle(
        _presetQuoteMeta,
        presetQuote.isAcceptableOrUnknown(
          data['preset_quote']!,
          _presetQuoteMeta,
        ),
      );
    }
    if (data.containsKey('custom_caption')) {
      context.handle(
        _customCaptionMeta,
        customCaption.isAcceptableOrUnknown(
          data['custom_caption']!,
          _customCaptionMeta,
        ),
      );
    }
    if (data.containsKey('cat_id')) {
      context.handle(
        _catIdMeta,
        catId.isAcceptableOrUnknown(data['cat_id']!, _catIdMeta),
      );
    }
    if (data.containsKey('cat_name')) {
      context.handle(
        _catNameMeta,
        catName.isAcceptableOrUnknown(data['cat_name']!, _catNameMeta),
      );
    }
    if (data.containsKey('memory_date_iso')) {
      context.handle(
        _memoryDateIsoMeta,
        memoryDateIso.isAcceptableOrUnknown(
          data['memory_date_iso']!,
          _memoryDateIsoMeta,
        ),
      );
    }
    if (data.containsKey('include_app_branding')) {
      context.handle(
        _includeAppBrandingMeta,
        includeAppBranding.isAcceptableOrUnknown(
          data['include_app_branding']!,
          _includeAppBrandingMeta,
        ),
      );
    }
    if (data.containsKey('exported_file_path')) {
      context.handle(
        _exportedFilePathMeta,
        exportedFilePath.isAcceptableOrUnknown(
          data['exported_file_path']!,
          _exportedFilePathMeta,
        ),
      );
    }
    if (data.containsKey('editor_state_json')) {
      context.handle(
        _editorStateJsonMeta,
        editorStateJson.isAcceptableOrUnknown(
          data['editor_state_json']!,
          _editorStateJsonMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('thumbnail_file_path')) {
      context.handle(
        _thumbnailFilePathMeta,
        thumbnailFilePath.isAcceptableOrUnknown(
          data['thumbnail_file_path']!,
          _thumbnailFilePathMeta,
        ),
      );
    }
    if (data.containsKey('watermark_corner')) {
      context.handle(
        _watermarkCornerMeta,
        watermarkCorner.isAcceptableOrUnknown(
          data['watermark_corner']!,
          _watermarkCornerMeta,
        ),
      );
    }
    if (data.containsKey('export_metadata_json')) {
      context.handle(
        _exportMetadataJsonMeta,
        exportMetadataJson.isAcceptableOrUnknown(
          data['export_metadata_json']!,
          _exportMetadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CollageEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollageEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      sourcePhotoUrisJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_photo_uris_json'],
      )!,
      includeTextOverlay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}include_text_overlay'],
      )!,
      presetQuote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset_quote'],
      )!,
      customCaption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_caption'],
      )!,
      catId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cat_id'],
      ),
      catName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cat_name'],
      ),
      memoryDateIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memory_date_iso'],
      ),
      includeAppBranding: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}include_app_branding'],
      )!,
      exportedFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exported_file_path'],
      ),
      editorStateJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}editor_state_json'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      thumbnailFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_file_path'],
      ),
      watermarkCorner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watermark_corner'],
      ),
      exportMetadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}export_metadata_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CollagesTableTable createAlias(String alias) {
    return $CollagesTableTable(attachedDatabase, alias);
  }
}

class CollageEntry extends DataClass implements Insertable<CollageEntry> {
  final String id;
  final String templateId;
  final String sourcePhotoUrisJson;
  final bool includeTextOverlay;
  final String presetQuote;
  final String customCaption;
  final String? catId;
  final String? catName;
  final String? memoryDateIso;
  final bool includeAppBranding;
  final String? exportedFilePath;
  final String? editorStateJson;
  final String title;
  final String? thumbnailFilePath;
  final String? watermarkCorner;
  final String? exportMetadataJson;
  final int createdAt;
  final int updatedAt;
  const CollageEntry({
    required this.id,
    required this.templateId,
    required this.sourcePhotoUrisJson,
    required this.includeTextOverlay,
    required this.presetQuote,
    required this.customCaption,
    this.catId,
    this.catName,
    this.memoryDateIso,
    required this.includeAppBranding,
    this.exportedFilePath,
    this.editorStateJson,
    required this.title,
    this.thumbnailFilePath,
    this.watermarkCorner,
    this.exportMetadataJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['template_id'] = Variable<String>(templateId);
    map['source_photo_uris_json'] = Variable<String>(sourcePhotoUrisJson);
    map['include_text_overlay'] = Variable<bool>(includeTextOverlay);
    map['preset_quote'] = Variable<String>(presetQuote);
    map['custom_caption'] = Variable<String>(customCaption);
    if (!nullToAbsent || catId != null) {
      map['cat_id'] = Variable<String>(catId);
    }
    if (!nullToAbsent || catName != null) {
      map['cat_name'] = Variable<String>(catName);
    }
    if (!nullToAbsent || memoryDateIso != null) {
      map['memory_date_iso'] = Variable<String>(memoryDateIso);
    }
    map['include_app_branding'] = Variable<bool>(includeAppBranding);
    if (!nullToAbsent || exportedFilePath != null) {
      map['exported_file_path'] = Variable<String>(exportedFilePath);
    }
    if (!nullToAbsent || editorStateJson != null) {
      map['editor_state_json'] = Variable<String>(editorStateJson);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || thumbnailFilePath != null) {
      map['thumbnail_file_path'] = Variable<String>(thumbnailFilePath);
    }
    if (!nullToAbsent || watermarkCorner != null) {
      map['watermark_corner'] = Variable<String>(watermarkCorner);
    }
    if (!nullToAbsent || exportMetadataJson != null) {
      map['export_metadata_json'] = Variable<String>(exportMetadataJson);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CollagesTableCompanion toCompanion(bool nullToAbsent) {
    return CollagesTableCompanion(
      id: Value(id),
      templateId: Value(templateId),
      sourcePhotoUrisJson: Value(sourcePhotoUrisJson),
      includeTextOverlay: Value(includeTextOverlay),
      presetQuote: Value(presetQuote),
      customCaption: Value(customCaption),
      catId: catId == null && nullToAbsent
          ? const Value.absent()
          : Value(catId),
      catName: catName == null && nullToAbsent
          ? const Value.absent()
          : Value(catName),
      memoryDateIso: memoryDateIso == null && nullToAbsent
          ? const Value.absent()
          : Value(memoryDateIso),
      includeAppBranding: Value(includeAppBranding),
      exportedFilePath: exportedFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(exportedFilePath),
      editorStateJson: editorStateJson == null && nullToAbsent
          ? const Value.absent()
          : Value(editorStateJson),
      title: Value(title),
      thumbnailFilePath: thumbnailFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailFilePath),
      watermarkCorner: watermarkCorner == null && nullToAbsent
          ? const Value.absent()
          : Value(watermarkCorner),
      exportMetadataJson: exportMetadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(exportMetadataJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CollageEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollageEntry(
      id: serializer.fromJson<String>(json['id']),
      templateId: serializer.fromJson<String>(json['templateId']),
      sourcePhotoUrisJson: serializer.fromJson<String>(
        json['sourcePhotoUrisJson'],
      ),
      includeTextOverlay: serializer.fromJson<bool>(json['includeTextOverlay']),
      presetQuote: serializer.fromJson<String>(json['presetQuote']),
      customCaption: serializer.fromJson<String>(json['customCaption']),
      catId: serializer.fromJson<String?>(json['catId']),
      catName: serializer.fromJson<String?>(json['catName']),
      memoryDateIso: serializer.fromJson<String?>(json['memoryDateIso']),
      includeAppBranding: serializer.fromJson<bool>(json['includeAppBranding']),
      exportedFilePath: serializer.fromJson<String?>(json['exportedFilePath']),
      editorStateJson: serializer.fromJson<String?>(json['editorStateJson']),
      title: serializer.fromJson<String>(json['title']),
      thumbnailFilePath: serializer.fromJson<String?>(
        json['thumbnailFilePath'],
      ),
      watermarkCorner: serializer.fromJson<String?>(json['watermarkCorner']),
      exportMetadataJson: serializer.fromJson<String?>(
        json['exportMetadataJson'],
      ),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'templateId': serializer.toJson<String>(templateId),
      'sourcePhotoUrisJson': serializer.toJson<String>(sourcePhotoUrisJson),
      'includeTextOverlay': serializer.toJson<bool>(includeTextOverlay),
      'presetQuote': serializer.toJson<String>(presetQuote),
      'customCaption': serializer.toJson<String>(customCaption),
      'catId': serializer.toJson<String?>(catId),
      'catName': serializer.toJson<String?>(catName),
      'memoryDateIso': serializer.toJson<String?>(memoryDateIso),
      'includeAppBranding': serializer.toJson<bool>(includeAppBranding),
      'exportedFilePath': serializer.toJson<String?>(exportedFilePath),
      'editorStateJson': serializer.toJson<String?>(editorStateJson),
      'title': serializer.toJson<String>(title),
      'thumbnailFilePath': serializer.toJson<String?>(thumbnailFilePath),
      'watermarkCorner': serializer.toJson<String?>(watermarkCorner),
      'exportMetadataJson': serializer.toJson<String?>(exportMetadataJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  CollageEntry copyWith({
    String? id,
    String? templateId,
    String? sourcePhotoUrisJson,
    bool? includeTextOverlay,
    String? presetQuote,
    String? customCaption,
    Value<String?> catId = const Value.absent(),
    Value<String?> catName = const Value.absent(),
    Value<String?> memoryDateIso = const Value.absent(),
    bool? includeAppBranding,
    Value<String?> exportedFilePath = const Value.absent(),
    Value<String?> editorStateJson = const Value.absent(),
    String? title,
    Value<String?> thumbnailFilePath = const Value.absent(),
    Value<String?> watermarkCorner = const Value.absent(),
    Value<String?> exportMetadataJson = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => CollageEntry(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    sourcePhotoUrisJson: sourcePhotoUrisJson ?? this.sourcePhotoUrisJson,
    includeTextOverlay: includeTextOverlay ?? this.includeTextOverlay,
    presetQuote: presetQuote ?? this.presetQuote,
    customCaption: customCaption ?? this.customCaption,
    catId: catId.present ? catId.value : this.catId,
    catName: catName.present ? catName.value : this.catName,
    memoryDateIso: memoryDateIso.present
        ? memoryDateIso.value
        : this.memoryDateIso,
    includeAppBranding: includeAppBranding ?? this.includeAppBranding,
    exportedFilePath: exportedFilePath.present
        ? exportedFilePath.value
        : this.exportedFilePath,
    editorStateJson: editorStateJson.present
        ? editorStateJson.value
        : this.editorStateJson,
    title: title ?? this.title,
    thumbnailFilePath: thumbnailFilePath.present
        ? thumbnailFilePath.value
        : this.thumbnailFilePath,
    watermarkCorner: watermarkCorner.present
        ? watermarkCorner.value
        : this.watermarkCorner,
    exportMetadataJson: exportMetadataJson.present
        ? exportMetadataJson.value
        : this.exportMetadataJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CollageEntry copyWithCompanion(CollagesTableCompanion data) {
    return CollageEntry(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      sourcePhotoUrisJson: data.sourcePhotoUrisJson.present
          ? data.sourcePhotoUrisJson.value
          : this.sourcePhotoUrisJson,
      includeTextOverlay: data.includeTextOverlay.present
          ? data.includeTextOverlay.value
          : this.includeTextOverlay,
      presetQuote: data.presetQuote.present
          ? data.presetQuote.value
          : this.presetQuote,
      customCaption: data.customCaption.present
          ? data.customCaption.value
          : this.customCaption,
      catId: data.catId.present ? data.catId.value : this.catId,
      catName: data.catName.present ? data.catName.value : this.catName,
      memoryDateIso: data.memoryDateIso.present
          ? data.memoryDateIso.value
          : this.memoryDateIso,
      includeAppBranding: data.includeAppBranding.present
          ? data.includeAppBranding.value
          : this.includeAppBranding,
      exportedFilePath: data.exportedFilePath.present
          ? data.exportedFilePath.value
          : this.exportedFilePath,
      editorStateJson: data.editorStateJson.present
          ? data.editorStateJson.value
          : this.editorStateJson,
      title: data.title.present ? data.title.value : this.title,
      thumbnailFilePath: data.thumbnailFilePath.present
          ? data.thumbnailFilePath.value
          : this.thumbnailFilePath,
      watermarkCorner: data.watermarkCorner.present
          ? data.watermarkCorner.value
          : this.watermarkCorner,
      exportMetadataJson: data.exportMetadataJson.present
          ? data.exportMetadataJson.value
          : this.exportMetadataJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollageEntry(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('sourcePhotoUrisJson: $sourcePhotoUrisJson, ')
          ..write('includeTextOverlay: $includeTextOverlay, ')
          ..write('presetQuote: $presetQuote, ')
          ..write('customCaption: $customCaption, ')
          ..write('catId: $catId, ')
          ..write('catName: $catName, ')
          ..write('memoryDateIso: $memoryDateIso, ')
          ..write('includeAppBranding: $includeAppBranding, ')
          ..write('exportedFilePath: $exportedFilePath, ')
          ..write('editorStateJson: $editorStateJson, ')
          ..write('title: $title, ')
          ..write('thumbnailFilePath: $thumbnailFilePath, ')
          ..write('watermarkCorner: $watermarkCorner, ')
          ..write('exportMetadataJson: $exportMetadataJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    templateId,
    sourcePhotoUrisJson,
    includeTextOverlay,
    presetQuote,
    customCaption,
    catId,
    catName,
    memoryDateIso,
    includeAppBranding,
    exportedFilePath,
    editorStateJson,
    title,
    thumbnailFilePath,
    watermarkCorner,
    exportMetadataJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollageEntry &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.sourcePhotoUrisJson == this.sourcePhotoUrisJson &&
          other.includeTextOverlay == this.includeTextOverlay &&
          other.presetQuote == this.presetQuote &&
          other.customCaption == this.customCaption &&
          other.catId == this.catId &&
          other.catName == this.catName &&
          other.memoryDateIso == this.memoryDateIso &&
          other.includeAppBranding == this.includeAppBranding &&
          other.exportedFilePath == this.exportedFilePath &&
          other.editorStateJson == this.editorStateJson &&
          other.title == this.title &&
          other.thumbnailFilePath == this.thumbnailFilePath &&
          other.watermarkCorner == this.watermarkCorner &&
          other.exportMetadataJson == this.exportMetadataJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CollagesTableCompanion extends UpdateCompanion<CollageEntry> {
  final Value<String> id;
  final Value<String> templateId;
  final Value<String> sourcePhotoUrisJson;
  final Value<bool> includeTextOverlay;
  final Value<String> presetQuote;
  final Value<String> customCaption;
  final Value<String?> catId;
  final Value<String?> catName;
  final Value<String?> memoryDateIso;
  final Value<bool> includeAppBranding;
  final Value<String?> exportedFilePath;
  final Value<String?> editorStateJson;
  final Value<String> title;
  final Value<String?> thumbnailFilePath;
  final Value<String?> watermarkCorner;
  final Value<String?> exportMetadataJson;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const CollagesTableCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.sourcePhotoUrisJson = const Value.absent(),
    this.includeTextOverlay = const Value.absent(),
    this.presetQuote = const Value.absent(),
    this.customCaption = const Value.absent(),
    this.catId = const Value.absent(),
    this.catName = const Value.absent(),
    this.memoryDateIso = const Value.absent(),
    this.includeAppBranding = const Value.absent(),
    this.exportedFilePath = const Value.absent(),
    this.editorStateJson = const Value.absent(),
    this.title = const Value.absent(),
    this.thumbnailFilePath = const Value.absent(),
    this.watermarkCorner = const Value.absent(),
    this.exportMetadataJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CollagesTableCompanion.insert({
    required String id,
    required String templateId,
    required String sourcePhotoUrisJson,
    this.includeTextOverlay = const Value.absent(),
    this.presetQuote = const Value.absent(),
    this.customCaption = const Value.absent(),
    this.catId = const Value.absent(),
    this.catName = const Value.absent(),
    this.memoryDateIso = const Value.absent(),
    this.includeAppBranding = const Value.absent(),
    this.exportedFilePath = const Value.absent(),
    this.editorStateJson = const Value.absent(),
    this.title = const Value.absent(),
    this.thumbnailFilePath = const Value.absent(),
    this.watermarkCorner = const Value.absent(),
    this.exportMetadataJson = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       templateId = Value(templateId),
       sourcePhotoUrisJson = Value(sourcePhotoUrisJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CollageEntry> custom({
    Expression<String>? id,
    Expression<String>? templateId,
    Expression<String>? sourcePhotoUrisJson,
    Expression<bool>? includeTextOverlay,
    Expression<String>? presetQuote,
    Expression<String>? customCaption,
    Expression<String>? catId,
    Expression<String>? catName,
    Expression<String>? memoryDateIso,
    Expression<bool>? includeAppBranding,
    Expression<String>? exportedFilePath,
    Expression<String>? editorStateJson,
    Expression<String>? title,
    Expression<String>? thumbnailFilePath,
    Expression<String>? watermarkCorner,
    Expression<String>? exportMetadataJson,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (sourcePhotoUrisJson != null)
        'source_photo_uris_json': sourcePhotoUrisJson,
      if (includeTextOverlay != null)
        'include_text_overlay': includeTextOverlay,
      if (presetQuote != null) 'preset_quote': presetQuote,
      if (customCaption != null) 'custom_caption': customCaption,
      if (catId != null) 'cat_id': catId,
      if (catName != null) 'cat_name': catName,
      if (memoryDateIso != null) 'memory_date_iso': memoryDateIso,
      if (includeAppBranding != null)
        'include_app_branding': includeAppBranding,
      if (exportedFilePath != null) 'exported_file_path': exportedFilePath,
      if (editorStateJson != null) 'editor_state_json': editorStateJson,
      if (title != null) 'title': title,
      if (thumbnailFilePath != null) 'thumbnail_file_path': thumbnailFilePath,
      if (watermarkCorner != null) 'watermark_corner': watermarkCorner,
      if (exportMetadataJson != null)
        'export_metadata_json': exportMetadataJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CollagesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? templateId,
    Value<String>? sourcePhotoUrisJson,
    Value<bool>? includeTextOverlay,
    Value<String>? presetQuote,
    Value<String>? customCaption,
    Value<String?>? catId,
    Value<String?>? catName,
    Value<String?>? memoryDateIso,
    Value<bool>? includeAppBranding,
    Value<String?>? exportedFilePath,
    Value<String?>? editorStateJson,
    Value<String>? title,
    Value<String?>? thumbnailFilePath,
    Value<String?>? watermarkCorner,
    Value<String?>? exportMetadataJson,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return CollagesTableCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      sourcePhotoUrisJson: sourcePhotoUrisJson ?? this.sourcePhotoUrisJson,
      includeTextOverlay: includeTextOverlay ?? this.includeTextOverlay,
      presetQuote: presetQuote ?? this.presetQuote,
      customCaption: customCaption ?? this.customCaption,
      catId: catId ?? this.catId,
      catName: catName ?? this.catName,
      memoryDateIso: memoryDateIso ?? this.memoryDateIso,
      includeAppBranding: includeAppBranding ?? this.includeAppBranding,
      exportedFilePath: exportedFilePath ?? this.exportedFilePath,
      editorStateJson: editorStateJson ?? this.editorStateJson,
      title: title ?? this.title,
      thumbnailFilePath: thumbnailFilePath ?? this.thumbnailFilePath,
      watermarkCorner: watermarkCorner ?? this.watermarkCorner,
      exportMetadataJson: exportMetadataJson ?? this.exportMetadataJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (sourcePhotoUrisJson.present) {
      map['source_photo_uris_json'] = Variable<String>(
        sourcePhotoUrisJson.value,
      );
    }
    if (includeTextOverlay.present) {
      map['include_text_overlay'] = Variable<bool>(includeTextOverlay.value);
    }
    if (presetQuote.present) {
      map['preset_quote'] = Variable<String>(presetQuote.value);
    }
    if (customCaption.present) {
      map['custom_caption'] = Variable<String>(customCaption.value);
    }
    if (catId.present) {
      map['cat_id'] = Variable<String>(catId.value);
    }
    if (catName.present) {
      map['cat_name'] = Variable<String>(catName.value);
    }
    if (memoryDateIso.present) {
      map['memory_date_iso'] = Variable<String>(memoryDateIso.value);
    }
    if (includeAppBranding.present) {
      map['include_app_branding'] = Variable<bool>(includeAppBranding.value);
    }
    if (exportedFilePath.present) {
      map['exported_file_path'] = Variable<String>(exportedFilePath.value);
    }
    if (editorStateJson.present) {
      map['editor_state_json'] = Variable<String>(editorStateJson.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (thumbnailFilePath.present) {
      map['thumbnail_file_path'] = Variable<String>(thumbnailFilePath.value);
    }
    if (watermarkCorner.present) {
      map['watermark_corner'] = Variable<String>(watermarkCorner.value);
    }
    if (exportMetadataJson.present) {
      map['export_metadata_json'] = Variable<String>(exportMetadataJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollagesTableCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('sourcePhotoUrisJson: $sourcePhotoUrisJson, ')
          ..write('includeTextOverlay: $includeTextOverlay, ')
          ..write('presetQuote: $presetQuote, ')
          ..write('customCaption: $customCaption, ')
          ..write('catId: $catId, ')
          ..write('catName: $catName, ')
          ..write('memoryDateIso: $memoryDateIso, ')
          ..write('includeAppBranding: $includeAppBranding, ')
          ..write('exportedFilePath: $exportedFilePath, ')
          ..write('editorStateJson: $editorStateJson, ')
          ..write('title: $title, ')
          ..write('thumbnailFilePath: $thumbnailFilePath, ')
          ..write('watermarkCorner: $watermarkCorner, ')
          ..write('exportMetadataJson: $exportMetadataJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$MeowoirsDatabase extends GeneratedDatabase {
  _$MeowoirsDatabase(QueryExecutor e) : super(e);
  $MeowoirsDatabaseManager get managers => $MeowoirsDatabaseManager(this);
  late final $CatsTableTable catsTable = $CatsTableTable(this);
  late final $MemoriesTableTable memoriesTable = $MemoriesTableTable(this);
  late final $CollagesTableTable collagesTable = $CollagesTableTable(this);
  late final CatDao catDao = CatDao(this as MeowoirsDatabase);
  late final MemoryDao memoryDao = MemoryDao(this as MeowoirsDatabase);
  late final CollageDao collageDao = CollageDao(this as MeowoirsDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    catsTable,
    memoriesTable,
    collagesTable,
  ];
}

typedef $$CatsTableTableCreateCompanionBuilder = CatsTableCompanion Function({
  required String id,
  required String name,
  required String type,
  Value<String?> photoUri,
  Value<String?> note,
  required int createdAt,
  Value<int> rowid,
});
typedef $$CatsTableTableUpdateCompanionBuilder = CatsTableCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> type,
  Value<String?> photoUri,
  Value<String?> note,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$CatsTableTableFilterComposer
    extends Composer<_$MeowoirsDatabase, $CatsTableTable> {
  $$CatsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUri => $composableBuilder(
    column: $table.photoUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CatsTableTableOrderingComposer
    extends Composer<_$MeowoirsDatabase, $CatsTableTable> {
  $$CatsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUri => $composableBuilder(
    column: $table.photoUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CatsTableTableAnnotationComposer
    extends Composer<_$MeowoirsDatabase, $CatsTableTable> {
  $$CatsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get photoUri =>
      $composableBuilder(column: $table.photoUri, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CatsTableTableTableManager
    extends
        RootTableManager<
          _$MeowoirsDatabase,
          $CatsTableTable,
          CatEntry,
          $$CatsTableTableFilterComposer,
          $$CatsTableTableOrderingComposer,
          $$CatsTableTableAnnotationComposer,
          $$CatsTableTableCreateCompanionBuilder,
          $$CatsTableTableUpdateCompanionBuilder,
          (
            CatEntry,
            BaseReferences<_$MeowoirsDatabase, $CatsTableTable, CatEntry>,
          ),
          CatEntry,
          PrefetchHooks Function()
        > {
  $$CatsTableTableTableManager(_$MeowoirsDatabase db, $CatsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> photoUri = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatsTableCompanion(
                id: id,
                name: name,
                type: type,
                photoUri: photoUri,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String type,
                Value<String?> photoUri = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CatsTableCompanion.insert(
                id: id,
                name: name,
                type: type,
                photoUri: photoUri,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatsTableTable, CatEntry>(table),
                  BaseReferences<_$MeowoirsDatabase, $CatsTableTable, CatEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CatsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$MeowoirsDatabase,
      $CatsTableTable,
      CatEntry,
      $$CatsTableTableFilterComposer,
      $$CatsTableTableOrderingComposer,
      $$CatsTableTableAnnotationComposer,
      $$CatsTableTableCreateCompanionBuilder,
      $$CatsTableTableUpdateCompanionBuilder,
      (CatEntry, BaseReferences<_$MeowoirsDatabase, $CatsTableTable, CatEntry>),
      CatEntry,
      PrefetchHooks Function()
    >;
typedef $$MemoriesTableTableCreateCompanionBuilder =
    MemoriesTableCompanion Function({
      required String id,
      required String catId,
      required String catName,
      required String note,
      Value<String?> photoUri,
      Value<String?> catMood,
      Value<String?> userMood,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$MemoriesTableTableUpdateCompanionBuilder =
    MemoriesTableCompanion Function({
      Value<String> id,
      Value<String> catId,
      Value<String> catName,
      Value<String> note,
      Value<String?> photoUri,
      Value<String?> catMood,
      Value<String?> userMood,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$MemoriesTableTableFilterComposer
    extends Composer<_$MeowoirsDatabase, $MemoriesTableTable> {
  $$MemoriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catId => $composableBuilder(
    column: $table.catId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catName => $composableBuilder(
    column: $table.catName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUri => $composableBuilder(
    column: $table.photoUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catMood => $composableBuilder(
    column: $table.catMood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userMood => $composableBuilder(
    column: $table.userMood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemoriesTableTableOrderingComposer
    extends Composer<_$MeowoirsDatabase, $MemoriesTableTable> {
  $$MemoriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catId => $composableBuilder(
    column: $table.catId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catName => $composableBuilder(
    column: $table.catName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUri => $composableBuilder(
    column: $table.photoUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catMood => $composableBuilder(
    column: $table.catMood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userMood => $composableBuilder(
    column: $table.userMood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemoriesTableTableAnnotationComposer
    extends Composer<_$MeowoirsDatabase, $MemoriesTableTable> {
  $$MemoriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get catId =>
      $composableBuilder(column: $table.catId, builder: (column) => column);

  GeneratedColumn<String> get catName =>
      $composableBuilder(column: $table.catName, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get photoUri =>
      $composableBuilder(column: $table.photoUri, builder: (column) => column);

  GeneratedColumn<String> get catMood =>
      $composableBuilder(column: $table.catMood, builder: (column) => column);

  GeneratedColumn<String> get userMood =>
      $composableBuilder(column: $table.userMood, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MemoriesTableTableTableManager
    extends
        RootTableManager<
          _$MeowoirsDatabase,
          $MemoriesTableTable,
          MemoryEntry,
          $$MemoriesTableTableFilterComposer,
          $$MemoriesTableTableOrderingComposer,
          $$MemoriesTableTableAnnotationComposer,
          $$MemoriesTableTableCreateCompanionBuilder,
          $$MemoriesTableTableUpdateCompanionBuilder,
          (
            MemoryEntry,
            BaseReferences<
              _$MeowoirsDatabase,
              $MemoriesTableTable,
              MemoryEntry
            >,
          ),
          MemoryEntry,
          PrefetchHooks Function()
        > {
  $$MemoriesTableTableTableManager(
    _$MeowoirsDatabase db,
    $MemoriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> catId = const Value.absent(),
                Value<String> catName = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> photoUri = const Value.absent(),
                Value<String?> catMood = const Value.absent(),
                Value<String?> userMood = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemoriesTableCompanion(
                id: id,
                catId: catId,
                catName: catName,
                note: note,
                photoUri: photoUri,
                catMood: catMood,
                userMood: userMood,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String catId,
                required String catName,
                required String note,
                Value<String?> photoUri = const Value.absent(),
                Value<String?> catMood = const Value.absent(),
                Value<String?> userMood = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MemoriesTableCompanion.insert(
                id: id,
                catId: catId,
                catName: catName,
                note: note,
                photoUri: photoUri,
                catMood: catMood,
                userMood: userMood,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MemoriesTableTable, MemoryEntry>(table),
                  BaseReferences<
                    _$MeowoirsDatabase,
                    $MemoriesTableTable,
                    MemoryEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemoriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$MeowoirsDatabase,
      $MemoriesTableTable,
      MemoryEntry,
      $$MemoriesTableTableFilterComposer,
      $$MemoriesTableTableOrderingComposer,
      $$MemoriesTableTableAnnotationComposer,
      $$MemoriesTableTableCreateCompanionBuilder,
      $$MemoriesTableTableUpdateCompanionBuilder,
      (
        MemoryEntry,
        BaseReferences<_$MeowoirsDatabase, $MemoriesTableTable, MemoryEntry>,
      ),
      MemoryEntry,
      PrefetchHooks Function()
    >;
typedef $$CollagesTableTableCreateCompanionBuilder =
    CollagesTableCompanion Function({
      required String id,
      required String templateId,
      required String sourcePhotoUrisJson,
      Value<bool> includeTextOverlay,
      Value<String> presetQuote,
      Value<String> customCaption,
      Value<String?> catId,
      Value<String?> catName,
      Value<String?> memoryDateIso,
      Value<bool> includeAppBranding,
      Value<String?> exportedFilePath,
      Value<String?> editorStateJson,
      Value<String> title,
      Value<String?> thumbnailFilePath,
      Value<String?> watermarkCorner,
      Value<String?> exportMetadataJson,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$CollagesTableTableUpdateCompanionBuilder =
    CollagesTableCompanion Function({
      Value<String> id,
      Value<String> templateId,
      Value<String> sourcePhotoUrisJson,
      Value<bool> includeTextOverlay,
      Value<String> presetQuote,
      Value<String> customCaption,
      Value<String?> catId,
      Value<String?> catName,
      Value<String?> memoryDateIso,
      Value<bool> includeAppBranding,
      Value<String?> exportedFilePath,
      Value<String?> editorStateJson,
      Value<String> title,
      Value<String?> thumbnailFilePath,
      Value<String?> watermarkCorner,
      Value<String?> exportMetadataJson,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$CollagesTableTableFilterComposer
    extends Composer<_$MeowoirsDatabase, $CollagesTableTable> {
  $$CollagesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcePhotoUrisJson => $composableBuilder(
    column: $table.sourcePhotoUrisJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includeTextOverlay => $composableBuilder(
    column: $table.includeTextOverlay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presetQuote => $composableBuilder(
    column: $table.presetQuote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customCaption => $composableBuilder(
    column: $table.customCaption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catId => $composableBuilder(
    column: $table.catId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catName => $composableBuilder(
    column: $table.catName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memoryDateIso => $composableBuilder(
    column: $table.memoryDateIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includeAppBranding => $composableBuilder(
    column: $table.includeAppBranding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exportedFilePath => $composableBuilder(
    column: $table.exportedFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editorStateJson => $composableBuilder(
    column: $table.editorStateJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailFilePath => $composableBuilder(
    column: $table.thumbnailFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get watermarkCorner => $composableBuilder(
    column: $table.watermarkCorner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exportMetadataJson => $composableBuilder(
    column: $table.exportMetadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CollagesTableTableOrderingComposer
    extends Composer<_$MeowoirsDatabase, $CollagesTableTable> {
  $$CollagesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePhotoUrisJson => $composableBuilder(
    column: $table.sourcePhotoUrisJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includeTextOverlay => $composableBuilder(
    column: $table.includeTextOverlay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presetQuote => $composableBuilder(
    column: $table.presetQuote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customCaption => $composableBuilder(
    column: $table.customCaption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catId => $composableBuilder(
    column: $table.catId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catName => $composableBuilder(
    column: $table.catName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memoryDateIso => $composableBuilder(
    column: $table.memoryDateIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includeAppBranding => $composableBuilder(
    column: $table.includeAppBranding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exportedFilePath => $composableBuilder(
    column: $table.exportedFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editorStateJson => $composableBuilder(
    column: $table.editorStateJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailFilePath => $composableBuilder(
    column: $table.thumbnailFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get watermarkCorner => $composableBuilder(
    column: $table.watermarkCorner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exportMetadataJson => $composableBuilder(
    column: $table.exportMetadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollagesTableTableAnnotationComposer
    extends Composer<_$MeowoirsDatabase, $CollagesTableTable> {
  $$CollagesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourcePhotoUrisJson => $composableBuilder(
    column: $table.sourcePhotoUrisJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get includeTextOverlay => $composableBuilder(
    column: $table.includeTextOverlay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get presetQuote => $composableBuilder(
    column: $table.presetQuote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customCaption => $composableBuilder(
    column: $table.customCaption,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catId =>
      $composableBuilder(column: $table.catId, builder: (column) => column);

  GeneratedColumn<String> get catName =>
      $composableBuilder(column: $table.catName, builder: (column) => column);

  GeneratedColumn<String> get memoryDateIso => $composableBuilder(
    column: $table.memoryDateIso,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get includeAppBranding => $composableBuilder(
    column: $table.includeAppBranding,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exportedFilePath => $composableBuilder(
    column: $table.exportedFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get editorStateJson => $composableBuilder(
    column: $table.editorStateJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get thumbnailFilePath => $composableBuilder(
    column: $table.thumbnailFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get watermarkCorner => $composableBuilder(
    column: $table.watermarkCorner,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exportMetadataJson => $composableBuilder(
    column: $table.exportMetadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CollagesTableTableTableManager
    extends
        RootTableManager<
          _$MeowoirsDatabase,
          $CollagesTableTable,
          CollageEntry,
          $$CollagesTableTableFilterComposer,
          $$CollagesTableTableOrderingComposer,
          $$CollagesTableTableAnnotationComposer,
          $$CollagesTableTableCreateCompanionBuilder,
          $$CollagesTableTableUpdateCompanionBuilder,
          (
            CollageEntry,
            BaseReferences<
              _$MeowoirsDatabase,
              $CollagesTableTable,
              CollageEntry
            >,
          ),
          CollageEntry,
          PrefetchHooks Function()
        > {
  $$CollagesTableTableTableManager(
    _$MeowoirsDatabase db,
    $CollagesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollagesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollagesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollagesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> sourcePhotoUrisJson = const Value.absent(),
                Value<bool> includeTextOverlay = const Value.absent(),
                Value<String> presetQuote = const Value.absent(),
                Value<String> customCaption = const Value.absent(),
                Value<String?> catId = const Value.absent(),
                Value<String?> catName = const Value.absent(),
                Value<String?> memoryDateIso = const Value.absent(),
                Value<bool> includeAppBranding = const Value.absent(),
                Value<String?> exportedFilePath = const Value.absent(),
                Value<String?> editorStateJson = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> thumbnailFilePath = const Value.absent(),
                Value<String?> watermarkCorner = const Value.absent(),
                Value<String?> exportMetadataJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CollagesTableCompanion(
                id: id,
                templateId: templateId,
                sourcePhotoUrisJson: sourcePhotoUrisJson,
                includeTextOverlay: includeTextOverlay,
                presetQuote: presetQuote,
                customCaption: customCaption,
                catId: catId,
                catName: catName,
                memoryDateIso: memoryDateIso,
                includeAppBranding: includeAppBranding,
                exportedFilePath: exportedFilePath,
                editorStateJson: editorStateJson,
                title: title,
                thumbnailFilePath: thumbnailFilePath,
                watermarkCorner: watermarkCorner,
                exportMetadataJson: exportMetadataJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String templateId,
                required String sourcePhotoUrisJson,
                Value<bool> includeTextOverlay = const Value.absent(),
                Value<String> presetQuote = const Value.absent(),
                Value<String> customCaption = const Value.absent(),
                Value<String?> catId = const Value.absent(),
                Value<String?> catName = const Value.absent(),
                Value<String?> memoryDateIso = const Value.absent(),
                Value<bool> includeAppBranding = const Value.absent(),
                Value<String?> exportedFilePath = const Value.absent(),
                Value<String?> editorStateJson = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> thumbnailFilePath = const Value.absent(),
                Value<String?> watermarkCorner = const Value.absent(),
                Value<String?> exportMetadataJson = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CollagesTableCompanion.insert(
                id: id,
                templateId: templateId,
                sourcePhotoUrisJson: sourcePhotoUrisJson,
                includeTextOverlay: includeTextOverlay,
                presetQuote: presetQuote,
                customCaption: customCaption,
                catId: catId,
                catName: catName,
                memoryDateIso: memoryDateIso,
                includeAppBranding: includeAppBranding,
                exportedFilePath: exportedFilePath,
                editorStateJson: editorStateJson,
                title: title,
                thumbnailFilePath: thumbnailFilePath,
                watermarkCorner: watermarkCorner,
                exportMetadataJson: exportMetadataJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CollagesTableTable, CollageEntry>(table),
                  BaseReferences<
                    _$MeowoirsDatabase,
                    $CollagesTableTable,
                    CollageEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CollagesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$MeowoirsDatabase,
      $CollagesTableTable,
      CollageEntry,
      $$CollagesTableTableFilterComposer,
      $$CollagesTableTableOrderingComposer,
      $$CollagesTableTableAnnotationComposer,
      $$CollagesTableTableCreateCompanionBuilder,
      $$CollagesTableTableUpdateCompanionBuilder,
      (
        CollageEntry,
        BaseReferences<_$MeowoirsDatabase, $CollagesTableTable, CollageEntry>,
      ),
      CollageEntry,
      PrefetchHooks Function()
    >;

class $MeowoirsDatabaseManager {
  final _$MeowoirsDatabase _db;
  $MeowoirsDatabaseManager(this._db);
  $$CatsTableTableTableManager get catsTable =>
      $$CatsTableTableTableManager(_db, _db.catsTable);
  $$MemoriesTableTableTableManager get memoriesTable =>
      $$MemoriesTableTableTableManager(_db, _db.memoriesTable);
  $$CollagesTableTableTableManager get collagesTable =>
      $$CollagesTableTableTableManager(_db, _db.collagesTable);
}
