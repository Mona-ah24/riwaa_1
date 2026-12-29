import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('SettingsRow')
class SettingsRows extends Table {
  IntColumn get id => integer()();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  BoolColumn get prayerReminders =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ActivityRow')
@TableIndex(name: 'activity_type_day', columns: {#type, #day})
class ActivityLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()();
  TextColumn get itemId => text()();
  IntColumn get value => integer()();
  TextColumn get day => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {type, itemId, day},
  ];
}

@DriftDatabase(tables: [SettingsRows, ActivityLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'riwaa',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.base.resolve('sqlite3.wasm'),
                driftWorker: Uri.base.resolve('drift_worker.js'),
              ),
            ),
      );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(
        settingsRows,
      ).insert(SettingsRowsCompanion.insert(id: const Value(1)));
    },
    onUpgrade: (m, from, to) async {
      // أضف خطوة لكل إصدار جديد. لا تحذف جداول فيها بيانات المستخدم.
      if (from != 1 || to != 2) {
        throw UnsupportedError('لا توجد ترحيلة من $from إلى $to');
      }
      await m.createTable(activityLogs);
      await m.createIndex(activityTypeDay);
    },
  );
}
