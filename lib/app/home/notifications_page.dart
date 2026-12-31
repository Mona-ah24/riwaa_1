import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/riwaa_theme.dart';
import '../../core/widgets/riwaa_widgets.dart';
import '../../features/prayer_times/presentation/prayer_controller.dart';
import '../../features/reminders/presentation/azkar_reminder_controller.dart';

/// حالة التذكيرات المجدولة في التطبيق، مع مدخل لتعديلها من الإعدادات.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({
    super.key,
    required this.prayers,
    required this.azkarReminders,
  });

  final PrayerController prayers;
  final AzkarReminderController azkarReminders;

  static String _clock(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final period = hour < 12 ? 'ص' : 'م';
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    return '${arabicNumber(h12)}:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الإشعارات')),
    body: ListenableBuilder(
      listenable: Listenable.merge([prayers, azkarReminders]),
      builder: (context, _) {
        final prayerOn = prayers.enabled;
        return ListView(
          padding: const EdgeInsets.fromLTRB(17, 10, 17, 24),
          children: [
            const SectionTitle('التذكيرات المجدولة'),
            Panel(
              child: Column(
                children: [
                  _ReminderRow(
                    icon: Icons.mosque_outlined,
                    title: 'أذان الصلاة',
                    subtitle: prayerOn
                        ? 'تنبيه عند دخول وقت كل صلاة'
                        : 'متوقف من إعدادات المواقيت',
                    on: prayerOn,
                  ),
                  Divider(color: context.line, height: 18),
                  _ReminderRow(
                    icon: Icons.light_mode_outlined,
                    title: 'أذكار الصباح',
                    subtitle: azkarReminders.enabled(AzkarReminder.morning)
                        ? 'يوميًا ${_clock(azkarReminders.minutes(AzkarReminder.morning))}'
                        : 'غير مفعّل',
                    on: azkarReminders.enabled(AzkarReminder.morning),
                  ),
                  Divider(color: context.line, height: 18),
                  _ReminderRow(
                    icon: Icons.dark_mode_outlined,
                    title: 'أذكار المساء',
                    subtitle: azkarReminders.enabled(AzkarReminder.evening)
                        ? 'يوميًا ${_clock(azkarReminders.minutes(AzkarReminder.evening))}'
                        : 'غير مفعّل',
                    on: azkarReminders.enabled(AzkarReminder.evening),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            RowPanel(
              icon: Icons.tune,
              title: 'إعدادات التذكيرات',
              subtitle: 'تعديل الأوقات وتذكير الختمة',
              trailing: const Icon(Icons.chevron_left, size: 16),
              onTap: () => context.push('/settings'),
            ),
            if (!azkarReminders.supported)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Muted(
                  'الإشعارات غير مدعومة على هذا الجهاز.',
                  align: TextAlign.center,
                ),
              )
            else if (azkarReminders.note != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Muted(azkarReminders.note!, align: TextAlign.center),
              ),
            const SizedBox(height: 10),
            const Muted(
              'هذه الصفحة تعرض حالة التذكيرات فقط، والتعديل من الإعدادات.',
              align: TextAlign.center,
            ),
          ],
        );
      },
    ),
  );
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.on,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool on;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconChip(icon, bronze: on),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Muted(subtitle),
          ],
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: on
              ? RiwaaColors.green.withValues(alpha: .12)
              : context.tint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          on ? 'مفعّل' : 'متوقف',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: on ? context.brand : context.muted,
          ),
        ),
      ),
    ],
  );
}
