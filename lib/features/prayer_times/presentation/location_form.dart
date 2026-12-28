import 'package:flutter/material.dart';

import '../../../core/widgets/riwaa_widgets.dart';
import '../domain/prayer_times_repository.dart';
import 'prayer_controller.dart';

class LocationForm extends StatefulWidget {
  const LocationForm({super.key, required this.controller});
  final PrayerController controller;
  @override
  State<LocationForm> createState() => _LocationFormState();
}

class _LocationFormState extends State<LocationForm> {
  late final _city = TextEditingController(text: widget.controller.city);
  late final _country = TextEditingController(text: widget.controller.country);
  late bool _gps = widget.controller.useGps;
  late int _method = widget.controller.method;
  final _form = GlobalKey<FormState>();
  @override
  void dispose() {
    _city.dispose();
    _country.dispose();
    super.dispose();
  }

  String? _validate(String? input, TextEditingController other) {
    if ((input ?? '').trim().isEmpty && other.text.trim().isNotEmpty) {
      return 'أكملي هذه الخانة';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final c = widget.controller;
      return Panel(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('استخدام موقع الجهاز'),
                subtitle: const Text(
                  'بإذنك، تُرسل إحداثيات تقريبية إلى AlAdhan لحساب المواقيت.',
                ),
                value: _gps,
                onChanged: c.busy ? null : (x) => setState(() => _gps = x),
              ),
              const SizedBox(height: 8),
              Muted(
                _gps
                    ? 'يمكنك إدخال مدينة ودولة احتياطيتين.'
                    : 'أدخلي المدينة والدولة للحساب عبر AlAdhan، أو اتركيهما فارغتين لإيقاف تحديث المواقيت.',
              ),
              TextFormField(
                controller: _city,
                maxLength: 70,
                decoration: const InputDecoration(
                  labelText: 'المدينة',
                  hintText: 'مثل: Jeddah',
                  counterText: '',
                ),
                validator: (v) => _validate(v, _country),
              ),
              TextFormField(
                controller: _country,
                maxLength: 70,
                decoration: const InputDecoration(
                  labelText: 'الدولة',
                  hintText: 'مثل: Saudi Arabia',
                  counterText: '',
                ),
                validator: (v) => _validate(v, _city),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: _method,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'طريقة الحساب'),
                items: [
                  for (final method in prayerMethods.entries)
                    DropdownMenuItem(
                      value: method.key,
                      child: Text(
                        method.value,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: c.busy
                    ? null
                    : (x) => setState(() => _method = x ?? 0),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: c.busy
                    ? null
                    : () {
                        if (_form.currentState!.validate()) {
                          c.configure(
                            gps: _gps,
                            manualCity: _city.text,
                            manualCountry: _country.text,
                            methodId: _method,
                          );
                        }
                      },
                child: Text(c.busy ? 'جارٍ التحميل…' : 'حفظ وتحديث المواقيت'),
              ),
              if (c.issue != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Muted(c.issue!),
                ),
              if (c.snapshot case final s?)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Muted(
                    'الموقع الحالي للمواقيت: ${s.location}${s.cached ? ' (محفوظ)' : ''}.',
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
