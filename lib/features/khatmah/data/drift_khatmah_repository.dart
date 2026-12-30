import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/khatmah.dart';
import '../domain/khatmah_repository.dart';

class DriftKhatmahRepository implements KhatmahRepository {
  DriftKhatmahRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<List<Khatmah>> all() async {
    final rows = await (_db.select(
      _db.khatmahs,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
    return rows.map(_map).toList();
  }

  Khatmah _map(KhatmahRow row) => Khatmah(
    id: row.id,
    name: row.name,
    type: KhatmahType.byName(row.type),
    startSurah: row.startSurah,
    startAyah: row.startAyah,
    createdAt: row.createdAt,
    days: row.days,
    status: KhatmahStatus.byName(row.status),
    pausedDays: row.pausedDays,
    completedAt: row.completedAt,
    pausedAt: row.pausedAt,
    reminderEnabled: row.reminderEnabled,
    reminderMinute: row.reminderMinute,
  );

  @override
  Future<Khatmah> create({
    required String name,
    required KhatmahType type,
    required int startSurah,
    required int startAyah,
    required int startOffset,
    DateTime? createdAt,
    int? days,
    bool reminderEnabled = false,
    int reminderMinute = 300,
  }) async {
    final id = await _db
        .into(_db.khatmahs)
        .insert(
          KhatmahsCompanion.insert(
            name: name,
            type: type.name,
            startSurah: Value(startSurah),
            startAyah: Value(startAyah),
            createdAt: createdAt ?? _clock(),
            days: Value(days),
            reminderEnabled: Value(reminderEnabled),
            reminderMinute: Value(reminderMinute),
          ),
        );
    // أول سطر في السجل: موضع البداية نفسه.
    await record(
      id,
      offset: startOffset,
      surah: startSurah,
      ayah: startAyah,
      source: 'start',
    );
    return (await all()).firstWhere((k) => k.id == id);
  }

  @override
  Future<List<KhatmahDay>> schedule(int khatmahId) async {
    final rows =
        await (_db.select(_db.khatmahSchedule)
              ..where((t) => t.khatmahId.equals(khatmahId))
              ..orderBy([(t) => OrderingTerm.asc(t.day)]))
            .get();
    return [
      for (final row in rows)
        KhatmahDay(day: row.day, from: row.fromOffset, to: row.toOffset),
    ];
  }

  @override
  Future<void> saveSchedule(int khatmahId, List<KhatmahDay> days) async {
    await (_db.delete(
      _db.khatmahSchedule,
    )..where((t) => t.khatmahId.equals(khatmahId))).go();
    await _db.batch(
      (batch) => batch.insertAll(_db.khatmahSchedule, [
        for (final day in days)
          KhatmahScheduleCompanion.insert(
            khatmahId: khatmahId,
            day: day.day,
            fromOffset: day.from,
            toOffset: day.to,
          ),
      ]),
    );
  }

  @override
  Future<int> currentOffset(int khatmahId, {required int startOffset}) async {
    final rows =
        await (_db.select(_db.khatmahProgress)
              ..where((t) => t.khatmahId.equals(khatmahId)))
            .get();
    if (rows.isEmpty) return startOffset;
    return rows.map((r) => r.offset).reduce((a, b) => a > b ? a : b);
  }

  @override
  Future<List<KhatmahProgressEntry>> log(int khatmahId) async {
    final rows =
        await (_db.select(_db.khatmahProgress)
              ..where((t) => t.khatmahId.equals(khatmahId))
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
            .get();
    return [
      for (final row in rows)
        KhatmahProgressEntry(
          surah: row.surah,
          ayah: row.ayah,
          offset: row.offset,
          source: row.source,
          updatedAt: row.updatedAt,
        ),
    ];
  }

  /// قاعدة عدم التكرار: لا يُسجَّل إلا موضع أبعد من آخر موضع.
  /// فالتحديث التلقائي واليدوي لنفس الآية يُحسب مرة واحدة، لأن
  /// التقدم يُقاس بأبعد موضع بلغته الختمة لا بجمع الأسطر.
  @override
  Future<void> record(
    int khatmahId, {
    required int offset,
    required int surah,
    required int ayah,
    required String source,
  }) async {
    final current = await currentOffset(khatmahId, startOffset: -1);
    if (offset <= current) return;
    await _db
        .into(_db.khatmahProgress)
        .insert(
          KhatmahProgressCompanion.insert(
            khatmahId: khatmahId,
            surah: surah,
            ayah: ayah,
            offset: offset,
            source: Value(source),
            updatedAt: _clock(),
          ),
        );
  }

  @override
  Future<void> setStatus(
    int khatmahId,
    KhatmahStatus status, {
    DateTime? pausedAt,
    int? pausedDays,
    DateTime? completedAt,
  }) async {
    await (_db.update(
      _db.khatmahs,
    )..where((t) => t.id.equals(khatmahId))).write(
      KhatmahsCompanion(
        status: Value(status.name),
        pausedAt: Value(pausedAt),
        pausedDays: pausedDays == null ? const Value.absent() : Value(pausedDays),
        completedAt: Value(completedAt),
      ),
    );
  }

  @override
  Future<void> rename(int khatmahId, String name) async {
    await (_db.update(
      _db.khatmahs,
    )..where((t) => t.id.equals(khatmahId))).write(
      KhatmahsCompanion(name: Value(name)),
    );
  }

  @override
  Future<void> setReminder(
    int khatmahId, {
    required bool enabled,
    required int minute,
  }) async {
    await (_db.update(
      _db.khatmahs,
    )..where((t) => t.id.equals(khatmahId))).write(
      KhatmahsCompanion(
        reminderEnabled: Value(enabled),
        reminderMinute: Value(minute),
      ),
    );
  }

  @override
  Future<void> resetProgress(
    int khatmahId, {
    required int surah,
    required int ayah,
    required int offset,
  }) async {
    await (_db.delete(
      _db.khatmahProgress,
    )..where((t) => t.khatmahId.equals(khatmahId))).go();
    await record(
      khatmahId,
      offset: offset,
      surah: surah,
      ayah: ayah,
      source: 'start',
    );
  }

  @override
  Future<void> delete(int khatmahId) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.khatmahProgress,
      )..where((t) => t.khatmahId.equals(khatmahId))).go();
      await (_db.delete(
        _db.khatmahSchedule,
      )..where((t) => t.khatmahId.equals(khatmahId))).go();
      await (_db.delete(_db.khatmahs)..where((t) => t.id.equals(khatmahId))).go();
    });
  }
}
