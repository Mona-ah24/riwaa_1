import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/quran_pages.dart';
import '../domain/khatmah.dart';
import '../domain/khatmah_plan.dart';
import '../domain/khatmah_repository.dart';
import 'khatmah_reminder.dart';

/// حالة ختمة واحدة كما تعرضها الشاشة.
class KhatmahView {
  const KhatmahView({
    required this.khatmah,
    required this.current,
    required this.schedule,
    required this.elapsed,
    required this.today,
    required this.expected,
    required this.log,
    required this.start,
  });

  final Khatmah khatmah;
  final int current;
  final List<KhatmahDay> schedule;
  final int elapsed;
  final KhatmahDay? today;
  final int expected;
  final List<KhatmahProgressEntry> log;

  /// موضع البداية الفعلي للختمة، حتى لو كانت بلا جدول.
  final int start;
  double get ratio => KhatmahPlan.ratio(current: current, start: start);
  int get remaining => math.max(KhatmahPlan.totalAyahs - current, 0);
  int get lag => KhatmahPlan.lag(expected: expected, current: current);
  int get remainingDays => schedule.isEmpty
      ? 0
      : math.max(schedule.length - elapsed, 0);
  bool get late => lag > 0;
  bool get finished => current >= KhatmahPlan.totalAyahs;

  /// أيام سُجّل فيها تقدم فعلي، لشريط آخر سبعة أيام.
  Set<String> get progressDays => {
    for (final entry in log)
      if (entry.source != 'start')
        '${entry.updatedAt.year}-${entry.updatedAt.month}-${entry.updatedAt.day}',
  };

  bool didProgressOn(DateTime day) =>
      progressDays.contains('${day.year}-${day.month}-${day.day}');
}

class KhatmahController extends ChangeNotifier {
  KhatmahController({
    required this.repository,
    required this.positions,
    KhatmahReminder? reminders,
    DateTime Function()? clock,
  }) : _reminders = reminders ?? const SilentKhatmahReminder(),
       _clock = clock ?? DateTime.now;

  final KhatmahRepository repository;
  final QuranPositions positions;
  final KhatmahReminder _reminders;
  final DateTime Function() _clock;

  List<Khatmah> _all = const [];
  final _views = <int, KhatmahView>{};

  /// صفحات المصحف إن توفرت، فتُعرض المقادير بالصفحات كما في التصميم.
  QuranPages pages = const QuranPages([]);
  bool get usesPages => pages.known;
  int pageOf(int offset) => pages.pageOf(offset);
  int pagesBetween(int from, int to) => pages.pagesBetween(from, to);

  List<Khatmah> get all => _all;
  List<Khatmah> get active => _all
      .where((k) => k.status != KhatmahStatus.completed)
      .toList(growable: false);
  List<Khatmah> get completed => _all
      .where((k) => k.status == KhatmahStatus.completed)
      .toList(growable: false);

  KhatmahView? viewOf(int id) => _views[id];

  String Function(int surah) surahName = (surah) => 'السورة $surah';

  String labelOf(int offset) => positions.label(offset, surahName);

  Future<void> load() async {
    _all = await repository.all();
    _views.clear();
    for (final khatmah in _all) {
      final schedule = await repository.schedule(khatmah.id);
      final startOffset = positions.offsetOf(
        khatmah.startSurah,
        khatmah.startAyah,
      );
      final current = await repository.currentOffset(
        khatmah.id,
        startOffset: startOffset,
      );
      final log = await repository.log(khatmah.id);
      final elapsed = KhatmahPlan.elapsedDays(
        createdAt: khatmah.createdAt,
        now: _clock(),
        pausedDays: khatmah.pausedDays,
        pausedAt: khatmah.pausedAt,
        days: khatmah.days,
      );
      _views[khatmah.id] = KhatmahView(
        khatmah: khatmah,
        current: current,
        schedule: schedule,
        elapsed: elapsed,
        today: KhatmahPlan.dayFor(schedule, elapsed),
        expected: schedule.isEmpty
            ? current
            : KhatmahPlan.expectedOffset(schedule, elapsed),
        log: log,
        start: startOffset,
      );
    }
    notifyListeners();
    await _syncReminder();
  }

