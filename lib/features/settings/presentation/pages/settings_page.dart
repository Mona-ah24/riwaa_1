import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/riwaa_widgets.dart';
import '../../../prayer_times/presentation/location_form.dart';
import '../../../prayer_times/presentation/prayer_controller.dart';
import '../../../quran/presentation/reading_preferences.dart';
import '../../../reminders/presentation/azkar_reminder_controller.dart';
import '../../../reminders/presentation/azkar_reminder_settings.dart';

import '../../domain/entities/app_settings.dart';
import '../cubit/settings_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.prayers,
    required this.reading,
    required this.azkarReminders,
  });
  final AzkarReminderController azkarReminders;
  final PrayerController prayers;
  final ReadingPreferences reading;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('مظهر التطبيق'),
          const SizedBox(height: 8),
          SegmentedButton<AppThemePreference>(
            segments: const [
              ButtonSegment(
                value: AppThemePreference.light,
                label: Text('فاتح'),
              ),
              ButtonSegment(
                value: AppThemePreference.dark,
                label: Text('داكن'),
              ),
              ButtonSegment(
                value: AppThemePreference.system,
                label: Text('حسب النظام'),
              ),
            ],
            selected: {settings.theme},
            onSelectionChanged: (value) =>
                context.read<SettingsCubit>().setTheme(value.first),
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: prayers,
            builder: (context, _) => Card(
              child: SwitchListTile(
                title: const Text('تذكيرات الصلاة'),
                subtitle: Text(
                  prayers.reminderNote ??
                      (prayers.reminderSupported
                          ? 'اختيارية، بعد ضبط المواقيت'
                          : 'متاحة على Android فقط'),
                ),
                value: prayers.enabled,
                onChanged: prayers.reminderSupported && !prayers.busy
                    ? prayers.toggleReminders
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('الموقع ومواقيت الصلاة'),
          const SizedBox(height: 8),
          LocationForm(controller: prayers),
          const SizedBox(height: 16),
          const Text('تذكيرات الأذكار'),
          const SizedBox(height: 8),
          AzkarReminderSettings(controller: azkarReminders),
          const SizedBox(height: 16),
          const Text('خط المصحف'),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: reading,
            builder: (context, _) => SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('المدينة')),
                ButtonSegment(value: false, label: Text('أميري')),
              ],
              selected: {reading.madani},
              onSelectionChanged: (value) => reading.madani = value.first,
            ),
          ),
          const SizedBox(height: 16),
          const Text('حجم خط المصحف'),
          ListenableBuilder(
            listenable: reading,
            builder: (context, _) => Slider(
              min: 18,
              max: 38,
              divisions: 20,
              value: reading.readingSize,
              label: arabicNumber(reading.readingSize.round()),
              onChanged: (value) => reading.readingSize = value,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('المصادر والتراخيص'),
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('المصادر والتراخيص'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (label, url) in const [
                          (
                            'تخطيط وخطوط المصحف: مجمع الملك فهد لطباعة المصحف الشريف، عبر مكتبة QUL (qul.tarteel.ai)، التخطيط برخصة CC BY 4.0',
                            'https://qul.tarteel.ai/resources/mushaf-layout/kfgqpc-v2-layout-1421h-print',
                          ),
                          (
                            'Tanzil · النص العثماني 1.1 · CC BY 3.0',
                            'https://tanzil.net/download/',
                          ),
                          (
                            'Seen Arabic · أذكار الصباح والمساء · MIT',
                            'https://github.com/Seen-Arabic/Morning-And-Evening-Adhkar-DB',
                          ),
                          (
                            'OpenDua · حصن المسلم · CC BY 4.0',
                            'https://opendua.org/downloads',
                          ),
                          (
                            'AlAdhan · مواقيت الصلاة',
                            'https://aladhan.com/prayer-times-api',
                          ),
                        ])
                          TextButton(
                            onPressed: () => launchUrl(Uri.parse(url)),
                            child: Text(label, textAlign: TextAlign.start),
                          ),
                        const Text('Amiri Quran مرخّص بموجب SIL OFL.'),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إغلاق'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
