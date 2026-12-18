import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class StudentsTable extends Table {
  TextColumn get localId => text()();
  IntColumn get serverId => integer().withDefault(const Constant(0))();
  TextColumn get studentNumber => text()();
  TextColumn get fullName => text()();
  TextColumn get email => text()();
  TextColumn get department => text()();
  IntColumn get level => integer().withDefault(const Constant(4))();
  RealColumn get gpa => real().withDefault(const Constant(0.0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {localId};
}

@DriftDatabase(tables: [StudentsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'ums_students_drift.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
