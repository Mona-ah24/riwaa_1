import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('SettingsRow')
class SettingsRows extends Table {
  IntColumn get id => integer()();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  BoolColumn get prayerReminders =>
      boolean().withDefault(const Constant(false))();

  /// إصدار ملف محتوى السيرة المحمّل، لتحديثه عند تغيّر الملف.
  TextColumn get seerahVersion => text().withDefault(const Constant(''))();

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

/// ختمة: قراءة أو استماع، بمدة اختيارية.
@DataClassName('KhatmahRow')
class Khatmahs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  IntColumn get startSurah => integer().withDefault(const Constant(1))();
  IntColumn get startAyah => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get days => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  IntColumn get pausedDays => integer().withDefault(const Constant(0))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get pausedAt => dateTime().nullable()();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get reminderMinute => integer().withDefault(const Constant(300))();
}

/// سجل تقدم الختمة. كل سطر موضع بلغته، والأبعد هو التقدم الحالي.
@DataClassName('KhatmahProgressRow')
@TableIndex(name: 'khatmah_progress_by_khatmah', columns: {#khatmahId})
class KhatmahProgress extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get khatmahId => integer()();
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  IntColumn get offset => integer()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get updatedAt => dateTime()();
}

/// جدول الختمة: يوم ← مقدار من/إلى بإزاحة الآيات.
@DataClassName('KhatmahScheduleRow')
@TableIndex(name: 'khatmah_schedule_by_khatmah', columns: {#khatmahId})
class KhatmahSchedule extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get khatmahId => integer()();
  IntColumn get day => integer()();
  IntColumn get fromOffset => integer()();
  IntColumn get toOffset => integer()();
}

@DataClassName('SeerahCategoryRow')
class SeerahCategories extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get summary => text().nullable()();
  TextColumn get era => text().nullable()();
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SeerahEventRow')
class SeerahEvents extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get lessons => text().nullable()();
  TextColumn get place => text().nullable()();
  TextColumn get dateLabel => text().nullable()();
  BoolColumn get draft => boolean().withDefault(const Constant(false))();
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SeerahSourceRow')
class SeerahSources extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get author => text().nullable()();
  TextColumn get kind => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// ربط الحدث بأكثر من مرجع، مع تفاصيل المرجع.
@DataClassName('SeerahEventSourceRow')
@TableIndex(name: 'seerah_event_sources_by_event', columns: {#eventId})
class SeerahEventSources extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventId => text()();
  TextColumn get sourceId => text()();
  TextColumn get detail => text().nullable()();
}

@DataClassName('ReferenceCategoryRow')
class ReferenceCategories extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ReferenceBookRow')
class ReferenceBooks extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text()();
  TextColumn get title => text()();
  TextColumn get author => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get url => text().nullable()();
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    SettingsRows,
    ActivityLogs,
    Khatmahs,
    KhatmahProgress,
    KhatmahSchedule,
    SeerahCategories,
    SeerahEvents,
    SeerahSources,
    SeerahEventSources,
    ReferenceCategories,
    ReferenceBooks,
  ],
)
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
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(
        settingsRows,
      ).insert(SettingsRowsCompanion.insert(id: const Value(1)));
    },
    onUpgrade: (m, from, to) async {
      // خطوات متتابعة: كل إصدار يضيف ما بعده، ولا يُحذف جدول فيه بيانات.
      if (from < 2) {
        await m.createTable(activityLogs);
        await m.createIndex(activityTypeDay);
      }
      if (from < 3) {
        await m.addColumn(settingsRows, settingsRows.seerahVersion);
        await m.createTable(khatmahs);
        await m.createTable(khatmahProgress);
        await m.createIndex(khatmahProgressByKhatmah);
        await m.createTable(khatmahSchedule);
        await m.createIndex(khatmahScheduleByKhatmah);
        await m.createTable(seerahCategories);
        await m.createTable(seerahEvents);
        await m.createTable(seerahSources);
        await m.createTable(seerahEventSources);
        await m.createIndex(seerahEventSourcesByEvent);
        await m.createTable(referenceCategories);
        await m.createTable(referenceBooks);
      }
    },
  );
}
