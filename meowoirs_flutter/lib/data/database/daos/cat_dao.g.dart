// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cat_dao.dart';

// ignore_for_file: type=lint
mixin _$CatDaoMixin on DatabaseAccessor<MeowoirsDatabase> {
  $CatsTableTable get catsTable => attachedDatabase.catsTable;
  CatDaoManager get managers => CatDaoManager(this);
}

class CatDaoManager {
  final _$CatDaoMixin _db;
  CatDaoManager(this._db);
  $$CatsTableTableTableManager get catsTable =>
      $$CatsTableTableTableManager(_db.attachedDatabase, _db.catsTable);
}
