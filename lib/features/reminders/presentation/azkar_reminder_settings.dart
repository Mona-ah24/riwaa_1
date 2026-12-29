import 'package:flutter/material.dart';

import '../../../core/widgets/riwaa_widgets.dart';
import '../../prayer_times/presentation/prayer_times_screen.dart';
import 'azkar_reminder_controller.dart';

class AzkarReminderSettings extends StatelessWidget {
  const AzkarReminderSettings({super.key, required this.controller});
  final AzkarReminderController controller;

  Future<void> _pick(BuildContext context, AzkarReminder kind) async {
    final current = controller.minutes(kind);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked != null) {
      await controller.setTime(kind, picked.hour * 60 + picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final ready = controller.supported && !controller.busy;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final kind in AzkarReminder.values)
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text('تذكير ${kind.title}'),
                    value: controller.enabled(kind),
                    onChanged: ready
                        ? (value) => controller.setEnabled(kind, value)
                        : null,
                  ),
                  ListTile(
                    title: const Text('وقت التذكير'),
                    trailing: Text(
                      formatTime12(
                        '${controller.minutes(kind) ~/ 60}:${controller.minutes(kind) % 60}',
                      ),
                    ),
                    onTap: ready ? () => _pick(context, kind) : null,
                  ),
                ],
              ),
            ),
          if (controller.note != null) Muted(controller.note!),
          OutlinedButton.icon(
            onPressed: ready ? controller.test : null,
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('جرّبي الإشعار'),
          ),
        ],
      );
    },
  );
}