  Future<Khatmah> create({
    required KhatmahType type,
    String? name,
    int? days,
    int? dailyAyahs,
    int startSurah = 1,
    int startAyah = 1,
    bool reminderEnabled = true,
    int reminderMinute = 300,
  }) async {
    final count = _all.where((k) => k.type == type).length + 1;
    final startOffset = positions.offsetOf(startSurah, startAyah);
    // «ورد يومي» يحدد المدة بنفسه، بلا حاجة لعدد أيام.
    final resolvedDays = dailyAyahs != null && dailyAyahs > 0
        ? KhatmahPlan.daysForDaily(
            startOffset: startOffset,
            daily: dailyAyahs,
          )
        : days;
    final khatmah = await repository.create(
      name: (name ?? '').trim().isEmpty ? 'ختمة ${type.label} $count' : name!.trim(),
      type: type,
      startSurah: startSurah,
      startAyah: startAyah,
      startOffset: startOffset,
      createdAt: _clock(),
      days: resolvedDays,
      reminderEnabled: reminderEnabled,
      reminderMinute: reminderMinute,
    );
    if (dailyAyahs != null && dailyAyahs > 0) {
      await repository.saveSchedule(
        khatmah.id,
        KhatmahPlan.byDaily(startOffset: startOffset, daily: dailyAyahs),
      );
    } else if (resolvedDays != null) {
      await repository.saveSchedule(
        khatmah.id,
        KhatmahPlan.distribute(
          startOffset: startOffset,
          days: resolvedDays,
        ),
      );
    }
    await load();
    return khatmah;
  }

  /// تقدم تلقائي من القراءة داخل التطبيق (ختمات القراءة فقط).
  Future<void> recordReading(int offset) =>
      _recordAuto(offset, KhatmahType.reading, 'reading');

  /// تقدم تلقائي من إتمام سورة في المشغل (ختمات الاستماع فقط).
  Future<void> recordListening(int surah) async {
    final end = surah >= 114
        ? KhatmahPlan.totalAyahs
        : positions.offsetOf(surah + 1, 1);
    await _recordAuto(end, KhatmahType.listening, 'listening');
  }

  Future<void> _recordAuto(int offset, KhatmahType type, String source) async {
    final changed = <int>[];
    for (final khatmah in _all) {
      if (khatmah.type != type || khatmah.status != KhatmahStatus.active) {
        continue;
      }
      final current = _views[khatmah.id]?.current ?? 0;
      if (offset <= current) continue;
      final (surah, ayah) = positions.of(offset);
      await repository.record(
        khatmah.id,
        offset: offset,
        surah: surah,
        ayah: ayah,
        source: source,
      );
      changed.add(khatmah.id);
    }
    for (final id in changed) {
      await _finishIfDone(id);
    }
    if (changed.isNotEmpty) await load();
  }

  /// تقدم يدوي: ما أنجزته خارج التطبيق.
  Future<void> recordManual(int khatmahId, {required int surah, required int ayah}) async {
    await repository.record(
      khatmahId,
      offset: positions.offsetOf(surah, ayah),
      surah: surah,
      ayah: ayah,
      source: 'manual',
    );
    await load();
  }

  /// إتمام ورد اليوم: يُسجَّل نهاية المقدار اليومي في الجدول.
  Future<void> completeToday(int khatmahId) async {
    final view = _views[khatmahId];
    if (view == null) return;
    final target = view.today?.to ?? view.current;
    final (surah, ayah) = positions.of(math.max(target - 1, 0));
    await repository.record(
      khatmahId,
      offset: target,
      surah: surah,
      ayah: ayah,
      source: 'portion',
    );
    await _finishIfDone(khatmahId);
    await load();
  }

