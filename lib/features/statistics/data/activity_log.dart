import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../domain/summary.dart';

/// لا يُسجّل إلا النوع ومعرّف العنصر والقيمة واليوم.
class ActivityLog {
  ActivityLog(this.db, {this.clock = DateTime.now});
  final AppDatabase db;
  final DateTime Function() clock;

  /// مرة واحدة لكل عنصر في اليوم.
  Future<void> once(String type, String item) =>
      _write(type, item, 'DO NOTHING');

  /// سطر واحد لكل عنصر في اليوم، وقيمته تتراكم.
  Future<void> add(String type, String item) =>
      _write(type, item, 'DO UPDATE SET value = value + 1');

  Future<void> _write(String type, String item, String onConflict) async {
    try {
      await db.customInsert(
        'INSERT INTO activity_logs (type, item_id, value, day) '
        'VALUES (?, ?, 1, ?) ON CONFLICT (type, item_id, day) $onConflict',
        variables: [
          Variable.withString(type),
          Variable.withString(item),
          Variable.withString(dayKey(clock())),
        ],
        updates: {db.activityLogs},
      );
    } catch (e) {
      debugPrint('Riwaa activity not saved: ${e.runtimeType}');
    }
  }

  Stream<List<Entry>> watch() => db
      .select(db.activityLogs)
      .watch()
      .map(
        (rows) => [
          for (final r in rows) (type: r.type, value: r.value, day: r.day),
        ],
      );
}