  Future<void> _finishIfDone(int khatmahId) async {
    final view = _views[khatmahId];
    if (view == null) return;
    final current = await repository.currentOffset(
      khatmahId,
      startOffset: view.start,
    );
    if (current < KhatmahPlan.totalAyahs) return;
    await repository.setStatus(
      khatmahId,
      KhatmahStatus.completed,
      completedAt: _clock(),
    );
  }

  Future<void> pause(int khatmahId) async {
    await repository.setStatus(
      khatmahId,
      KhatmahStatus.paused,
      pausedAt: _clock(),
    );
    await load();
  }

  Future<void> resume(int khatmahId) async {
    final view = _views[khatmahId];
    if (view == null) return;
    final pausedAt = view.khatmah.pausedAt;
    final extra = pausedAt == null
        ? 0
        : math.max(_clock().difference(pausedAt).inDays, 1);
    await repository.setStatus(
      khatmahId,
      KhatmahStatus.active,
      pausedDays: view.khatmah.pausedDays + extra,
    );
    await load();
  }

  /// إعادة توزيع المتبقي، بموافقة المستخدم فقط.
  Future<void> applyRedistribution(int khatmahId) async {
    final view = _views[khatmahId];
    if (view == null || view.schedule.isEmpty) return;
    await repository.saveSchedule(
      khatmahId,
      KhatmahPlan.redistribute(
        schedule: view.schedule,
        elapsed: view.elapsed,
        current: view.current,
      ),
    );
    await load();
  }

  Future<void> rename(int khatmahId, String name) async {
    if (name.trim().isEmpty) return;
    await repository.rename(khatmahId, name.trim());
    await load();
  }

  Future<void> setReminder(
    int khatmahId, {
    required bool enabled,
    required int minute,
  }) async {
    await repository.setReminder(khatmahId, enabled: enabled, minute: minute);
    await load();
  }

  /// إعادة الختمة: نسخة جديدة بنفس التفاصيل وتقدم صفر، والسابقة تبقى.
  Future<void> restart(int khatmahId) async {
    final old = _all.firstWhere((k) => k.id == khatmahId);
    await create(
      type: old.type,
      name: old.name,
      days: old.days,
      startSurah: old.startSurah,
      startAyah: old.startAyah,
      reminderEnabled: old.reminderEnabled,
      reminderMinute: old.reminderMinute,
    );
  }

  /// إنهاء الختمة يدويًا الآن.
  Future<void> finish(int khatmahId) async {
    await repository.setStatus(
      khatmahId,
      KhatmahStatus.completed,
      completedAt: _clock(),
    );
    await load();
  }

  /// إعادة ضبط التقدم مع بقاء الختمة وجدولها.
  Future<void> reset(int khatmahId) async {
    final view = _views[khatmahId];
    if (view == null) return;
    final khatmah = view.khatmah;
    final offset = positions.offsetOf(khatmah.startSurah, khatmah.startAyah);
    await repository.resetProgress(
      khatmahId,
      surah: khatmah.startSurah,
      ayah: khatmah.startAyah,
      offset: offset,
    );
    await repository.setStatus(khatmahId, KhatmahStatus.active);
    await load();
  }

  Future<void> delete(int khatmahId) async {
    await repository.delete(khatmahId);
    await load();
  }

  /// تذكير واحد يجمع الختمات النشطة التي فعّلت التذكير.
  Future<void> _syncReminder() async {
    final withReminder = _all
        .where(
          (k) =>
              k.status == KhatmahStatus.active &&
              k.reminderEnabled &&
              k.completedAt == null,
        )
        .toList();
    if (withReminder.isEmpty) {
      await _reminders.sync(minute: null, body: '');
      return;
    }
    final minute = withReminder
        .map((k) => k.reminderMinute)
        .reduce((a, b) => a < b ? a : b);
    final names = withReminder.map((k) => k.name).join('، ');
    await _reminders.sync(minute: minute, body: 'موعد وردك اليومي: $names');
  }
}
